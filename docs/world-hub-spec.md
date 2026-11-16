# Isla Hub — especificación de zona

Primera zona jugable. Debe servir de pueblo pirata costero: llegar, comprar, aceptar misión, zarpar.

## Formato de entrega
Un único fichero Rojo: `src/world/hub/<variante>.model.json` con un `Model` raíz llamado `Hub`.
Rojo lo monta en `Workspace.World.Hub` (ver `default.project.json`).
Valida con `rojo build -o /tmp/x.rbxl` antes de terminar.

## Contenido obligatorio
1. **Muelle** de 30–40 studs de largo, madera, con postes y dos barcas amarradas (cascos simples, sin física).
2. **Plaza central** de arena compactada con un punto de interés vertical: mástil, campana o estatua propia (nada de One Piece).
3. **4 edificios** con interior mínimo practicable y tejado: taberna, armería, oficina del cartógrafo, almacén.
4. **Spawn** (`SpawnLocation`, neutral, 12x1x12) en la plaza, orientado al muelle.
5. **NPCs**: 3 `Model` con `Humanoid` anclado (cartógrafo, armero, tabernero) + un `Dummy` de entrenamiento con atributo `Level = 5`.
6. **Enemigo de misión**: 2 `Model` con Humanoid, atributo `QuestEnemy = true`, `QuestEnemyId = "TideRaider"`, `Level = 8`, en la playa opuesta al muelle.
7. **Props**: barriles, cajas, redes, faroles, vegetación (palmeras o pinos low-poly). Mínimo 40 props.
8. **Colisión**: todo el perímetro cerrado por roca o valla; el agua es `Terrain` o una parte `Water` no caminable.

## Restricciones
- 400x400 studs máximo, centro en `(0, 0, 0)`, nivel del mar en `Y = 0`, plaza a `Y = 2`.
- Máximo 3.000 partes. Sin scripts, sin `Lighting`, sin assets externos.
- Nombres según `docs/art-bible.md`.

## Puntuación (la usa el coordinador al elegir)
- 40% composición y legibilidad (¿se entiende el pueblo desde el spawn?).
- 25% cumplimiento del contenido obligatorio (lista completa).
- 20% calidad de los edificios (proporciones, tejados, interiores).
- 15% rendimiento (partes y complejidad).
