--!strict

local Types = require(script.Parent.Types)

type Island = Types.Island

local islands: { [string]: Island } = {
  DriftwoodCove = {
    id = "DriftwoodCove",
    name = "Driftwood Cove",
    level = { min = 1, max = 12 },
    enemyIds = { "TideRaider", "ReefScavenger", "BrineHound" },
    bossIds = { "CorsairCaptain" },
  },
  Emberreach = {
    id = "Emberreach",
    name = "Emberreach",
    level = { min = 13, max = 50 },
    enemyIds = { "AshSkirmisher", "MoltenBrute", "CinderWarden" },
    bossIds = { "TheBellows", "GloomtideLeviathan" },
  },
}

return table.freeze(islands)
