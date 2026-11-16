--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local AbilityRegistry = require(script.Parent.AbilityRegistry)

local REQUESTS_PER_SECOND = 8
local REQUEST_BURST = 4
local REMOTE_FOLDER_NAME = "CombatRemotes"
local REMOTE_NAME = "UseAbility"

type PlayerState = {
  lastRequest: number,
  tokens: number,
  cooldowns: { [string]: number },
}

local CombatService = {}
local states: { [Player]: PlayerState } = {}
local connections: { RBXScriptConnection } = {}
local started = false

local function getState(player: Player): PlayerState
  local state = states[player]
  if not state then
    state = {
      lastRequest = os.clock(),
      tokens = REQUEST_BURST,
      cooldowns = {},
    }
    states[player] = state
  end
  return state
end

local function consumeRateLimit(state: PlayerState, now: number): boolean
  state.tokens =
    math.min(REQUEST_BURST, state.tokens + (now - state.lastRequest) * REQUESTS_PER_SECOND)
  state.lastRequest = now
  if state.tokens < 1 then
    return false
  end
  state.tokens -= 1
  return true
end

local function getLivingCharacter(player: Player): (Model?, Humanoid?, BasePart?)
  local character = player.Character
  if not character then
    return nil, nil, nil
  end
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  local root = character:FindFirstChild("HumanoidRootPart")
  if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
    return nil, nil, nil
  end
  return character, humanoid, root
end

local function hasLineOfSight(
  character: Model,
  root: BasePart,
  target: Model,
  targetRoot: BasePart
): boolean
  local raycastParams = RaycastParams.new()
  raycastParams.FilterType = Enum.RaycastFilterType.Exclude
  raycastParams.FilterDescendantsInstances = { character, target }
  local result =
    Workspace:Raycast(root.Position, targetRoot.Position - root.Position, raycastParams)
  return result == nil
end

local function applyAbility(player: Player, abilityId: string)
  local ability = AbilityRegistry.Get(abilityId)
  if not ability then
    return
  end

  local state = getState(player)
  local character, _, root = getLivingCharacter(player)
  if not character or not root then
    return
  end

  local now = os.clock()
  if now < (state.cooldowns[abilityId] or 0) then
    return
  end
  state.cooldowns[abilityId] = now + ability.cooldown

  local overlapParams = OverlapParams.new()
  overlapParams.FilterType = Enum.RaycastFilterType.Exclude
  overlapParams.FilterDescendantsInstances = { character }
  local hitboxCFrame = root.CFrame * ability.hitboxOffset
  local hitModels: { [Model]: boolean } = {}
  for _, part in Workspace:GetPartBoundsInBox(hitboxCFrame, ability.hitboxSize, overlapParams) do
    local target = part:FindFirstAncestorOfClass("Model")
    if target and target ~= character and not hitModels[target] then
      hitModels[target] = true
      local humanoid = target:FindFirstChildOfClass("Humanoid")
      local targetRoot = target:FindFirstChild("HumanoidRootPart")
      local targetPlayer = Players:GetPlayerFromCharacter(target)
      local validPlayerTarget = not targetPlayer
        or (
          character:GetAttribute("DuelOpponentUserId") == targetPlayer.UserId
          and target:GetAttribute("DuelOpponentUserId") == player.UserId
        )
      if
        validPlayerTarget
        and humanoid
        and humanoid.Health > 0
        and targetRoot
        and targetRoot:IsA("BasePart")
      then
        local localPosition = hitboxCFrame:PointToObjectSpace(targetRoot.Position)
        if
          math.abs(localPosition.X) <= ability.hitboxSize.X / 2 + 2
          and math.abs(localPosition.Y) <= ability.hitboxSize.Y / 2 + 2
          and math.abs(localPosition.Z) <= ability.hitboxSize.Z / 2 + 2
          and target:FindFirstChildOfClass("ForceField") == nil
          and hasLineOfSight(character, root, target, targetRoot)
        then
          humanoid:TakeDamage(ability.damage)
        end
      end
    end
  end
end

function CombatService.Start()
  if started then
    return
  end
  started = true

  local folder = ReplicatedStorage:FindFirstChild(REMOTE_FOLDER_NAME)
  if not folder then
    folder = Instance.new("Folder")
    folder.Name = REMOTE_FOLDER_NAME
    folder.Parent = ReplicatedStorage
  end
  assert(folder:IsA("Folder"), "CombatRemotes must be a Folder")
  local remote = folder:FindFirstChild(REMOTE_NAME)
  if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = REMOTE_NAME
    remote.Parent = folder
  end
  assert(remote:IsA("RemoteEvent"), "UseAbility must be a RemoteEvent")

  table.insert(
    connections,
    remote.OnServerEvent:Connect(function(player: Player, ...: any)
      local state = getState(player)
      if not consumeRateLimit(state, os.clock()) then
        return
      end
      if select("#", ...) ~= 1 then
        return
      end
      local abilityId = ...
      if typeof(abilityId) ~= "string" or #abilityId == 0 or #abilityId > 40 then
        return
      end
      applyAbility(player, abilityId)
    end)
  )

  table.insert(
    connections,
    Players.PlayerRemoving:Connect(function(player: Player)
      states[player] = nil
    end)
  )
  table.insert(
    connections,
    Players.PlayerAdded:Connect(function(player: Player)
      getState(player)
    end)
  )
  for _, player in Players:GetPlayers() do
    getState(player)
  end
end

function CombatService.Stop()
  if not started then
    return
  end
  started = false
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
  table.clear(states)
end

return CombatService
