# Decisiones técnicas

- 2026-11-16 — La persistencia de jugadores usa el ProfileStore oficial de MadStudioRoblox, vendorizado en `src/server/Data/ProfileStore.luau`, con session locking, reconciliación y cierre de sesiones. El esquema se versiona en `DataVersion` y las migraciones se mantienen en un módulo Luau puro.
- 2026-11-16 — El chequeo local pasa a ser `scripts/check.sh`: `stylua --check` sobre `src` y `tests` (con `npx` como fallback cuando no está instalado) excluyendo el vendor `src/server/Data/ProfileStore.luau`. No se usa Selene: no parsea la sintaxis Luau del proyecto. Si existe `luau-analyze` se ejecuta como análisis estático opcional; requiere definiciones de globals de Roblox, así que su ausencia no bloquea el chequeo.
