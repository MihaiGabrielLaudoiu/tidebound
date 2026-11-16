--!strict

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local SAND_LIGHT = Color3.fromRGB(219, 197, 148)
local SAND_WET = Color3.fromRGB(180, 156, 116)
local ROCK = Color3.fromRGB(122, 116, 108)
local ROCK_DARK = Color3.fromRGB(84, 82, 78)
local WOOD_LIGHT = Color3.fromRGB(158, 120, 78)
local WOOD_DARK = Color3.fromRGB(99, 71, 45)
local CLOTH_RAW = Color3.fromRGB(226, 212, 182)
local CLOTH_RED = Color3.fromRGB(150, 46, 40)
local CLOTH_BLUE = Color3.fromRGB(42, 66, 104)
local METAL = Color3.fromRGB(96, 100, 104)
local VEGETATION = Color3.fromRGB(62, 92, 54)
local WATER = Color3.fromRGB(24, 74, 96)

local COOLDOWN_DURATION = 0.8
local SLOT_COUNT = 4
local SLOT_SIZE = 72
local SLOT_GAP = 10
local TOAST_HEIGHT = 40
local TOAST_GAP = 46
local TOAST_LIMIT = 4

local localPlayer = Players.LocalPlayer
if not localPlayer then
  warn("[HUD] LocalPlayer no disponible")
  return
end

local playerGui = localPlayer:WaitForChild("PlayerGui", 10)
if not playerGui then
  warn("[HUD] PlayerGui no apareció a tiempo")
  return
end

local function newFrame(
  name: string,
  parent: Instance,
  size: UDim2,
  position: UDim2,
  color: Color3,
  radius: number
): Frame
  local frame = Instance.new("Frame")
  frame.Name = name
  frame.Size = size
  frame.Position = position
  frame.BackgroundColor3 = color
  frame.BorderSizePixel = 0
  frame.Parent = parent
  if radius > 0 then
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = frame
  end
  return frame
end

local function newLabel(
  name: string,
  parent: Instance,
  size: UDim2,
  position: UDim2,
  text: string,
  color: Color3,
  textSize: number
): TextLabel
  local label = Instance.new("TextLabel")
  label.Name = name
  label.Size = size
  label.Position = position
  label.BackgroundTransparency = 1
  label.Font = Enum.Font.GothamBold
  label.Text = text
  label.TextColor3 = color
  label.TextSize = textSize
  label.Parent = parent
  return label
end

local screen = Instance.new("ScreenGui")
screen.Name = "TideboundHUD"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 10
screen.Parent = playerGui

local connections: { RBXScriptConnection } = {}
local running = true

local function track(connection: RBXScriptConnection)
  table.insert(connections, connection)
end

local healthPanel =
  newFrame("HealthPanel", screen, UDim2.fromOffset(280, 76), UDim2.new(0, 24, 1, -24), WOOD_DARK, 8)
healthPanel.AnchorPoint = Vector2.new(0, 1)

local healthLabel = newLabel(
  "HealthLabel",
  healthPanel,
  UDim2.new(1, 0, 0, 24),
  UDim2.new(0, 0, 0, 6),
  "VIDA  -- / --",
  CLOTH_RAW,
  16
)
healthLabel.TextXAlignment = Enum.TextXAlignment.Center

local healthTrack =
  newFrame("HealthTrack", healthPanel, UDim2.new(1, -24, 0, 22), UDim2.new(0, 12, 0, 38), ROCK, 4)
local healthFill =
  newFrame("HealthFill", healthTrack, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), CLOTH_RED, 4)

local panelWidth = SLOT_COUNT * SLOT_SIZE + (SLOT_COUNT - 1) * SLOT_GAP + 20
local abilityPanel = newFrame(
  "AbilityPanel",
  screen,
  UDim2.fromOffset(panelWidth, 94),
  UDim2.new(0.5, 0, 1, -24),
  WOOD_DARK,
  8
)
abilityPanel.AnchorPoint = Vector2.new(0.5, 1)

type Slot = {
  overlay: Frame,
  cooldownLabel: TextLabel,
}

local slotNames = { "QuickStrike", "—", "—", "—" }
local slotKeys = { "E / CLIC", "2", "3", "4" }
local slots: { Slot } = {}

