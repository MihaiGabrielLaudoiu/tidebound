# Armas y maestría — especificación

Módulos en `src/shared/Weapons/`, Luau `--!strict`, sin dependencias externas, sin efectos en cliente.
Todos los módulos deben poder requerirse desde un `Script` de servidor sin error.

## Ficheros y contratos

### `Mastery.luau`
- `Mastery.LevelFromSeconds(weaponId: string, seconds: number): number`
- `Mastery.SecondsForLevel(weaponId: string, level: number): number`
- `Mastery.Progress(weaponId: string, seconds: number): { Level: number, ToNext: number, Fraction: number }`
- Curva: monótona, estrictamente creciente, nivel 1 a los 0 s, nivel 100 con 100 h por arma.
- Cada arma tiene multiplicador propio (`speed`), documentado en la tabla.

### `SkillTree.luau`
- `SkillTree.Get(weaponId: string): { Nodes: {Node} }?`
- `Node = { Id: string, Name: string, Requires: {string}, Cost: number, Level: number, Effect: string, Description: string }`
- `SkillTree.CanUnlock(weaponId: string, nodeId: string, state: {Unlocked: {[string]: boolean}, Level: number}): (boolean, string?)`
- El árbol es un DAG: sin ciclos, todo `Requires` existe, coste > 0.
- Nodos raíz alcanzables con nivel 1 para que el árbol no esté muerto.

### `init.luau`
- `Weapons.Get(id)`, `Weapons.All()`, `Weapons.Register(def)` con validación estricta (rangos, ids únicos, congelado).

### `Definitions.luau` (datos puros)
6 espadas: `Cutlass`, `Saber`, `Rapier`, `Broadsword`, `Khopesh`, `HarpoonBlade`.
Campos por arma: `Id, Name, Damage, Cooldown, Range, HitboxSize (Vector3), MasterySpeed, MaxLevel, Tree`.

## Reglas
- Servidor autoritativo: los módulos solo describen datos y cálculo; no otorgan daño por sí mismos.
- Nada de nombres ni estética de One Piece.
- Tests: `tests/Weapons.spec.luau` en Luau puro, sin framework (funciones `assert` que se llaman al final del fichero y devuelven un resumen cuando se requieren).
- `stylua src` antes de terminar.
