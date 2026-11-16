# Contenido — enemigos, items y bosses

Tablas canónicas en `src/shared/Content/` (Luau estricto). Este documento debe coincidir con
ellas; `Content/init.luau` valida ids, rangos, loot e islas al requerirse y congela las tablas.

## Reglas de nivel

| Constante        | Valor | Uso                                                        |
| ---------------- | ----- | ---------------------------------------------------------- |
| `MIN_LEVEL`      | 1     | Nivel mínimo válido                                        |
| `MAX_LEVEL`      | 100   | Nivel máximo válido                                        |
| `MAX_LEVEL_GAP`  | 50    | Tope de tripulación: si alguien supera por 50 a un enemigo o a un compañero, esa muerte no cuenta |

Helpers en `Content.LevelRules`:

- `IsValidLevel(level)` — entero dentro de `[MIN_LEVEL, MAX_LEVEL]`.
- `IsWithinLevelGap(playerLevel, enemyLevel)` — `playerLevel <= enemyLevel + MAX_LEVEL_GAP`.
- `CrewCanCount(crewLevels, enemyLevel)` — `(boolean, string?)`; falla si un miembro está 50+
  niveles por encima del enemigo o de otro miembro de la tripulación.

## Islas

| id             | Nombre         | Niveles | Enemigos                                      | Bosses                                    |
| -------------- | -------------- | ------- | --------------------------------------------- | ----------------------------------------- |
| `DriftwoodCove`| Driftwood Cove | 1–12    | TideRaider, ReefScavenger, BrineHound         | CorsairCaptain                            |
| `Emberreach`   | Emberreach     | 13–50   | AshSkirmisher, MoltenBrute, CinderWarden      | TheBellows, GloomtideLeviathan (crew boss) |

## Enemigos

| id               | Nombre          | Isla            | Niveles | Salud | Daño | XP  |
| ---------------- | --------------- | --------------- | ------- | ----- | ---- | --- |
| `TideRaider`     | Tide Raider     | DriftwoodCove   | 2–4     | 60    | 8    | 12  |
| `ReefScavenger`  | Reef Scavenger  | DriftwoodCove   | 5–7     | 95    | 11   | 22  |
| `BrineHound`     | Brine Hound     | DriftwoodCove   | 8–10    | 140   | 15   | 35  |
| `AshSkirmisher`  | Ash Skirmisher  | Emberreach      | 14–18   | 220   | 22   | 70  |
| `MoltenBrute`    | Molten Brute    | Emberreach      | 20–26   | 360   | 30   | 120 |
| `CinderWarden`   | Cinder Warden   | Emberreach      | 28–34   | 520   | 40   | 190 |

`TideRaider` es el objetivo de la misión de ejemplo (`QuestEnemyId = "TideRaider"`); al spawnearlo
hay que etiquetarlo con `QuestEnemy` y asignarle el atributo `Level` dentro de su rango.

## Bosses

| id                    | Nombre              | Isla           | Tipo      | Nivel | Salud | Daño | XP   |
| --------------------- | ------------------- | -------------- | --------- | ----- | ----- | ---- | ---- |
| `CorsairCaptain`      | Corsair Captain     | DriftwoodCove  | Boss      | 12    | 1200  | 35   | 450  |
| `TheBellows`          | The Bellows         | Emberreach     | Boss      | 32    | 4800  | 60   | 1500 |
| `GloomtideLeviathan`  | Gloomtide Leviathan | Emberreach     | CrewBoss  | 50    | 15000 | 90   | 5000 |

El crew boss está pensado para equipo: sus muertes solo cuentan si todos los miembros cumplen
`MAX_LEVEL_GAP` respecto al boss y entre ellos.

## Items

| id               | Nombre          | Categoría  | Rareza    | Apilable | Venta |
| ---------------- | --------------- | ---------- | --------- | -------- | ----- |
| `Blade`          | Blade           | Weapon     | Common    | No       | 15    |
| `Shield`         | Shield          | Weapon     | Uncommon  | No       | 60    |
| `Potion`         | Potion          | Consumable | Common    | Sí       | 5     |
| `SeafoamGlass`   | Seafoam Glass   | Material   | Common    | Sí       | 3     |
| `CoralFragment`  | Coral Fragment  | Material   | Uncommon  | Sí       | 9     |
| `EmberShard`     | Ember Shard     | Material   | Uncommon  | Sí       | 14    |
| `MoltenCore`     | Molten Core     | Material   | Rare      | Sí       | 45    |
| `CinderEmblem`   | Cinder Emblem   | Material   | Epic      | Sí       | 110   |
| `GloomScale`     | Gloom Scale     | Material   | Legendary | Sí       | 280   |
| `AbyssPearl`     | Abyss Pearl     | Material   | Legendary | Sí       | 350   |

## Loot

Cada enemigo y boss tiene su tabla en `Content.Loot`, indexada por id. `chance` es probabilidad
por tirada (0–1); `minQuantity`–`maxQuantity` son enteros inclusivos.

| Enemigo             | Drops (item · probabilidad · cantidad)                                                        |
| ------------------- | --------------------------------------------------------------------------------------------- |
| `TideRaider`        | SeafoamGlass 0.65 · 1–2; Potion 0.2 · 1; Blade 0.05 · 1                                        |
| `ReefScavenger`     | SeafoamGlass 0.7 · 1–3; CoralFragment 0.25 · 1; Potion 0.15 · 1–2                              |
| `BrineHound`        | CoralFragment 0.5 · 1–2; Potion 0.2 · 1; Shield 0.06 · 1                                       |
| `CorsairCaptain`    | SeafoamGlass 1.0 · 2–4; CoralFragment 1.0 · 2–3; Shield 0.3 · 1; Blade 0.25 · 1                |
| `AshSkirmisher`     | EmberShard 0.6 · 1–2; Potion 0.25 · 1–2                                                       |
| `MoltenBrute`       | EmberShard 0.75 · 1–3; MoltenCore 0.2 · 1; Shield 0.1 · 1                                     |
| `CinderWarden`      | EmberShard 1.0 · 2–4; MoltenCore 0.45 · 1–2; CinderEmblem 0.1 · 1                             |
| `TheBellows`        | MoltenCore 1.0 · 2–4; CinderEmblem 0.35 · 1; Shield 0.3 · 1; Potion 0.5 · 1–2                 |
| `GloomtideLeviathan`| AbyssPearl 1.0 · 2–3; GloomScale 1.0 · 1–2; MoltenCore 1.0 · 3–5; CinderEmblem 0.5 · 1         |

## Integración

- Requerir desde `ReplicatedStorage.Shared.Content`; devuelve `Items`, `Enemies`, `Bosses`, `Loot`,
  `Islands` y `LevelRules`, todo congelado.
- Servicios como `QuestService` deben leer `LevelRules.MAX_LEVEL_GAP` en vez de repetir el 50
  (cambio pendiente, fuera del alcance de T05).
- El servidor decide drops y recompensas; el cliente no debe usar estas tablas para conceder nada.