for i = 1, SLOT_COUNT do
  local x = 10 + (i - 1) * (SLOT_SIZE + SLOT_GAP)
  local outer = newFrame(
    "Slot" .. i,
    abilityPanel,
    UDim2.fromOffset(SLOT_SIZE, SLOT_SIZE),
    UDim2.fromOffset(x, 11),
    SAND_LIGHT,
    8
  )
  local inner =
    newFrame("Inner", outer, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2), WOOD_DARK, 6)

  local keyLabel = newLabel(
    "Key",
    inner,
    UDim2.new(1, -8, 0, 16),
    UDim2.fromOffset(4, 3),
    slotKeys[i],
    SAND_LIGHT,
    11
  )
  keyLabel.TextXAlignment = Enum.TextXAlignment.Center

  local nameLabel = newLabel(
    "Name",
    inner,
    UDim2.new(1, -8, 0, 30),
    UDim2.new(0, 4, 0, 24),
    slotNames[i],
    CLOTH_RAW,
    11
  )
  nameLabel.TextWrapped = true
  nameLabel.TextYAlignment = Enum.TextYAlignment.Center

  local overlay =
    newFrame("Cooldown", inner, UDim2.new(1, 0, 0, 0), UDim2.fromOffset(0, 0), CLOTH_BLUE, 6)
  overlay.AnchorPoint = Vector2.new(0, 1)
  overlay.BackgroundTransparency = 0.45
  overlay.Visible = false

  local cooldownLabel = newLabel(
    "CooldownLabel",
    inner,
    UDim2.fromScale(1, 1),
    UDim2.fromOffset(0, 0),
    "0.0",
    CLOTH_RAW,
    22
  )
  cooldownLabel.Visible = false

  table.insert(slots, {
    overlay = overlay,
    cooldownLabel = cooldownLabel,
  })
end

local levelPanel =
  newFrame("LevelPanel", screen, UDim2.fromOffset(260, 76), UDim2.new(1, -24, 0, 24), WOOD_DARK, 8)
levelPanel.AnchorPoint = Vector2.new(1, 0)

local levelLabel = newLabel(
  "LevelLabel",
  levelPanel,
  UDim2.new(1, -24, 0, 22),
  UDim2.new(0, 12, 0, 6),
  "NIVEL 1",
  CLOTH_RAW,
  16
)
levelLabel.TextXAlignment = Enum.TextXAlignment.Right

local accent =
  newFrame("Accent", levelPanel, UDim2.new(1, -24, 0, 2), UDim2.new(0, 12, 0, 30), WATER, 0)
accent.BackgroundTransparency = 0.2

local xpTrack =
  newFrame("XPTrack", levelPanel, UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 0, 42), METAL, 4)
local xpFill =
  newFrame("XPFill", xpTrack, UDim2.fromScale(0, 1), UDim2.fromOffset(0, 0), VEGETATION, 4)
local xpLabel = newLabel(
  "XPLabel",
  xpTrack,
  UDim2.fromScale(1, 1),
  UDim2.fromOffset(0, 0),
  "0 / 100 XP",
  SAND_WET,
  12
)

local toastContainer =
  newFrame("Toasts", screen, UDim2.fromOffset(420, 180), UDim2.new(0.5, 0, 0, 96), CLOTH_RAW, 0)
toastContainer.AnchorPoint = Vector2.new(0.5, 0)
toastContainer.BackgroundTransparency = 1

local activeToasts: { Frame } = {}

local function showToast(text: string, color: Color3)
  if #activeToasts >= TOAST_LIMIT then
    return
  end
  local index = #activeToasts + 1
  local y = (index - 1) * TOAST_GAP

  local outer = newFrame(
    "Toast" .. index,
    toastContainer,
    UDim2.new(1, 0, 0, TOAST_HEIGHT),
    UDim2.new(0, 0, 0, y),
    WOOD_LIGHT,
    6
  )
  local inner =
    newFrame("Body", outer, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2), ROCK_DARK, 4)
  local label =
    newLabel("Text", inner, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), text, color, 16)
  label.TextWrapped = true
  table.insert(activeToasts, outer)

  task.spawn(function()
    task.wait(1.8)
    if not running or outer.Parent == nil then
      return
    end
    local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local rise = TweenService:Create(outer, tweenInfo, {
      BackgroundTransparency = 1,
      Position = UDim2.new(0, 0, 0, y - 14),
    })
    local bodyFade = TweenService:Create(inner, tweenInfo, { BackgroundTransparency = 1 })
    local textFade = TweenService:Create(label, tweenInfo, { TextTransparency = 1 })
    rise:Play()
    bodyFade:Play()
    textFade:Play()
    task.wait(0.5)

    local slot = table.find(activeToasts, outer)
    if slot then
      table.remove(activeToasts, slot)
    end
    outer:Destroy()
    for i, toast in activeToasts do
      toast.Position = UDim2.new(0, 0, 0, (i - 1) * TOAST_GAP)
    end
  end)
