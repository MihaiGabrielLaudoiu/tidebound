--!strict

local Migrations = {}

local CURRENT_VERSION = 1

local function copyDictionary(value: any): { [any]: any }
  if typeof(value) ~= "table" then
    return {}
  end

  local result = {}
  for key, item in value do
    result[key] = item
  end
  return result
end

function Migrations.Migrate(data: any): { [string]: any }
  local migrated = copyDictionary(data)
  local version = if typeof(migrated.DataVersion) == "number" then migrated.DataVersion else 0

  if version > CURRENT_VERSION then
    error(`DataVersion futura: {version} (máximo soportado {CURRENT_VERSION})`, 2)
  end

  if version < 1 then
    migrated.Level = migrated.Level or migrated.level or 1
    migrated.XP = migrated.XP or migrated.xp or 0
    migrated.Inventory = migrated.Inventory or {}
    migrated.Fruits = migrated.Fruits or {}
    migrated.MasteryByWeapon = migrated.MasteryByWeapon or {}
    migrated.Location = migrated.Location or { Island = "Hub", Position = { X = 0, Y = 0, Z = 0 } }
    migrated.DataVersion = 1
  end

  return migrated
end

function Migrations.GetCurrentVersion(): number
  return CURRENT_VERSION
end

return Migrations
