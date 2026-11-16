# Review 01 — Data y Combat (main)

Revisión de `src/server/Data` y `src/server/Combat` sobre `main` (e400aa0). Sin cambios de código.
`ProfileStore.luau` es vendor y no se audita línea a línea.

## Estado de integración (2026-11-16)

- **P0 bootstrap: resuelto.** `src/server/Bootstrap.server.luau` requiere `DataService`, así que
  la carga/guardado de jugadores ya no depende de que otro sistema lo requiera por casualidad.
- **P0 `Packages/ProfileService`: resuelto por T09.** DataService usa `ProfileStore` vendorizado y
  `default.project.json` ya no monta `Packages/`.
- **Corregido en integración:** objetivo PvP limitado a duelo (T06) + sin daño con `ForceField`;
  `hasLineOfSight` con raycast antes de `TakeDamage` (P2 golpes a través de paredes);
  `pcall` en `notifyLoaded` y `Update` (un callback ya no aborta los siguientes ni deja datos a
  medias); `Migrations` rechaza `DataVersion` futura y `DataService` expulsa al jugador con un
  mensaje claro si la migración falla.
- **Corregido además:** lock por habilidad (se retiró `attacking`/`RECOVERY_TIME`) y lectura de
  `Stunned` retirada hasta que exista un control que lo escriba.
- **Sigue abierto (T11):** propiedad de habilidad/arma equipada, anti-cheat de posición del root y
  Maid/Trove. No bloquean el build.
- `rojo build` pasa con T03–T05 integradas. `stylua --check` pasa en todo lo nuevo; siguen sin
  formatear `QuestService.luau` y `TreasureService.luau` (deuda previa de T07) y el vendor
  `ProfileStore.luau`.

## P0 — bloqueante

- **DataService no se arranca.** Nadie hace `require` de `src/server/Data/DataService.luau`; el único
  entrypoint es `src/server/Combat/init.server.luau`, que solo inicia combate. Resultado: no se carga
  ni guarda ningún jugador. Falta un bootstrap de servidor que lo requiera.
- **`DataService.luau:6`** requiere `ServerScriptService.Packages.ProfileService`, que no existe
  (`Packages/` no está en el repo). Error de boot en cuanto alguien requiera el módulo.
  → Ya lo cubre **T09**; no tocar desde aquí.
- **`default.project.json:6`** apunta a `"Packages": { "$path": "Packages" }`, ruta inexistente: Rojo
  puede fallar al construir. → También cubierto por **T09**.

## P1 — seguridad

- **Remote sin validar propiedad de la habilidad.** `CombatService.luau:141-154` acepta cualquier
  `abilityId` string registrado y `applyAbility` (`:67-85`) lo ejecuta sin comprobar inventario,
  arma equipada ni desbloqueo. Cualquier cliente puede lanzar cualquier habilidad registrada; rompe
  la regla de AGENTS ("valida tipo, rango, **propiedad** y cooldown"). Hoy solo hay QuickStrike, pero
  el fallo escala con cada habilidad nueva.
- **Sin comprobación de objetivo válido (PvP).** `CombatService.luau:92-108` daña a cualquier Humanoid
  dentro de la caja: no mira equipo/tripulación, ni forcefield/protección de spawn, ni estado de duelo.
  Explotable como fuego amigo y para saltarse invulnerabilidad.

## P2 — robustez / exploits

- **Golpes a través de paredes.** `CombatService.luau:92` usa `GetPartBoundsInBox` sin raycast de
  línea de visión: se puede dañar a través de muros/suelo. Añadir LOS antes de `TakeDamage`.
- **Hitbox anclada al root del atacante** (`CombatService.luau:90`), que es client-authoritative en
  Roblox: un exploiter puede teleportar/rotar para golpear a distancia. Necesita anti-cheat de
  movimiento o validación de posición servidor.
- **`notifyLoaded` pierde callbacks.** `DataService.luau:25-33` vacía la lista antes de ejecutarlos y
  no usa `pcall`: si un callback falla, aborta los siguientes y ya no se reintentan.
- **`DataService.Update` sin protección.** `DataService.luau:66-74` muta `profile.Data` sin `pcall`
  ni validación de campos; un callback que falle a mitad deja datos parciales que se guardarán.

## P3 — menores / deuda

- **Migraciones** (`Migrations.luau:19-33`): no rechaza `DataVersion` futura (> actual) ni valida
  tipos de los campos; `copyDictionary` es superficial y comparte tablas anidadas.
- **Conexiones sin Maid/Trove.** `DataService.luau:45,100-101` no guarda/desconecta sus `:Connect()`
  (son de por vida, pero incumple el estilo de AGENTS).
- **`state.attacking` es global por jugador** y el lock es fijo `RECOVERY_TIME` (0.2 s), no por
  habilidad (`CombatService.luau:9-11,111-115`). Bloquea abilities de forma arbitraria.
- **Atributo `Stunned`** se lee (`CombatService.luau:75`) pero nada lo escribe en el repo: el estado
  nunca ocurre.
- **Test sin runner.** `tests/Migrations.spec.luau` existe, pero no hay harness configurado
  (`mise.toml` solo instala Rojo/Wally); no se puede ejecutar tal cual.

## Lo que está bien

- Rate limit por jugador con token bucket y cooldowns en servidor (`CombatService.luau:43-52`).
- Validación de aridad/tipo/longitud del remote y `attacking` sin yields (no hay doble cast).
- `AbilityRegistry` valida rangos y congela las tablas de habilidad.
- `Stop()` desconecta y limpia estado; `Start()` es idempotente.
- Combate enteramente server-side con parámetros de hitbox definidos en servidor, no por el cliente.
