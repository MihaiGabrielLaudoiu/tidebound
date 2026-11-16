--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local DataService = require(ServerScriptService.Server.Data.DataService)

local QUEST_ID = "IslandMystery"
local ENEMY_TAG = "QuestEnemy"
local MAX_DISTANCE = 18
local REQUESTS_PER_SECOND = 4
local REQUEST_BURST = 3

local quest = {
  steps = {
    { id = "defeat_raiders", kind = "kills", target = "TideRaider", amount = 3 },
    { id = "solve_rune", kind = "puzzle", answer = "TIDAL" },
    { id = "reach_beacon", kind = "obby", marker = "QuestBeacon" },
  },
  reward = 100,
}

local QuestService = {}
local started = false
local connections: { RBXScriptConnection } = {}
local buckets: { [Player]: { tokens: number, at: number } } = {}

local function ensureProgress(data: { [string]: any })
  if typeof(data.Quests) ~= "table" then
    data.Quests = {}
  end
  local progress = data.Quests[QUEST_ID]
  if typeof(progress) ~= "table" then
    progress = { Step = 0, Kills = 0, Complete = false }
    data.Quests[QUEST_ID] = progress
  end
  return progress
end

local function update(player: Player, callback: ({ [string]: any }) -> ())
  DataService.Update(player, function(data)
    callback(data)
  end)
end

local function currentStep(player: Player): any
  local data = DataService.Get(player)
  if not data then
    return nil
  end
  local progress = ensureProgress(data)
  if progress.Complete then
    return nil
  end
  return quest.steps[(progress.Step :: number) + 1]
end

local function withinDistance(player: Player, target: Instance, distance: number): boolean
  local character = player.Character
  local root = character and character:FindFirstChild("HumanoidRootPart")
  local part = if target:IsA("BasePart")
    then target
    else target:FindFirstChildWhichIsA("BasePart", true)
  return root ~= nil
    and root:IsA("BasePart")
    and part ~= nil
    and (root.Position - part.Position).Magnitude <= distance
end

local function consumeRequest(player: Player): boolean
  local now = os.clock()
  local bucket = buckets[player]
  if not bucket then
    bucket = { tokens = REQUEST_BURST, at = now }
    buckets[player] = bucket
  end
  bucket.tokens = math.min(REQUEST_BURST, bucket.tokens + (now - bucket.at) * REQUESTS_PER_SECOND)
  bucket.at = now
  if bucket.tokens < 1 then
    return false
  end
  bucket.tokens -= 1
  return true
end

local function getAttacker(humanoid: Humanoid): Player?
  local creator = humanoid:FindFirstChild("creator")
  if creator and creator:IsA("ObjectValue") and creator.Value and creator.Value:IsA("Player") then
    return creator.Value
  end
  local userId = humanoid:GetAttribute("LastDamagerUserId")
  if typeof(userId) == "number" then
    return Players:GetPlayerByUserId(userId)
  end
  return nil
end

local function eligibleForKill(player: Player, enemy: Model): boolean
  local data = DataService.Get(player)
  local playerLevel = if data and typeof(data.Level) == "number" then data.Level else 1
  local enemyLevel = enemy:GetAttribute("Level")
  if typeof(enemyLevel) ~= "number" or playerLevel > enemyLevel + 50 then
    return false
  end
  local crewId = player:GetAttribute("CrewId")
  if crewId == nil then
    return true
  end
  for _, member in Players:GetPlayers() do
    if member ~= player and member:GetAttribute("CrewId") == crewId then
      local memberData = DataService.Get(member)
      local memberLevel = if memberData and typeof(memberData.Level) == "number"
        then memberData.Level
        else 1
      if memberLevel > enemyLevel + 50 or memberLevel > playerLevel + 50 then
        return false
      end
    end
  end
  return true
end

local function finishStep(player: Player)
  update(player, function(data)
    local progress = ensureProgress(data)
    if progress.Complete then
      return
    end
    progress.Step += 1
    progress.Kills = 0
    if progress.Step >= #quest.steps then
      progress.Complete = true
      data.XP = (if typeof(data.XP) == "number" then data.XP else 0) + quest.reward
    end
  end)
end

local function onEnemyAdded(enemy: Instance)
  if not enemy:IsA("Model") then
    return
  end
  local humanoid = enemy:FindFirstChildOfClass("Humanoid")
  if not humanoid then
    return
  end
  table.insert(
    connections,
    humanoid.Died:Connect(function()
      local attacker = getAttacker(humanoid)
      if not attacker or not eligibleForKill(attacker, enemy) then
        return
      end
      local step = currentStep(attacker)
      if not step or step.kind ~= "kills" or enemy:GetAttribute("QuestEnemyId") ~= step.target then
        return
      end
      local completed = false
      update(attacker, function(data)
        local progress = ensureProgress(data)
        if progress.Step == 0 and not progress.Complete then
          progress.Kills += 1
          completed = progress.Kills >= step.amount
        end
      end)
      if completed then
        finishStep(attacker)
      end
    end)
  )
end

local function getRemoteFolder(): Folder
  local folder = ReplicatedStorage:FindFirstChild("QuestRemotes")
  if not folder then
    folder = Instance.new("Folder")
    folder.Name = "QuestRemotes"
    folder.Parent = ReplicatedStorage
  end
  assert(folder:IsA("Folder"), "QuestRemotes must be a Folder")
  return folder
end

local function getRemote(folder: Folder, name: string): RemoteEvent
  local remote = folder:FindFirstChild(name)
  if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = folder
  end
  assert(remote:IsA("RemoteEvent"), `{name} must be a RemoteEvent`)
  return remote
end

function QuestService.Start()
  if started then
    return
  end
  started = true
  local folder = getRemoteFolder()
  local accept = getRemote(folder, "Accept")
  local interact = getRemote(folder, "Interact")

  table.insert(
    connections,
    accept.OnServerEvent:Connect(function(player: Player, ...: any)
      if select("#", ...) ~= 1 or not consumeRequest(player) then
        return
      end
      local questId = ...
      if questId ~= QUEST_ID or not DataService.Get(player) then
        return
      end
      update(player, function(data)
        ensureProgress(data)
      end)
    end)
  )

  table.insert(
    connections,
    interact.OnServerEvent:Connect(function(player: Player, ...: any)
      if select("#", ...) ~= 2 or not consumeRequest(player) then
        return
      end
      local action, value = ...
      local step = currentStep(player)
      if not step or typeof(action) ~= "string" or typeof(value) ~= "string" or #value > 40 then
        return
      end
      if step.kind == "puzzle" and action == "Puzzle" and value == step.answer then
        finishStep(player)
      elseif step.kind == "obby" and action == "Obby" and value == step.marker then
        local marker = Workspace:FindFirstChild(step.marker, true)
        if marker and withinDistance(player, marker, MAX_DISTANCE) then
          finishStep(player)
        end
      end
    end)
  )

  table.insert(
    connections,
    CollectionService:GetInstanceAddedSignal(ENEMY_TAG):Connect(onEnemyAdded)
  )
  for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
    onEnemyAdded(enemy)
  end
  table.insert(
    connections,
    Players.PlayerRemoving:Connect(function(player)
      buckets[player] = nil
    end)
  )
end

function QuestService.Stop()
  if not started then
    return
  end
  started = false
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
  table.clear(buckets)
end

return QuestService
