--!strict

local WeaponTypes = require(script.Parent.WeaponTypes)

local pistol: WeaponTypes.Weapon = {
  id = "TidePistol",
  displayName = "Tide Pistol",
  category = "Pistol",
  baseDamage = 9,
  attackCooldown = 0.45,
  range = 45,
  mastery = {
    baseSeconds = 150,
    exponent = 1.4,
    maxLevel = 100,
  },
  skills = {
    {
      id = "SteadyAim",
      name = "Steady Aim",
      description = "Reduce la dispersión al disparar sin moverse.",
      requiredLevel = 2,
      requires = {},
      cost = 1,
      effects = { { stat = "SpreadReduction", amount = 0.2 } },
    },
    {
      id = "QuickReload",
      name = "Quick Reload",
      description = "Acorta el tiempo de recarga del cargador.",
      requiredLevel = 4,
      requires = { "SteadyAim" },
      cost = 1,
      effects = { { stat = "ReloadSpeedMultiplier", amount = 0.15 } },
    },
    {
      id = "PiercingRound",
      name = "Piercing Round",
      description = "La bala cargada atraviesa a un enemigo adicional.",
      requiredLevel = 7,
      requires = { "SteadyAim" },
      cost = 2,
      effects = { { stat = "PierceCount", amount = 1 } },
    },
    {
      id = "Ricochet",
      name = "Ricochet",
      description = "Los disparos rebotan una vez en superficies duras.",
      requiredLevel = 11,
      requires = { "QuickReload", "PiercingRound" },
      cost = 2,
      effects = {
        { stat = "RicochetCount", amount = 1 },
        { stat = "RicochetDamageMultiplier", amount = 0.6 },
      },
    },
    {
      id = "Deadeye",
      name = "Deadeye",
      description = "Los impactos en punto débil infligen daño extra.",
      requiredLevel = 20,
      requires = { "Ricochet" },
      cost = 4,
      effects = { { stat = "WeakPointDamageMultiplier", amount = 0.25 } },
    },
  },
}

return table.freeze(pistol)
