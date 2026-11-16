--!strict

local Types = require(script.Parent.Types)

type Enemy = Types.Enemy

local enemies: { [string]: Enemy } = {
  TideRaider = {
    id = "TideRaider",
    name = "Tide Raider",
    islandId = "DriftwoodCove",
    kind = "Normal",
    level = { min = 2, max = 4 },
    health = 60,
    damage = 8,
    xpReward = 12,
  },
  ReefScavenger = {
    id = "ReefScavenger",
    name = "Reef Scavenger",
    islandId = "DriftwoodCove",
    kind = "Normal",
    level = { min = 5, max = 7 },
    health = 95,
    damage = 11,
    xpReward = 22,
  },
  BrineHound = {
    id = "BrineHound",
    name = "Brine Hound",
    islandId = "DriftwoodCove",
    kind = "Normal",
    level = { min = 8, max = 10 },
    health = 140,
    damage = 15,
    xpReward = 35,
  },
  AshSkirmisher = {
    id = "AshSkirmisher",
    name = "Ash Skirmisher",
    islandId = "Emberreach",
    kind = "Normal",
    level = { min = 14, max = 18 },
    health = 220,
    damage = 22,
    xpReward = 70,
  },
  MoltenBrute = {
    id = "MoltenBrute",
    name = "Molten Brute",
    islandId = "Emberreach",
    kind = "Normal",
    level = { min = 20, max = 26 },
    health = 360,
    damage = 30,
    xpReward = 120,
  },
  CinderWarden = {
    id = "CinderWarden",
    name = "Cinder Warden",
    islandId = "Emberreach",
    kind = "Normal",
    level = { min = 28, max = 34 },
    health = 520,
    damage = 40,
    xpReward = 190,
  },
}

return table.freeze(enemies)
