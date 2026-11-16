--!strict

local WeaponTypes = require(script.Parent.WeaponTypes)

type MasteryProfile = WeaponTypes.MasteryProfile
type MasteryProgress = {
  level: number,
  fraction: number,
  secondsToNext: number,
}

local Mastery = {}

local function sanitizeSeconds(seconds: number): number
  if seconds ~= seconds then
    return 0
  end
  return math.max(0, seconds)
end

function Mastery.SecondsForLevel(profile: MasteryProfile, level: number): number
  local clamped = math.clamp(math.floor(level), 1, profile.maxLevel)
  if clamped <= 1 then
    return 0
  end
  return profile.baseSeconds * (clamped - 1) ^ profile.exponent
end

function Mastery.LevelFromSeconds(profile: MasteryProfile, seconds: number): number
  local usage = sanitizeSeconds(seconds)
  local raw = math.floor((usage / profile.baseSeconds) ^ (1 / profile.exponent)) + 1
  return math.clamp(raw, 1, profile.maxLevel)
end

function Mastery.GetProgress(profile: MasteryProfile, seconds: number): MasteryProgress
  local usage = sanitizeSeconds(seconds)
  local level = Mastery.LevelFromSeconds(profile, usage)
  if level >= profile.maxLevel then
    return { level = level, fraction = 1, secondsToNext = 0 }
  end

  local current = Mastery.SecondsForLevel(profile, level)
  local nextLevel = Mastery.SecondsForLevel(profile, level + 1)
  local span = nextLevel - current
  local fraction = if span > 0 then math.clamp((usage - current) / span, 0, 1) else 1

  return {
    level = level,
    fraction = fraction,
    secondsToNext = math.max(0, nextLevel - usage),
  }
end

function Mastery.PointsForLevel(level: number): number
  return math.max(0, math.floor(level) - 1)
end

return table.freeze(Mastery)
