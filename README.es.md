[English](README.md) | Español

# Tidebound

Juego multijugador de Roblox sobre piratas, tripulaciones y habilidades de fruta, construido como base de código en Luau con autoridad en el servidor y gestionado con Rojo y Wally. El repositorio contiene el código fuente del juego, las especificaciones y los documentos de diseño. El nombre es provisional.

> **Repo de documentación.** Publico mi código, mis especificaciones y mis decisiones. Dejo fuera a propósito dos cosas: el fichero de lugar compilado (`build/*.rbxl`) y un módulo de datos de terceros vendorizado (ver [Código de terceros](#código-de-terceros)).

## Qué es

- **Género:** MMO pirata de mundo abierto a pequeña escala. Tripulaciones, jefes, puzles y caza de tesoros. Combate con maestría de armas y árboles de habilidades.
- **Pilares de diseño:** contenido de tripulación que exige equipo, descubrimiento (tesoros escondidos y pistas), maestría (las armas suben de nivel con el uso) y el mar (islas ahora, barcos después).
- **Alcance actual:** una isla hub, combate con peticiones limitadas por jugador, duelos con apuesta opcional, misiones de tripulación con flujo de tesoros y datos de jugador persistentes.

## Arquitectura

```mermaid
flowchart TB
  subgraph Shared["src/shared (ReplicatedStorage.Shared)"]
    Content[Content: Bosses, Enemies, Islands, Items, Loot, LevelRules]
    Weapons[Weapons: registro, tipos, maestría]
    Fruits[Fruits: definiciones de habilidades]
  end
  subgraph Server["src/server (ServerScriptService.Server)"]
    Data[Data: DataService, Migrations]
    Combat[Combat: CombatService, AbilityRegistry]
    Duels[Duels: DuelService, WagerTransfer]
    Quests[Quests: QuestService, TreasureService]
    Bootstrap[Bootstrap.server]
  end
  subgraph Client["src/client (StarterPlayerScripts.Client)"]
    Input[CombatInput]
    HUD[HUD]
  end
  World[src/world: modelo del hub]
  Content --> Combat
  Weapons --> Combat
  Fruits --> Combat
  Data --> Duels
  Data --> Quests
  Combat --> Input
  Duels --> HUD
  Quests --> HUD
  Bootstrap --> Data
  Bootstrap --> Combat
  Bootstrap --> Duels
  Bootstrap --> Quests
  Input -- "UseAbility (RemoteEvent)" --> Combat
```

### Capas

| Capa | Responsabilidad |
|---|---|
| `shared/Content` | Definiciones solo de datos: enemigos, jefes, islas, tablas de botín, reglas de nivel. Compartidas para que el cliente muestre los mismos números que usa el servidor. |
| `shared/Weapons`, `shared/Fruits` | Definiciones de armas y habilidades con esquemas tipados (`WeaponTypes`, `AbilityKind`, rareza). |
| `server/Data` | Persistencia de perfiles, bloqueo de sesión con ProfileStore y migraciones de esquema. |
| `server/Combat` | Valida en el servidor cada petición de habilidad (cooldowns, objetivos, estado de duelo). |
| `server/Duels` | Máquina de estados del duelo y reglas de transferencia de apuestas. |
| `server/Quests` | Misiones de tripulación, pistas de tesoro y cofres. |
| `client` | Captura de entrada y HUD. Solo presentación. |
| `world/hub` | Isla hub exportada como modelo. |

## Decisiones de seguridad y hardening

Estas son las decisiones que señalaría primero:

- **Autoridad en el servidor.** El cliente envía una petición de habilidad con un identificador; el servidor busca la habilidad, comprueba cooldown, alcance y estado de duelo, y aplica el resultado. El cliente nunca envía daño ni posiciones en las que haya que confiar.
- **Límite de peticiones por jugador.** `CombatService` usa un token bucket (`REQUESTS_PER_SECOND = 8`, `REQUEST_BURST = 4`), así que un script que dispare `UseAbility` en bucle queda limitado en el servidor.
- **Comprobaciones de duelo en ambos lados.** El objetivo amistoso verifica el atributo de oponente de duelo en los dos personajes antes de permitir un golpe.
- **Las transferencias de apuesta son funciones puras.** `WagerTransfer.Transfer` calcula el intercambio de objetos sin tocar el almacén de datos. Tiene pruebas unitarias en `tests/WagerTransfer.spec.luau`, así que un error en las reglas se detecta sin abrir Studio.
- **Simulación de trampas como prueba.** `tests/cheat-sim/CheatSim.client.luau` actúa como cliente hostil: dispara remotos con argumentos malos y a alta frecuencia, y comprueba que el servidor los rechaza. No está en el proyecto de Rojo, así que nunca se despliega.
- **Bloqueo de sesión y migraciones.** Los datos del jugador usan bloqueo de sesión estilo ProfileStore para que dos servidores no escriban el mismo perfil. Los cambios de esquema usan migraciones versionadas (`tests/Migrations.spec.luau` cubre un perfil antiguo).
- **Registro de decisiones.** `docs/decisions.md` guarda las decisiones con fecha, incluida la política de análisis estático (`scripts/check.sh` ejecuta StyLua y `luau-analyze` si está disponible).

## Stack y herramientas

![Luau](https://img.shields.io/badge/language-Luau-00A2FF)
![Rojo](https://img.shields.io/badge/build-Rojo-E13C3C)
![Wally](https://img.shields.io/badge/packages-Wally-6E4C9E)
![StyLua](https://img.shields.io/badge/format-StyLua-2A6496)

- **Rojo 7.7.1** y **Wally 0.3.2** fijados en `mise.toml`.
- Configuración de **StyLua** en `stylua.toml` (100 columnas, sangría de 2 espacios).
- **`scripts/check.sh`** ejecuta StyLua en modo comprobación y, si está instalado, `luau-analyze`.

## Ejecutarlo

```bash
mise install            # instala Rojo y Wally con las versiones fijadas
rojo serve default.project.json
```

Después abre el lugar en Studio con el plugin de Rojo y conéctate. Ejecuta las especificaciones con el runner de Luau que prefieras; solo dependen de módulos puros.

## Estructura del repositorio

```
default.project.json   mapeo de Rojo (ReplicatedStorage, ServerScriptService, StarterPlayer, Workspace)
src/
  shared/              contenido, armas y frutas compartidas
  server/              Data, Combat, Duels, Quests, Bootstrap
  client/              entrada y HUD
  world/hub/           modelo de la isla hub
tests/                 especificaciones y simulación de trampas
docs/                  decisiones, especificaciones, biblia de arte, notas de contenido
scripts/check.sh       formato y comprobaciones estáticas
```

## Código de terceros

- `src/server/Data/ProfileStore.luau` **no está incluido**. Es una copia vendorizada del módulo open source ProfileStore de MadStudioRoblox. Descárgalo de su repositorio oficial y colócalo en la misma ruta. Revisa su licencia antes de redistribuirlo.
- No se incluyen arte, audio ni mallas de Roblox de terceros.

## Estado

Desarrollo temprano (alcance de la v0.1). Siguen abiertos en los documentos de diseño el nombre definitivo, el número de frutas equipadas, el tamaño del mapa y el modelo de monetización.

## Licencia

AGPL-3.0. Ver [LICENSE](LICENSE).
