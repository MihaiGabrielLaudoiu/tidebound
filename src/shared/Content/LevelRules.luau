--!strict

local LevelRules = {}

LevelRules.MIN_LEVEL = 1
LevelRules.MAX_LEVEL = 100
LevelRules.MAX_LEVEL_GAP = 50

function LevelRules.IsValidLevel(level: number): boolean
  return level % 1 == 0 and level >= LevelRules.MIN_LEVEL and level <= LevelRules.MAX_LEVEL
end

function LevelRules.IsWithinLevelGap(playerLevel: number, enemyLevel: number): boolean
  return playerLevel <= enemyLevel + LevelRules.MAX_LEVEL_GAP
end

function LevelRules.CrewCanCount(crewLevels: { number }, enemyLevel: number): (boolean, string?)
  for _, memberLevel in crewLevels do
    if not LevelRules.IsWithinLevelGap(memberLevel, enemyLevel) then
      return false, "a crew member is too far above the enemy"
    end
  end
  for _, memberLevel in crewLevels do
    for _, otherLevel in crewLevels do
      if memberLevel > otherLevel + LevelRules.MAX_LEVEL_GAP then
        return false, "a crew member is too far above the rest of the crew"
      end
    end
  end
  return true, nil
end

return table.freeze(LevelRules)
