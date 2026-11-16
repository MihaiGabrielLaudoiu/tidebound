--!strict

export type WeaponCategory = "Sword" | "Pistol"

export type MasteryProfile = {
  baseSeconds: number,
  exponent: number,
  maxLevel: number,
}

export type SkillEffect = {
  stat: string,
  amount: number,
}

export type SkillNode = {
  id: string,
  name: string,
  description: string,
  requiredLevel: number,
  requires: { string },
  cost: number,
  effects: { SkillEffect },
}

export type Weapon = {
  id: string,
  displayName: string,
  category: WeaponCategory,
  baseDamage: number,
  attackCooldown: number,
  range: number,
  mastery: MasteryProfile,
  skills: { SkillNode },
}

return {}
