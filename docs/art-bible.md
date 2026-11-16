# Art Bible — Tidebound

Reglas obligatorias para todo contenido visual. Si algo no está aquí, decide tú y anótalo.

## Estilo
Pirata estilizado low-poly, legible a distancia, sin texturas externas (solo `Material`, `Color`, `SurfaceType`).
Referencia de tono: cálido, salado, desgastado. Nada de neón ni sci-fi.

## Escala
- 1 stud = 0.28 m. Jugador R15 ≈ 5.5 studs de alto.
- Altura de puerta 7, ancho 4. Escalón máximo 0.6. Barandilla 3.
- Isla hub: 400 x 400 studs como máximo, elevación entre 0 y 60.

## Paleta (usa estos `Color3` exactos)
| Uso | Color |
|---|---|
| Arena clara | 219, 197, 148 |
| Arena húmeda | 180, 156, 116 |
| Roca | 122, 116, 108 |
| Roca oscura | 84, 82, 78 |
| Madera clara | 158, 120, 78 |
| Madera oscura | 99, 71, 45 |
| Tela cruda | 226, 212, 182 |
| Tela roja | 150, 46, 40 |
| Tela azul | 42, 66, 104 |
| Metal | 96, 100, 104 |
| Verde vegetación | 62, 92, 54 |
| Agua | 24, 74, 96 |

## Materiales
Arena `Sand`, tierra `Ground`, roca `Slate`, madera `Wood`/`WoodPlanks`, metal `Metal`/`Corrugated`, tela `Fabric`, agua `Water` (solo con `Terrain` o parte transparente).

## Construcción
- Todo `Anchored = true` y `CanCollide` coherente: el jugador nunca debe caer del mapa.
- Nombres en inglés, PascalCase, sin espacios: `DockPlanks`, `TavernRoof`, `CrateStack`.
- Agrupa en `Model`s por edificio o zona. Cada modelo con `PrimaryPart`.
- Sin scripts dentro de los modelos. Sin `SurfaceGui`, sin `Decal` externos.
- Presupuesto: máximo 3.000 partes por isla. Reutiliza y agrupa en vez de detallar de más.
- Iluminación global la pone el coordinador: no añadas `Lighting` ni `Atmosphere` dentro de un modelo; si un edificio necesita luz, usa `PointLight` en un `Part` con `Brightness <= 1.5`.

## Legibilidad
- Cada zona debe reconocerse de un vistazo: silueta clara, un color dominante, un punto de interés alto.
- Rutas de paso de 12 studs mínimo, sin callejones sin salida.
- Nada de partes flotando: todo apoyado o con soporte visible.
