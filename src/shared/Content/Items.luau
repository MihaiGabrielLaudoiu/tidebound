--!strict

local Types = require(script.Parent.Types)

type Item = Types.Item

local items: { [string]: Item } = {
  Blade = {
    id = "Blade",
    name = "Blade",
    category = "Weapon",
    rarity = "Common",
    stackable = false,
    sellPrice = 15,
    description = "A plain cutlass kept sharp by daily use.",
  },
  Shield = {
    id = "Shield",
    name = "Shield",
    category = "Weapon",
    rarity = "Uncommon",
    stackable = false,
    sellPrice = 60,
    description = "A reinforced shield salvaged from a wreck.",
  },
  Potion = {
    id = "Potion",
    name = "Potion",
    category = "Consumable",
    rarity = "Common",
    stackable = true,
    sellPrice = 5,
    description = "A bitter brew that restores a small amount of health.",
  },
  SeafoamGlass = {
    id = "SeafoamGlass",
    name = "Seafoam Glass",
    category = "Material",
    rarity = "Common",
    stackable = true,
    sellPrice = 3,
    description = "Frosted shards polished by the tide.",
  },
  CoralFragment = {
    id = "CoralFragment",
    name = "Coral Fragment",
    category = "Material",
    rarity = "Uncommon",
    stackable = true,
    sellPrice = 9,
    description = "A warm coral chip used by coastal smiths.",
  },
  EmberShard = {
    id = "EmberShard",
    name = "Ember Shard",
    category = "Material",
    rarity = "Uncommon",
    stackable = true,
    sellPrice = 14,
    description = "A stone that stays warm long after the forge dies.",
  },
  MoltenCore = {
    id = "MoltenCore",
    name = "Molten Core",
    category = "Material",
    rarity = "Rare",
    stackable = true,
    sellPrice = 45,
    description = "The cooled heart of a volcanic construct.",
  },
  CinderEmblem = {
    id = "CinderEmblem",
    name = "Cinder Emblem",
    category = "Material",
    rarity = "Epic",
    stackable = true,
    sellPrice = 110,
    description = "A sigil carried only by the wardens of Emberreach.",
  },
  GloomScale = {
    id = "GloomScale",
    name = "Gloom Scale",
    category = "Material",
    rarity = "Legendary",
    stackable = true,
    sellPrice = 280,
    description = "A scale that drinks the light around it.",
  },
  AbyssPearl = {
    id = "AbyssPearl",
    name = "Abyss Pearl",
    category = "Material",
    rarity = "Legendary",
    stackable = true,
    sellPrice = 350,
    description = "A pearl pulled from water no diver should reach.",
  },
}

return table.freeze(items)
