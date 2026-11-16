--!strict

local Types = require(script.Types)
local Items = require(script.Items)
local Enemies = require(script.Enemies)
local Bosses = require(script.Bosses)
local Loot = require(script.Loot)
local Islands = require(script.Islands)
local LevelRules = require(script.LevelRules)

export type Item = Types.Item
export type Enemy = Types.Enemy
export type LootDrop = Types.LootDrop
export type LootTable = Types.LootTable
export type Island = Types.Island
export type LevelRange = Types.LevelRange

local VALID_CATEGORIES: { [string]: boolean } = {
  Material = true,
  Consumable = true,
  Weapon = true,
}

local VALID_RARITIES: { [string]: boolean } = {
  Common = true,
  Uncommon = true,
  Rare = true,
  Epic = true,
  Legendary = true,
}

local function assertNonEmpty(value: string, label: string)
  assert(#value > 0, `{label} must be a non-empty string`)
end

local function assertLevelRange(range: Types.LevelRange, label: string)
  assert(
    LevelRules.IsValidLevel(range.min)
      and LevelRules.IsValidLevel(range.max)
      and range.min <= range.max,
    `{label} has an invalid level range`
  )
end

local function assertItem(item: Types.Item, key: string)
  assert(item.id == key, `item {key} has a mismatched id`)
  assertNonEmpty(item.name, `{key} name`)
  assert(VALID_CATEGORIES[item.category] == true, `{key} has an unknown category`)
  assert(VALID_RARITIES[item.rarity] == true, `{key} has an unknown rarity`)
  assert(item.sellPrice >= 0 and item.sellPrice % 1 == 0, `{key} has an invalid sell price`)
  assertNonEmpty(item.description, `{key} description`)
end

local function assertLootTable(enemyId: string, drops: { Types.LootDrop })
  assert(#drops > 0, `{enemyId} has an empty loot table`)
  for index, drop in drops do
    assert(
      Items[drop.itemId] ~= nil,
      `{enemyId} loot #{index} references unknown item {drop.itemId}`
    )
    assert(drop.chance > 0 and drop.chance <= 1, `{enemyId} loot #{index} has an invalid chance`)
    assert(
      drop.minQuantity >= 1 and drop.minQuantity % 1 == 0,
      `{enemyId} loot #{index} has an invalid minimum quantity`
    )
    assert(
      drop.maxQuantity >= drop.minQuantity and drop.maxQuantity % 1 == 0,
      `{enemyId} loot #{index} has an invalid maximum quantity`
    )
  end
end

local function validateEnemy(enemy: Types.Enemy, expectedKind: Types.EnemyKind)
  assertNonEmpty(enemy.id, "enemy id")
  assertNonEmpty(enemy.name, `{enemy.id} name`)
  assert(enemy.kind == expectedKind, `{enemy.id} must be a {expectedKind}`)
  local island = Islands[enemy.islandId]
  assert(island ~= nil, `{enemy.id} references unknown island {enemy.islandId}`)
  assertLevelRange(enemy.level, enemy.id)
  assert(
    enemy.level.min >= island.level.min and enemy.level.max <= island.level.max,
    `{enemy.id} is outside its island level range`
  )
  assert(enemy.health > 0 and enemy.health % 1 == 0, `{enemy.id} has an invalid health value`)
  assert(enemy.damage > 0 and enemy.damage % 1 == 0, `{enemy.id} has an invalid damage value`)
  assert(enemy.xpReward > 0 and enemy.xpReward % 1 == 0, `{enemy.id} has an invalid xp reward`)
  local drops = Loot[enemy.id]
  assert(drops ~= nil, `{enemy.id} has no loot table`)
  assertLootTable(enemy.id, drops)
end

local function validateBoss(boss: Types.Enemy)
  assert(boss.kind == "Boss" or boss.kind == "CrewBoss", `{boss.id} must be a boss`)
  validateEnemy(boss, boss.kind)
end

for key, item in Items do
  assertItem(item, key)
end

local enemyIds: { [string]: boolean } = {}

for id, enemy in Enemies do
  assert(enemyIds[id] == nil, `duplicate enemy id {id}`)
  enemyIds[id] = true
  validateEnemy(enemy, "Normal")
end

for id, boss in Bosses do
  assert(enemyIds[id] == nil, `duplicate enemy id {id}`)
  enemyIds[id] = true
  validateBoss(boss)
end

local referenced: { [string]: boolean } = {}

for id, island in Islands do
  assert(island.id == id, `island {id} has a mismatched id`)
  assertNonEmpty(island.name, `{id} name`)
  assertLevelRange(island.level, id)
  assert(#island.enemyIds > 0, `{id} has no enemies`)
  assert(#island.bossIds > 0, `{id} has no bosses`)
  for _, enemyId in island.enemyIds do
    local enemy = Enemies[enemyId]
    assert(
      enemy ~= nil and enemy.islandId == id,
      `{id} references enemy {enemyId} that is missing or belongs to another island`
    )
    assert(referenced[enemyId] == nil, `enemy {enemyId} is assigned to more than one island`)
    referenced[enemyId] = true
  end
  for _, bossId in island.bossIds do
    local boss = Bosses[bossId]
    assert(
      boss ~= nil and boss.islandId == id,
      `{id} references boss {bossId} that is missing or belongs to another island`
    )
    assert(referenced[bossId] == nil, `boss {bossId} is assigned to more than one island`)
    referenced[bossId] = true
  end
end

for id in Enemies do
  assert(referenced[id] == true, `enemy {id} is not assigned to an island`)
end
for id in Bosses do
  assert(referenced[id] == true, `boss {id} is not assigned to an island`)
end
for id in Loot do
  assert(enemyIds[id] == true, `loot table {id} has no matching enemy`)
end

local function deepFreeze(value: any, seen: { [any]: boolean }?): any
  if typeof(value) ~= "table" then
    return value
  end
  local visited = seen or {}
  if visited[value] then
    return value
  end
  visited[value] = true
  for _, child in value do
    deepFreeze(child, visited)
  end
  if table.isfrozen(value) then
    return value
  end
  return table.freeze(value)
end

deepFreeze(Items)
deepFreeze(Enemies)
deepFreeze(Bosses)
deepFreeze(Loot)
deepFreeze(Islands)

local Content = table.freeze({
  Items = Items,
  Enemies = Enemies,
  Bosses = Bosses,
  Loot = Loot,
  Islands = Islands,
  LevelRules = LevelRules,
})

return Content
