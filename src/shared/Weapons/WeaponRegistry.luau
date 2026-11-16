--!strict

local Mastery = require(script.Parent.Mastery)
local Pistol = require(script.Parent.Pistol)
local Sword = require(script.Parent.Sword)
local WeaponTypes = require(script.Parent.WeaponTypes)

type Weapon = WeaponTypes.Weapon

local weapons: { [string]: Weapon } = {}
local order: { Weapon } = {}

local WeaponRegistry = {}

local function validate(weapon: Weapon)
  assert(#weapon.id > 0 and #weapon.id <= 40, "Weapon id must be 1-40 characters")
  assert(weapons[weapon.id] == nil, `Weapon already registered: {weapon.id}`)
  assert(
    #weapon.displayName > 0 and #weapon.displayName <= 60,
    "Weapon display name is out of range"
  )
  assert(weapon.baseDamage > 0 and weapon.baseDamage <= 1000, "Weapon damage is out of range")
  assert(
    weapon.attackCooldown >= 0.05 and weapon.attackCooldown <= 60,
    "Weapon cooldown is out of range"
  )
  assert(weapon.range > 0 and weapon.range <= 500, "Weapon range is out of range")
  assert(weapon.mastery.baseSeconds > 0, `Weapon mastery baseSeconds must be positive: {weapon.id}`)
  assert(weapon.mastery.exponent >= 1, `Weapon mastery exponent must be >= 1: {weapon.id}`)
  assert(
    weapon.mastery.maxLevel >= 1 and weapon.mastery.maxLevel <= 1000,
    `Weapon mastery maxLevel is out of range: {weapon.id}`
  )

  local nodes: { [string]: WeaponTypes.SkillNode } = {}
  for _, node in weapon.skills do
    assert(#node.id > 0 and #node.id <= 60, "Skill node id is out of range")
    assert(nodes[node.id] == nil, `Duplicate skill node in {weapon.id}: {node.id}`)
    assert(
      node.requiredLevel >= 1 and node.requiredLevel <= weapon.mastery.maxLevel,
      `Skill node level is out of range in {weapon.id}: {node.id}`
    )
    assert(node.cost >= 0, `Skill node cost must be non-negative in {weapon.id}: {node.id}`)
    nodes[node.id] = node
  end

  for _, node in weapon.skills do
    for _, requirement in node.requires do
      assert(requirement ~= node.id, `Skill node cannot require itself in {weapon.id}: {node.id}`)
      assert(
        nodes[requirement] ~= nil,
        `Unknown skill requirement in {weapon.id}: {node.id} -> {requirement}`
      )
    end
  end

  local state: { [string]: number } = {}
  local visit: (string) -> boolean
  visit = function(nodeId: string): boolean
    if state[nodeId] == 1 then
      return false
    elseif state[nodeId] == 2 then
      return true
    end

    state[nodeId] = 1
    local node = nodes[nodeId]
    if node then
      for _, requirement in node.requires do
        if not visit(requirement) then
          return false
        end
      end
    end
    state[nodeId] = 2
    return true
  end

  for nodeId in nodes do
    assert(visit(nodeId), `Skill tree has a cycle in {weapon.id}`)
  end
end

function WeaponRegistry.Register(weapon: Weapon)
  validate(weapon)
  weapons[weapon.id] = weapon
  table.insert(order, weapon)
end

function WeaponRegistry.Get(weaponId: string): Weapon?
  return weapons[weaponId]
end

function WeaponRegistry.GetAll(): { Weapon }
  return table.clone(order)
end

function WeaponRegistry.LevelFromSeconds(weaponId: string, seconds: number): number?
  local weapon = weapons[weaponId]
  if not weapon then
    return nil
  end
  return Mastery.LevelFromSeconds(weapon.mastery, seconds)
end

WeaponRegistry.Register(Sword)
WeaponRegistry.Register(Pistol)

return table.freeze(WeaponRegistry)
