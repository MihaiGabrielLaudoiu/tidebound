#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if command -v stylua >/dev/null 2>&1; then
  stylua_cmd=(stylua)
else
  stylua_cmd=(npx --yes @johnnymorganz/stylua-bin)
fi

"${stylua_cmd[@]}" --check src tests -g '!**/ProfileStore.luau'

if command -v luau-analyze >/dev/null 2>&1; then
  mapfile -t files < <(find src tests -type f -name '*.luau' ! -name 'ProfileStore.luau' | sort)
  luau-analyze "${files[@]}"
else
  echo "check: luau-analyze no disponible; análisis estático omitido (solo stylua)." >&2
fi
