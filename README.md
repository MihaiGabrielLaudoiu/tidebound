English | [Español](README.es.md)

# Tidebound

A multiplayer Roblox game about pirates, crews and fruit abilities, built as a server-authoritative Luau codebase managed with Rojo and Wally. The repository holds the game's source, specs and design docs. The provisional name is Tidebound.

> **Documentation repo.** I publish my own code, specs and decisions. Two things are intentionally left out: the built place file (`build/*.rbxl`) and a vendored third-party data module (see [Third-party code](#third-party-code)).

## What it is

- **Genre:** open-world pirate MMO-lite. Crews, bosses, puzzles and treasure hunts. Combat with weapon mastery and ability trees.
- **Design pillars:** crew content that needs teamwork, discovery (hidden treasure and clues), mastery (weapons level with use), and the sea (islands now, ships later).
- **Scope right now:** a hub island, combat with rate-limited server requests, duels with an optional wager, crew quests and a treasure flow, and persistent player data.

## Architecture

```mermaid
flowchart TB
  subgraph Shared["src/shared (ReplicatedStorage.Shared)"]
    Content[Content: Bosses, Enemies, Islands, Items, Loot, LevelRules]
    Weapons[Weapons: registry, types, mastery]
    Fruits[Fruits: ability definitions]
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
  World[src/world: hub model]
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

### Layers

| Layer | Responsibility |
|---|---|
| `shared/Content` | Data-only definitions: enemies, bosses, islands, loot tables, level rules. Shared so the client can show the same numbers the server uses. |
| `shared/Weapons`, `shared/Fruits` | Weapon and ability definitions with typed schemas (`WeaponTypes`, `AbilityKind`, rarity). |
| `server/Data` | Player profile persistence, session locking through ProfileStore, schema migrations. |
| `server/Combat` | Validates every ability request on the server (cooldowns, targets, duel state). |
| `server/Duels` | Duel state machine and the wager transfer rules. |
| `server/Quests` | Crew quests, treasure clues and chests. |
| `client` | Input capture and HUD. Presentation only. |
| `world/hub` | Hub island exported as a model. |

## Security and hardening decisions

These are the decisions I'd point to first:

- **Server authority.** The client sends an ability request with an identifier; the server looks up the ability, checks cooldown, range and duel state, and applies the result. The client never sends damage or positions it can be trusted with.
- **Per-player rate limit.** `CombatService` uses a token bucket (`REQUESTS_PER_SECOND = 8`, `REQUEST_BURST = 4`) so a script that fires `UseAbility` in a loop is throttled on the server.
- **Duel checks on both sides.** Friendly targeting checks the duel opponent attribute on both characters before a hit is allowed.
- **Wager transfers are pure functions.** `WagerTransfer.Transfer` computes the item exchange without touching the data store. It is unit-tested in `tests/WagerTransfer.spec.luau`, so a bug in the rules is caught without launching Studio.
- **Cheat simulation as a test.** `tests/cheat-sim/CheatSim.client.luau` acts as a hostile client: it fires remotes with bad arguments at high frequency and checks that the server rejects them. It is not in the Rojo project, so it never ships.
- **Session locking and migrations.** Player data goes through ProfileStore-style session locking so two servers cannot write the same profile. Schema changes use versioned migrations (`tests/Migrations.spec.luau` covers a legacy profile).
- **Explicit decisions log.** `docs/decisions.md` records choices with dates, including the static-check policy (`scripts/check.sh` runs StyLua, and `luau-analyze` when available).

## Stack and tooling

![Luau](https://img.shields.io/badge/language-Luau-00A2FF)
![Rojo](https://img.shields.io/badge/build-Rojo-E13C3C)
![Wally](https://img.shields.io/badge/packages-Wally-6E4C9E)
![StyLua](https://img.shields.io/badge/format-StyLua-2A6496)

- **Rojo 7.7.1** and **Wally 0.3.2** pinned in `mise.toml`.
- **StyLua** configuration in `stylua.toml` (100 columns, 2-space indent).
- **`scripts/check.sh`** runs StyLua in check mode and, if installed, `luau-analyze`.

## Running it

```bash
mise install            # installs the pinned Rojo and Wally
rojo serve default.project.json
```

Then open the place in Studio with the Rojo plugin and connect. Run the specs with your Luau test runner of choice; they only depend on pure modules.

## Repository layout

```
default.project.json   Rojo mapping (ReplicatedStorage, ServerScriptService, StarterPlayer, Workspace)
src/
  shared/              shared content, weapons, fruits
  server/              Data, Combat, Duels, Quests, Bootstrap
  client/              input and HUD
  world/hub/           hub island model
tests/                 specs and the cheat simulation
docs/                  decisions, specs, art bible, content notes
scripts/check.sh       formatting and static checks
```

## Third-party code

- `src/server/Data/ProfileStore.luau` is **not included**. It is a vendored copy of the open-source ProfileStore module by MadStudioRoblox. Get it from its upstream repository and place it at the same path. Check its license before redistributing it.
- No Roblox art, audio or meshes from third parties are included.

## Status

Early development (v0.1 scope). Items still open in the design docs include the final name, the number of equipped fruits, map size and the monetization model.

## License

AGPL-3.0. See [LICENSE](LICENSE).
