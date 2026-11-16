# Despliegue de agentes — ronda 1

Un agente por tarea. Los del servidor no alcanzan Studio: dejan petición en
`tasks/test-requests/` y un agente del PC (Omarchy) la ejecuta.

| Tarea | Agente | Entorno | Rama | Depende de | Entrega |
|---|---|---|---|---|---|
| T03 Armas | OpenCode | Servidor | `agent/T03` | — | `src/shared/Weapons/` |
| T04 Frutas | OpenCode | Servidor | `agent/T04` | — | `src/shared/Fruits/` + `docs/fruits.md` |
| T05 Contenido | OpenCode | Servidor | `agent/T05` | T03, T04 (nombres) | `src/shared/Content/` + `docs/content.md` |
| T06 Duelos | Codex | PC | `agent/T06` | T01, T09 | `src/server/Duels/` + tests |
| T07 Misiones | Codex | PC | `agent/T07` | T01, T02 | `src/server/Quests/` |
| T08 Checks | OpenCode free (Orca) | PC | `agent/T08` | — | `scripts/check.sh` (Luau, sin Selene) |
| T09 ProfileStore | Codex | PC | `agent/T09` | — | `DataService` + `docs/decisions.md` |
| INTEG-01 Studio | Agente PC (Claude/Codex) | PC | `integ` | T03–T09 | `.rbxl` de prueba + informe |
| REV-01 | Coordinador | Servidor | `coordinador` | — | `docs/review-01.md` (hecho) |

## Orden
1. T09 (desbloquea datos) y T08 en paralelo.
2. T03/T04 → T05; T06/T07 cuando T09 esté.
3. INTEG-01 al mergear todo en `main`.

## Agentes del PC: cola de pruebas
Leer y ejecutar, en orden, los ficheros de `tasks/test-requests/`. Al terminar,
anotar resultado en el mismo fichero (fecha, OK/KO, logs, capturas).
No commitear artefactos de build (`.rbxl`); usar `build/` ignorado.

## Bloqueos conocidos
- ~~`DataService` no lo arranca nadie~~: resuelto con `src/server/Bootstrap.server.luau` (P0).
- ~~`Packages/` no existe~~: resuelto por T09; `default.project.json` ya no lo monta.
- El remote `UseAbility` no valida propiedad de la habilidad: no bloquea el
  integrado, pero sigue pendiente de seguridad (P1 de `docs/review-01.md`).
- T08 Selene reasignada a OpenCode free/Orca: Selene no parsea Luau; usar
  `luau-analyze` o dejarlo documentado sin bloquear CI.

## Ronda 2 — pendiente

| Tarea | Agente | Entorno | Depende de | Entrega |
|---|---|---|---|---|
| T10 Interfaz de inicio | Agente PC (Claude/Codex) + MCP Figma/Freesound + Open Design | PC + servidor | Studio, T09 | Menú cinematográfico del mar + `docs/ui-start.md` |
| T11 Seguridad de combate | Codex | PC | T02, T06 | Propiedad de habilidad, anti-cheat y estado por habilidad |

No iniciar T10 hasta que Mihai lo pida. Ver `tasks/todo/T10-interfaz-inicio.md`.
