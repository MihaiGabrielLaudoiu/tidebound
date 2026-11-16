--!strict

export type ItemRarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary"

export type ItemCategory = "Material" | "Consumable" | "Weapon"

export type Item = {
  id: string,
  name: string,
  category: ItemCategory,
  rarity: ItemRarity,
  stackable: boolean,
  sellPrice: number,
  description: string,
}

export type LevelRange = {
  min: number,
  max: number,
}

export type EnemyKind = "Normal" | "Boss" | "CrewBoss"

export type Enemy = {
  id: string,
  name: string,
  islandId: string,
  kind: EnemyKind,
  level: LevelRange,
  health: number,
  damage: number,
  xpReward: number,
}

export type LootDrop = {
  itemId: string,
  chance: number,
  minQuantity: number,
  maxQuantity: number,
}

export type LootTable = {
  [string]: { LootDrop },
}

export type Island = {
  id: string,
  name: string,
  level: LevelRange,
  enemyIds: { string },
  bossIds: { string },
}

return table.freeze({})
