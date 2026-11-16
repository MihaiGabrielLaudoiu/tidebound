--!strict

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local REMOTE_FOLDER_NAME = "CombatRemotes"
local REMOTE_NAME = "UseAbility"
local ABILITY_ID = "QuickStrike"
local COOLDOWN = 0.8
local COOLDOWN_ATTRIBUTE = "AbilityCooldownEnd1"
local HITBOX_SIZE = Vector3.new(5, 5, 6)
local HITBOX_OFFSET = CFrame.new(0, 0, -3)
local WATCH_SECONDS = 1.5
local ACTION_CLICK = "TideboundQuickStrikeClick"
local ACTION_KEY = "TideboundQuickStrikeKey"

local CLOTH_RED = Color3.fromRGB(150, 46, 40)
local CLOTH_RAW = Color3.fromRGB(226, 212, 182)

local localPlayer = Players.LocalPlayer
if not localPlayer then
  warn("[CombatInput] LocalPlayer no disponible")
  return
end

local combatRemotes = ReplicatedStorage:WaitForChild(REMOTE_FOLDER_NAME, 10)
if not combatRemotes then
  warn(string.format("[CombatInput] %s no apareció a tiempo", REMOTE_FOLDER_NAME))
  return
end

local useAbility = combatRemotes:WaitForChild(REMOTE_NAME, 10)
if not useAbility or not useAbility:IsA("RemoteEvent") then
  warn(string.format("[CombatInput] %s.%s no es un RemoteEvent", REMOTE_FOLDER_NAME, REMOTE_NAME))
  return
end

type Watch = {
  expiresAt: number,
  connection: RBXScriptConnection,
}

local watches: { [Humanoid]: Watch } = {}
local connections: { RBXScriptConnection } = {}
local running = true
local nextFire = 0
local lastPrune = 0

local function track(connection: RBXScriptConnection)
  table.insert(connections, connection)
end

local function showDamageNumber(humanoid: Humanoid, amount: number)
  local character = humanoid.Parent
  local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
  if not root or not root:IsA("BasePart") then
    return
  end

  local billboard = Instance.new("BillboardGui")
  billboard.Name = "DamageNumber"
  billboard.Size = UDim2.fromOffset(140, 50)
  billboard.StudsOffset = Vector3.new(0, 4.5, 0)
  billboard.MaxDistance = 120
  billboard.AlwaysOnTop = true
  billboard.Parent = root

  local label = Instance.new("TextLabel")
  label.Name = "Amount"
  label.Size = UDim2.fromScale(1, 1)
  label.BackgroundTransparency = 1
  label.Font = Enum.Font.GothamBold
  label.TextSize = 30
  label.TextColor3 = CLOTH_RED
  label.TextStrokeColor3 = CLOTH_RAW
  label.TextStrokeTransparency = 0.25
  label.Text = string.format("-%d", math.max(1, math.floor(amount + 0.5)))
  label.Parent = billboard

  local tweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  local rise = TweenService:Create(billboard, tweenInfo, {
    StudsOffset = Vector3.new(0, 8, 0),
  })
  local fade = TweenService:Create(label, tweenInfo, {
    TextTransparency = 1,
    TextStrokeTransparency = 1,
  })
  rise:Play()
  fade:Play()
  task.delay(0.8, function()
    billboard:Destroy()
  end)
end

local function watchHumanoid(humanoid: Humanoid, now: number)
  local existing = watches[humanoid]
  if existing then
    existing.expiresAt = now + WATCH_SECONDS
    return
  end

  local lastHealth = humanoid.Health
  local connection = humanoid.HealthChanged:Connect(function(health: number)
    local record = watches[humanoid]
    if not record then
      return
    end
    if health < lastHealth then
      local amount = lastHealth - health
      lastHealth = health
      record.expiresAt = os.clock() + WATCH_SECONDS
      showDamageNumber(humanoid, amount)
    else
      lastHealth = health
    end
  end)
  watches[humanoid] = {
    expiresAt = now + WATCH_SECONDS,
    connection = connection,
  }
end

local function pruneWatches()
  local now = os.clock()
  for humanoid, record in watches do
    if now >= record.expiresAt or humanoid.Parent == nil then
      record.connection:Disconnect()
      watches[humanoid] = nil
    end
  end
end

local function attack()
  local now = os.clock()
  if not running or now < nextFire then
    return
  end

  local character = localPlayer.Character
  local humanoid: Humanoid? = nil
  if character then
    local found = character:FindFirstChildOfClass("Humanoid")
    if found and found:IsA("Humanoid") then
      humanoid = found
    end
  end
  if not character or not humanoid or humanoid.Health <= 0 then
    return
  end

  local root = character:FindFirstChild("HumanoidRootPart")
  if not root or not root:IsA("BasePart") then
    return
  end

  nextFire = now + COOLDOWN
  localPlayer:SetAttribute(COOLDOWN_ATTRIBUTE, nextFire)

  local overlapParams = OverlapParams.new()
  overlapParams.FilterType = Enum.RaycastFilterType.Exclude
  overlapParams.FilterDescendantsInstances = { character }

  local hitboxCFrame = root.CFrame * HITBOX_OFFSET
  for _, part in Workspace:GetPartBoundsInBox(hitboxCFrame, HITBOX_SIZE, overlapParams) do
    local model = part:FindFirstAncestorOfClass("Model")
    if model and model ~= character then
      local targetHumanoid = model:FindFirstChildOfClass("Humanoid")
      if
        targetHumanoid
        and targetHumanoid:IsA("Humanoid")
        and targetHumanoid.Health > 0
        and targetHumanoid ~= humanoid
      then
        watchHumanoid(targetHumanoid, now)
      end
    end
  end

  useAbility:FireServer(ABILITY_ID)
end

local function handleAction(
  _actionName: string,
  inputState: Enum.InputState,
  _inputObject: InputObject
): Enum.ContextActionResult
  if inputState == Enum.InputState.Begin then
    attack()
  end
  return Enum.ContextActionResult.Pass
end

ContextActionService:BindAction(ACTION_KEY, handleAction, false, Enum.KeyCode.E)
ContextActionService:BindAction(ACTION_CLICK, handleAction, false, Enum.UserInputType.MouseButton1)

track(RunService.Heartbeat:Connect(function()
  local now = os.clock()
  if now - lastPrune < 0.25 then
    return
  end
  lastPrune = now
  pruneWatches()
end))

script.AncestryChanged:Connect(function()
  if script:IsDescendantOf(game) then
    return
  end
  running = false
  ContextActionService:UnbindAction(ACTION_KEY)
  ContextActionService:UnbindAction(ACTION_CLICK)
  for _, watch in watches do
    watch.connection:Disconnect()
  end
  table.clear(watches)
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
end)