end

local currentHumanoid: Humanoid? = nil
local humanoidConnection: RBXScriptConnection? = nil
local lowHealthWarned = false

local function updateHealth()
  local humanoid = currentHumanoid
  if not humanoid or humanoid.Parent == nil then
    return
  end
  local health = math.max(0, humanoid.Health)
  local maxHealth = math.max(1, humanoid.MaxHealth)
  local ratio = math.clamp(health / maxHealth, 0, 1)
  healthFill.Size = UDim2.new(ratio, 0, 1, 0)
  healthLabel.Text = string.format("VIDA  %d / %d", math.ceil(health), math.ceil(maxHealth))

  if ratio <= 0.25 and not lowHealthWarned then
    lowHealthWarned = true
    showToast("¡VIDA BAJA!", CLOTH_RED)
  elseif ratio > 0.35 then
    lowHealthWarned = false
  end
end

local function bindHumanoid(character: Model?)
  if humanoidConnection then
    humanoidConnection:Disconnect()
    humanoidConnection = nil
  end
  local humanoid: Humanoid? = nil
  if character then
    local found = character:FindFirstChildOfClass("Humanoid")
    if found and found:IsA("Humanoid") then
      humanoid = found
    end
  end
  currentHumanoid = humanoid
  lowHealthWarned = false
  if humanoid then
    humanoidConnection = humanoid.HealthChanged:Connect(updateHealth)
  end
  updateHealth()
end

local function bindWhenReady(character: Model?)
  if not character then
    return
  end
  task.spawn(function()
    if not character:FindFirstChildOfClass("Humanoid") then
      character:WaitForChild("Humanoid", 10)
    end
    if character.Parent and character:FindFirstChildOfClass("Humanoid") then
      bindHumanoid(character)
    end
  end)
end

bindWhenReady(localPlayer.Character)
track(localPlayer.CharacterAdded:Connect(bindWhenReady))

local function numberAttribute(name: string, fallback: number): number
  local value = localPlayer:GetAttribute(name)
  if typeof(value) == "number" then
    return value
  end
  return fallback
end

local function defaultXpNeeded(level: number): number
  return 100 + (level - 1) * 50
end

local lastLevel = math.max(1, math.floor(numberAttribute("Level", 1)))

local function updateProgress()
  local level = math.max(1, math.floor(numberAttribute("Level", 1)))
  local xp = math.max(0, numberAttribute("XP", 0))
  local needed = numberAttribute("XPToNext", defaultXpNeeded(level))
  if needed <= 0 then
    needed = defaultXpNeeded(level)
  end

  levelLabel.Text = "NIVEL " .. level
  xpFill.Size = UDim2.new(math.clamp(xp / needed, 0, 1), 0, 1, 0)
  xpLabel.Text = string.format("%d / %d XP", math.floor(xp), math.floor(needed))

  if level > lastLevel then
    showToast("NIVEL " .. level, VEGETATION)
  end
  lastLevel = level
end

track(localPlayer:GetAttributeChangedSignal("Level"):Connect(updateProgress))
track(localPlayer:GetAttributeChangedSignal("XP"):Connect(updateProgress))
track(localPlayer:GetAttributeChangedSignal("XPToNext"):Connect(updateProgress))

local function updateCooldowns()
  local now = os.clock()
  for i, slot in slots do
    local endTime = numberAttribute("AbilityCooldownEnd" .. i, 0)
    local remaining = endTime - now
    if remaining > 0 then
      slot.overlay.Visible = true
      slot.overlay.Size = UDim2.new(1, 0, math.clamp(remaining / COOLDOWN_DURATION, 0, 1), 0)
      slot.cooldownLabel.Visible = true
      slot.cooldownLabel.Text = string.format("%.1f", remaining)
    else
      slot.overlay.Visible = false
      slot.cooldownLabel.Visible = false
    end
  end
end

updateHealth()
updateProgress()
updateCooldowns()

task.spawn(function()
  while running do
    updateCooldowns()
    task.wait(0.05)
  end
end)

script.AncestryChanged:Connect(function()
  if script:IsDescendantOf(game) then
    return
  end
  running = false
  if humanoidConnection then
    humanoidConnection:Disconnect()
  end
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
  screen:Destroy()
end)
