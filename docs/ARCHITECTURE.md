# Architecture

`vibe-chaperone` is built around a simple goal: give AI-assisted Roblox projects the same automated discipline as production software repos — with zero Node.js, zero Python, and zero heavy framework lock-in in `v0.1.0`.

## Design Principles
- **Lean toolchain (`rokit.toml`):** Only 5 pinned native binaries — `rojo`, `stylua`, `selene`, `lune`, and `luau-lsp`.
- **Server authority by default:** Clients send intent; the server owns truth, validates every input, and enforces cooldowns.
- **Pure-logic boundary:** Business rules live in pure Luau modules inside `src/shared/logic/` so Lune can unit-test them in milliseconds outside Roblox Studio.
- **Single-source AI rules:** Canonical rules and skills live in `.ai/` and compile deterministically into 4 editor adapters, enforced by drift detection in CI.
- **Cross-platform determinism:** `.gitattributes` enforces Unix LF line endings so Windows developers and Ubuntu CI always agree on formatting and byte-exact rule syncs.

## Project Layout & Rojo Mapping

```text
default.project.json
├── ReplicatedStorage.Shared      <- src/shared/
│   ├── ShopCatalog.luau          <- Single source of truth for prices & limits
│   ├── Remotes.luau              <- Central RemoteEvent/RemoteFunction declarations
│   └── logic/
│       └── PurchaseLogic.luau    <- Pure Luau rules (ZERO game:GetService calls)
├── ServerScriptService.Server    <- src/server/
│   └── ShopService.server.luau   <- Server-authoritative wallet, cooldowns, cleanup
└── StarterPlayerScripts.Client   <- src/client/
    └── ShopController.client.luau <- Thin client caller & feedback listener
```

Outside `src/`:
- `tests/*.spec.luau` — Pure-Luau unit tests discovered automatically by `.lune/test.luau`.
- `.lune/` — Pure-Lune dev CLI (`doctor`, `init`, `new-mechanic`, `sync-ai`, `test`, `check`, plus shared `.lune/lib/terminal.luau`).
- `.ai/` — Canonical AI rules (`.ai/rules.md`) and 8 numbered SDLC skills (`.ai/skills/00-*` through `06-*`).
- `.github/workflows/ci.yml` — Runs `lune run doctor` and `lune run check` on both `ubuntu-latest` and `windows-latest`.

## Server Authority & Pure-Logic Boundary

The included starter shop demonstrates how every mechanic should be structured:

1. **`src/shared/ShopCatalog.luau`** stores item IDs, prices, uniqueness flags, and stack limits in one place. `getById` accepts `unknown` and guards against non-string inputs.
2. **`src/shared/logic/PurchaseLogic.luau`** contains zero Roblox API calls (`game:GetService` is banned here by Gate 4). It rejects:
   - Missing (`nil`) items and invalid negative/non-finite prices
   - `NaN`, `math.huge`, `-math.huge`, negative, zero, decimal, and non-number quantities
   - Duplicate unique items and `quantity > 1` on unique items
   - Purchases exceeding `maxStack`
   - Invalid (`NaN` or negative) player balances and insufficient coins
3. **`src/server/ShopService.server.luau`** maintains player wallets strictly on the server, initializes players on `PlayerAdded` (plus existing players), cleans up on `PlayerRemoving`, enforces a `0.5s` cooldown, delegates validation to `PurchaseLogic.evaluate`, and only mutates state when approved.
4. **`src/client/ShopController.client.luau`** calls `ReplicatedStorage:WaitForChild("Shared")` before requiring via static `ReplicatedStorage.Shared.*` paths. Waiting first ensures safe runtime replication on Roblox clients, while the static path lets `luau-lsp` resolve exact module types through `sourcemap.json`.

## The 7 Guardrail Gates (`lune run check`)

| Gate | Tool / Implementation | What it enforces |
| --- | --- | --- |
| 1. Formatting | `stylua --check src tests .lune` | Consistent tabs, quotes, width, and Unix LF endings across all Luau code. |
| 2. Linting | `selene src tests` | Roblox-specific lint checks (scoped to `src/` and `tests/` so Roblox globals do not clash with Lune's `@lune/*` scripts in `.lune/`). |
| 3. Strict Types | `rojo sourcemap` + `luau-lsp analyze` | Static strict type checking across `src/` with Roblox type definitions auto-cached in `.luau-lsp/globalTypes.d.luau`. |
| 4. Architecture | Comment/string-aware scanner in `.lune/check.luau` | Strips comments and string literals first to avoid false positives, then bans `game:GetService`, `Instance.new`, `script.Parent`, and `workspace`/`Workspace` in `src/shared/logic/`, requires `--!strict` on line 1 across `src/`, `tests/`, and `.lune/`, bans deprecated bare `wait()`/`spawn()`/`delay()` in `src/`, and blocks `.rbxl`/`.rbxlx`/`.env` files (allowing `.env.example`). |
| 5. AI Rule Sync | `lune run sync-ai --check` | Validates every `.ai/skills/*.md` file's SDLC metadata (`# Title`, 1-line summary, `Phase`, `Triggers`, `Exit Gate`, `## Steps`) and performs a byte-exact check confirming all 4 generated adapters match `.ai/`. |
| 6. Unit Tests | `lune run test` | Discovers and runs every `tests/*.spec.luau` suite in pure Lune. |
| 7. Rojo Build | `rojo build -o build.rbxl` | Confirms the Rojo project tree builds cleanly, then deletes the temporary `.rbxl` file immediately. |

## Single-Source AI Rules Compiler (`.lune/sync-ai.luau`)

Different AI coding assistants look for instructions in different file paths. Editing four files by hand guarantees drift.

`lune run sync-ai` reads `.ai/rules.md`, validates the required `## Metadata` (`Phase`, `Triggers`, `Exit Gate`) and `## Steps` sections in every `.ai/skills/*.md` file (sorted deterministically), escapes Markdown table pipes, and compiles an **`SDLC Skill Routing`** table into:
- `AGENTS.md` (Codex, Antigravity, OpenCode, and AGENTS.md-aware tools)
- `CLAUDE.md` (Claude Code)
- `.cursor/rules/roblox-guardrails.mdc` (Cursor, with `alwaysApply: true` frontmatter)
- `.github/copilot-instructions.md` (GitHub Copilot)

Running `lune run sync-ai --check` (Gate 5) validates schemas first and compares every target byte-for-byte against the compiled output, failing immediately if any skill is incomplete or any adapter file is missing, edited by hand, or saved with CRLF endings.

## Mechanic Scaffolding (`lune run new-mechanic`)

To keep new mechanics aligned with Phases 3 & 4 without manual boilerplate, `lune run new-mechanic <PascalCaseName>` generates three formatted, `--!strict` starter files (refusing to overwrite existing files):
- `src/shared/<Name>Config.luau` — shared tuning constants
- `src/shared/logic/<Name>Logic.luau` — pure Luau validation module (zero Roblox runtime calls)
- `tests/<Name>Logic.spec.luau` — pure-Lune unit tests covering happy paths and `NaN`/huge/negative/decimal/non-number edge cases

## Cross-Platform CI

`.github/workflows/ci.yml` runs on every push to `main` and every pull request using a matrix of `ubuntu-latest` and `windows-latest`:
1. Installs Rokit using the official platform installer script.
2. Caches `~/.rokit/tool-storage` and `.luau-lsp`.
3. Authenticates Rokit with `GITHUB_TOKEN` (to avoid API rate limits) and runs `rokit install --no-trust-check`.
4. Runs `lune run doctor` and `lune run check`.
