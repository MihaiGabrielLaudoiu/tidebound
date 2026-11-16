--!strict

export type Ability = {
  damage: number,
  cooldown: number,
  hitboxSize: Vector3,
  hitboxOffset: CFrame,
}

local abilities: { [string]: Ability } = {}

local AbilityRegistry = {}

function AbilityRegistry.Register(id: string, ability: Ability)
  assert(id ~= "" and #id <= 40, "Ability id must be 1-40 characters")
  assert(abilities[id] == nil, `Ability already registered: {id}`)
  assert(ability.damage > 0 and ability.damage <= 1000, "Ability damage is out of range")
  assert(ability.cooldown >= 0.1 and ability.cooldown <= 60, "Ability cooldown is out of range")
  assert(
    ability.hitboxSize.X > 0 and ability.hitboxSize.Y > 0 and ability.hitboxSize.Z > 0,
    "Hitbox dimensions must be positive"
  )
  abilities[id] = table.freeze(ability)
end

function AbilityRegistry.Get(id: string): Ability?
  return abilities[id]
end

AbilityRegistry.Register("QuickStrike", {
  damage = 10,
  cooldown = 0.6,
  hitboxSize = Vector3.new(5, 5, 6),
  hitboxOffset = CFrame.new(0, 0, -3),
})

return table.freeze(AbilityRegistry)
