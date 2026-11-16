--!strict

local Types = require(script.Parent.Types)

type Enemy = Types.Enemy

local bosses: { [string]: Enemy } = {
  CorsairCaptain = {
    id = "CorsairCaptain",
    name = "Corsair Captain",
    islandId = "DriftwoodCove",
    kind = "Boss",
    level = { min = 12, max = 12 },
    health = 1200,
    damage = 35,
    xpReward = 450,
  },
  TheBellows = {
    id = "TheBellows",
    name = "The Bellows",
    islandId = "Emberreach",
    kind = "Boss",
    level = { min = 32, max = 32 },
    health = 4800,
    damage = 60,
    xpReward = 1500,
  },
  GloomtideLeviathan = {
    id = "GloomtideLeviathan",
    name = "Gloomtide Leviathan",
    islandId = "Emberreach",
    kind = "CrewBoss",
    level = { min = 50, max = 50 },
    health = 15000,
    damage = 90,
    xpReward = 5000,
  },
}

return table.freeze(bosses)
