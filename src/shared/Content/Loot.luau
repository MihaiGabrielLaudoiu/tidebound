--!strict

local Types = require(script.Parent.Types)

type LootTable = Types.LootTable

local loot: LootTable = {
  TideRaider = {
    { itemId = "SeafoamGlass", chance = 0.65, minQuantity = 1, maxQuantity = 2 },
    { itemId = "Potion", chance = 0.2, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Blade", chance = 0.05, minQuantity = 1, maxQuantity = 1 },
  },
  ReefScavenger = {
    { itemId = "SeafoamGlass", chance = 0.7, minQuantity = 1, maxQuantity = 3 },
    { itemId = "CoralFragment", chance = 0.25, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Potion", chance = 0.15, minQuantity = 1, maxQuantity = 2 },
  },
  BrineHound = {
    { itemId = "CoralFragment", chance = 0.5, minQuantity = 1, maxQuantity = 2 },
    { itemId = "Potion", chance = 0.2, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Shield", chance = 0.06, minQuantity = 1, maxQuantity = 1 },
  },
  CorsairCaptain = {
    { itemId = "SeafoamGlass", chance = 1, minQuantity = 2, maxQuantity = 4 },
    { itemId = "CoralFragment", chance = 1, minQuantity = 2, maxQuantity = 3 },
    { itemId = "Shield", chance = 0.3, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Blade", chance = 0.25, minQuantity = 1, maxQuantity = 1 },
  },
  AshSkirmisher = {
    { itemId = "EmberShard", chance = 0.6, minQuantity = 1, maxQuantity = 2 },
    { itemId = "Potion", chance = 0.25, minQuantity = 1, maxQuantity = 2 },
  },
  MoltenBrute = {
    { itemId = "EmberShard", chance = 0.75, minQuantity = 1, maxQuantity = 3 },
    { itemId = "MoltenCore", chance = 0.2, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Shield", chance = 0.1, minQuantity = 1, maxQuantity = 1 },
  },
  CinderWarden = {
    { itemId = "EmberShard", chance = 1, minQuantity = 2, maxQuantity = 4 },
    { itemId = "MoltenCore", chance = 0.45, minQuantity = 1, maxQuantity = 2 },
    { itemId = "CinderEmblem", chance = 0.1, minQuantity = 1, maxQuantity = 1 },
  },
  TheBellows = {
    { itemId = "MoltenCore", chance = 1, minQuantity = 2, maxQuantity = 4 },
    { itemId = "CinderEmblem", chance = 0.35, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Shield", chance = 0.3, minQuantity = 1, maxQuantity = 1 },
    { itemId = "Potion", chance = 0.5, minQuantity = 1, maxQuantity = 2 },
  },
  GloomtideLeviathan = {
    { itemId = "AbyssPearl", chance = 1, minQuantity = 2, maxQuantity = 3 },
    { itemId = "GloomScale", chance = 1, minQuantity = 1, maxQuantity = 2 },
    { itemId = "MoltenCore", chance = 1, minQuantity = 3, maxQuantity = 5 },
    { itemId = "CinderEmblem", chance = 0.5, minQuantity = 1, maxQuantity = 1 },
  },
}

return table.freeze(loot)
