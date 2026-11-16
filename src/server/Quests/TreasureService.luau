--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local DataService = require(ServerScriptService.Server.Data.DataService)

local HUNTER_TAG = "TreasureHunter"
local TREASURE_ID = "SunkenCache"
local TREASURE_POSITION = Vector3.new(420, 8, -215)
local DIG_DISTANCE = 12
local CLUE = "Tres pasos al este del faro, donde la marea deja una piedra azul."

local TreasureService = {}
local started = false
local connections: { RBXScriptConnection } = {}
local pending: { [number]: boolean } = {}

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

local function notify(player: Player, text: string)
  local folder = ReplicatedStorage:FindFirstChild("QuestRemotes")
  local remote = folder and folder:FindFirstChild("TreasureClue")
  if remote and remote:IsA("RemoteEvent") then
    remote:FireClient(player, text)
  end
end

local function onHunterAdded(instance: Instance)
  if not instance:IsA("Model") then
    return
  end
  local humanoid = instance:FindFirstChildOfClass("Humanoid")
  if not humanoid then
    return
  end
  table.insert(
    connections,
    humanoid.Died:Connect(function()
      local player = getAttacker(humanoid)
      if not player then
        return
      end
      local data = DataService.Get(player)
      if not data then
        return
      end
      DataService.Update(player, function(profile)
        if typeof(profile.TreasureClues) ~= "table" then
          profile.TreasureClues = {}
        end
        profile.TreasureClues[TREASURE_ID] = true
      end)
      notify(player, CLUE)
    end)
  )
end

local function getRemote(): RemoteEvent
  local folder = ReplicatedStorage:FindFirstChild("QuestRemotes")
  if not folder then
    folder = Instance.new("Folder")
    folder.Name = "QuestRemotes"
    folder.Parent = ReplicatedStorage
  end
  assert(folder:IsA("Folder"), "QuestRemotes must be a Folder")
  local remote = folder:FindFirstChild("Dig")
  if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "Dig"
    remote.Parent = folder
  end
  assert(remote:IsA("RemoteEvent"), "Dig must be a RemoteEvent")
  return remote
end

function TreasureService.Start()
  if started then
    return
  end
  started = true
  local remote = getRemote()
  table.insert(
    connections,
    remote.OnServerEvent:Connect(function(player: Player, ...: any)
      if select("#", ...) ~= 1 then
        return
      end
      local treasureId = ...
      if treasureId ~= TREASURE_ID or pending[player.UserId] then
        return
      end
      local data = DataService.Get(player)
      local clues = data and data.TreasureClues
      if typeof(clues) ~= "table" or clues[TREASURE_ID] ~= true then
        return
      end
      local character = player.Character
      local root = character and character:FindFirstChild("HumanoidRootPart")
      if
        not root
        or not root:IsA("BasePart")
        or (root.Position - TREASURE_POSITION).Magnitude > DIG_DISTANCE
      then
        return
      end
      pending[player.UserId] = true
      local succeeded = DataService.Update(player, function(profile)
        local profileClues = profile.TreasureClues
        if typeof(profileClues) ~= "table" or profileClues[TREASURE_ID] ~= true then
          return
        end
        profileClues[TREASURE_ID] = nil
        if typeof(profile.Inventory) ~= "table" then
          profile.Inventory = {}
        end
        profile.Inventory.SunkenCache = (
          if typeof(profile.Inventory.SunkenCache) == "number"
            then profile.Inventory.SunkenCache
            else 0
        ) + 1
      end)
      pending[player.UserId] = nil
      if succeeded then
        notify(player, "Has desenterrado el cofre hundido.")
      end
    end)
  )
  table.insert(
    connections,
    CollectionService:GetInstanceAddedSignal(HUNTER_TAG):Connect(onHunterAdded)
  )
  for _, hunter in CollectionService:GetTagged(HUNTER_TAG) do
    onHunterAdded(hunter)
  end
  table.insert(
    connections,
    Players.PlayerRemoving:Connect(function(player)
      pending[player.UserId] = nil
    end)
  )
end

function TreasureService.Stop()
  if not started then
    return
  end
  started = false
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
  table.clear(pending)
end

return TreasureService
