--!strict

local Players = game:GetService("Players")

local ProfileStoreModule = require(script.Parent.ProfileStore)
local Migrations = require(script.Parent.Migrations)

local PROFILE_TEMPLATE = {
  DataVersion = Migrations.GetCurrentVersion(),
  Level = 1,
  XP = 0,
  Inventory = {},
  Fruits = {},
  MasteryByWeapon = {},
  Location = { Island = "Hub", Position = { X = 0, Y = 0, Z = 0 } },
}

local ProfileStore = ProfileStoreModule.New("TideboundPlayerData", PROFILE_TEMPLATE)
local profiles: { [Player]: any } = {}
local sessionConnections: { [Player]: RBXScriptConnection } = {}
local loadedCallbacks: { [Player]: { ({ [string]: any }) -> () } } = {}
local connections: { RBXScriptConnection } = {}
local isClosing = false

local DataService = {}

local function notifyLoaded(player: Player, data: { [string]: any })
  local callbacks = loadedCallbacks[player]
  loadedCallbacks[player] = nil
  if callbacks then
    for _, callback in callbacks do
      local ok, err = pcall(callback, data)
      if not ok then
        warn(`[DataService] OnLoaded falló: {err}`)
      end
    end
  end
end

local function loadPlayer(player: Player)
  local profile = ProfileStore:StartSessionAsync(`Player_{player.UserId}`, {
    Cancel = function()
      return not player:IsDescendantOf(Players)
    end,
  })

  if not profile then
    if player:IsDescendantOf(Players) then
      player:Kick("No se pudieron cargar tus datos. Vuelve a intentarlo.")
    end
    return
  end

  profile:AddUserId(player.UserId)

  local migratedOk, migrated = pcall(Migrations.Migrate, profile.Data)
  if not migratedOk then
    warn(`[DataService] migración falló para {player.Name}: {migrated}`)
    profile:EndSession()
    if player:IsDescendantOf(Players) then
      player:Kick("Tus datos no son compatibles con esta versión del juego.")
    end
    return
  end

  profile.Data = migrated
  profile:Reconcile()
  sessionConnections[player] = profile.OnSessionEnd:Connect(function()
    profiles[player] = nil
    local sessionConnection = sessionConnections[player]
    sessionConnections[player] = nil
    if sessionConnection then
      sessionConnection:Disconnect()
    end
    loadedCallbacks[player] = nil
    if not isClosing and player:IsDescendantOf(Players) then
      player:Kick("Tus datos se abrieron en otro servidor. Vuelve a entrar.")
    end
  end)

  if not player:IsDescendantOf(Players) then
    profile:EndSession()
    return
  end

  profiles[player] = profile
  notifyLoaded(player, profile.Data)
end

function DataService.Get(player: Player): { [string]: any }?
  local profile = profiles[player]
  return if profile then profile.Data else nil
end

function DataService.Update(player: Player, update: ({ [string]: any }) -> ()): boolean
  local profile = profiles[player]
  if not profile or not profile:IsActive() then
    return false
  end

  local ok, err = pcall(update, profile.Data)
  if not ok then
    warn(`[DataService] Update falló para {player.Name}: {err}`)
  end
  return ok
end

function DataService.OnLoaded(player: Player, callback: ({ [string]: any }) -> ())
  local profile = profiles[player]
  if profile then
    callback(profile.Data)
    return
  end

  local callbacks = loadedCallbacks[player]
  if not callbacks then
    callbacks = {}
    loadedCallbacks[player] = callbacks
  end
  table.insert(callbacks, callback)
end

function DataService.Release(player: Player)
  local profile = profiles[player]
  profiles[player] = nil
  loadedCallbacks[player] = nil
  local sessionConnection = sessionConnections[player]
  sessionConnections[player] = nil
  if sessionConnection then
    sessionConnection:Disconnect()
  end
  if profile then
    profile:EndSession()
  end
end

table.insert(connections, Players.PlayerAdded:Connect(loadPlayer))
table.insert(connections, Players.PlayerRemoving:Connect(DataService.Release))

for _, player in Players:GetPlayers() do
  task.spawn(loadPlayer, player)
end

game:BindToClose(function()
  isClosing = true
  for player in profiles do
    DataService.Release(player)
  end
end)

return DataService
