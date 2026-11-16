--!strict

local WeaponTypes = require(script.Parent.WeaponTypes)

local sword: WeaponTypes.Weapon = {
  id = "TideSword",
  displayName = "Tide Sword",
  category = "Sword",
  baseDamage = 14,
  attackCooldown = 0.55,
  range = 8,
  mastery = {
    baseSeconds = 120,
    exponent = 1.35,
    maxLevel = 100,
  },
  skills = {
    {
      id = "RiptideCombo",
      name = "Riptide Combo",
      description = "Amplía la ventana para encadenar el tercer golpe del combo.",
      requiredLevel = 2,
      requires = {},
      cost = 1,
      effects = { { stat = "ComboWindow", amount = 0.2 } },
    },
    {
      id = "GuardStance",
      name = "Guard Stance",
      description = "Reduce el daño recibido mientras mantienes la guardia.",
      requiredLevel = 3,
      requires = {},
      cost = 1,
      effects = { { stat = "GuardReduction", amount = 0.15 } },
    },
    {
      id = "CleavingArc",
      name = "Cleaving Arc",
      description = "El golpe cargado alcanza a los enemigos cercanos al objetivo.",
      requiredLevel = 5,
      requires = { "RiptideCombo" },
      cost = 2,
      effects = { { stat = "CleaveRadius", amount = 5 } },
    },
    {
      id = "Undertow",
      name = "Undertow",
      description = "La guardia perfecta frena brevemente al atacante.",
      requiredLevel = 8,
      requires = { "GuardStance" },
      cost = 2,
      effects = { { stat = "GuardSlowDuration", amount = 0.75 } },
    },
    {
      id = "CrestBreaker",
      name = "Crest Breaker",
      description = "Aumenta el daño de los golpes cargados.",
      requiredLevel = 14,
      requires = { "CleavingArc", "Undertow" },
      cost = 3,
      effects = { { stat = "ChargedDamageMultiplier", amount = 0.18 } },
    },
    {
      id = "Maelstrom",
      name = "Maelstrom",
      description = "El ataque especial golpea en círculo y reduce su enfriamiento.",
      requiredLevel = 25,
      requires = { "CrestBreaker" },
      cost = 4,
      effects = {
        { stat = "SpecialRadius", amount = 7 },
        { stat = "SpecialCooldownReduction", amount = 0.1 },
      },
    },
  },
}

return table.freeze(sword)
