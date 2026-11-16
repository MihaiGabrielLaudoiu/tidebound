--!strict

local Migrations = require("../src/server/Data/Migrations")

local legacy = {
  level = 7,
  xp = 120,
  Inventory = { "Sword" },
}

local migrated = Migrations.Migrate(legacy)
assert(migrated.DataVersion == 1)
assert(migrated.Level == 7)
assert(migrated.XP == 120)
assert(migrated.Inventory == legacy.Inventory)
assert(migrated.Fruits ~= legacy)
assert(migrated.MasteryByWeapon ~= nil)
assert(migrated.Location.Island == "Hub")
assert(Migrations.Migrate(migrated).Level == 7)
assert(Migrations.GetCurrentVersion() == 1)

local futureOk = pcall(Migrations.Migrate, { DataVersion = Migrations.GetCurrentVersion() + 1 })
assert(futureOk == false, "future DataVersion must be rejected")
