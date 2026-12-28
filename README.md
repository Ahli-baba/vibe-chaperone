# vibe-chaperone

> Adult supervision for AI-assisted Roblox development (Rojo + Rokit + Lune + automated guardrails).

[![CI](https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml/badge.svg)](https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Luau: Strict](https://img.shields.io/badge/Luau-strict-00A2FF.svg)](.luaurc)
[![Runtime: Pure Lune + Rokit](https://img.shields.io/badge/runtime-pure%20Lune%20%2B%20Rokit-brightgreen.svg)](rokit.toml)

AI coding assistants are fast at writing Roblox scripts — and just as fast at trusting the client, leaking `game:GetService` into untestable logic, forgetting `--!strict`, and letting editor rule files drift apart.

**vibe-chaperone** is a lean, zero-Node, zero-Python Roblox starter template that gives both beginners and experienced engineers automated guardrails, pure-Luau unit testing, and single-source AI instructions that work across **Claude Code, Cursor, Codex, Antigravity, and GitHub Copilot**.

---

## Fastest Start (Copy-Paste AI Prompt)

Click **Use this template**, open the folder in your AI editor, and paste this:

```text
Read .ai/skills/00-setup-new-game.md and help me set up this Roblox project step by step in plain English.
```

Your AI assistant will check your environment, ask for your game's name (and whether to keep or remove the starter shop demo), run `lune run init`, verify all 7 guardrails, and help you connect Roblox Studio.

---

## 60-Second CLI Quickstart

```sh
# 1. Install pinned tools (rojo, stylua, selene, lune, luau-lsp)
rokit install

# 2. Verify your environment and config files
lune run doctor

# 3. Rename the template for your game (add --clean to remove the starter shop)
lune run init --name "My Game"

# 4. Run all 7 automated guardrail gates
lune run check
```

> New to Rojo, Rokit, or Git? Read [docs/START_HERE.md](docs/START_HERE.md) for the step-by-step beginner guide.

---

## Architecture at a Glance

```mermaid
flowchart LR
    AI[".ai/ (Canonical Rules & Skills)"] --> SYNC["lune run sync-ai"]
    SYNC --> AGENTS["AGENTS.md"]
    SYNC --> CLAUDE["CLAUDE.md"]
    SYNC --> CURSOR[".cursor/rules/roblox-guardrails.mdc"]
    SYNC --> COPILOT[".github/copilot-instructions.md"]

    CODE["src/ + tests/ + .lune/"] --> CHECK["lune run check (7 Guardrail Gates)"]
    AGENTS --> CHECK
    CLAUDE --> CHECK
    CURSOR --> CHECK
    COPILOT --> CHECK

    CHECK --> CI["GitHub Actions (Ubuntu + Windows)"]
    CODE --> ROJO["rojo serve / rojo build"]
    ROJO --> STUDIO["Roblox Studio"]
```

---

## The 7 Automated Guardrail Gates

Every commit and pull request runs `lune run check`:

| Gate | Check | What it catches |
| --- | --- | --- |
| 1 | `stylua --check src tests .lune` | Inconsistent formatting or line endings |
| 2 | `selene src tests` | Common Roblox bugs, dead locals, and lint issues |
| 3 | `rojo sourcemap` + `luau-lsp analyze` | Strict `--!strict` type errors using cached Roblox type defs |
| 4 | Architectural guardrails | `game:GetService` inside `src/shared/logic/`, missing `--!strict` headers, and stray `.rbxl`/`.rbxlx` files |
| 5 | `lune run sync-ai --check` | Any drift between `.ai/` and the 4 generated AI instruction files |
| 6 | `lune run test` | Failing pure-Luau unit tests in `tests/*.spec.luau` |
| 7 | `rojo build -o build.rbxl` | Broken Rojo project structure (deletes the temp `.rbxl` file right after) |

---

## See the Guardrails Work

Try either of these in a test branch to watch `lune run check` catch mistakes in plain English:

### 1. Leak `game:GetService` into pure logic (missing `--!strict` too)
Add a temporary file `src/shared/logic/_temp_bad.luau`:

```luau
local _ = game:GetService("Players")
```

Run `lune run check`:

```text
[FAIL] Gate 4: Architectural guardrails (2 violation(s))
       -> src/shared/logic/_temp_bad.luau calls game:GetService — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_bad.luau is missing '--!strict' on line 1.
```

Delete `_temp_bad.luau` and `lune run check` passes again.

### 2. Hand-edit a generated AI adapter
Append a comment to `CLAUDE.md` without editing `.ai/rules.md`, then run `lune run check`:

```text
[FAIL] Gate 5: AI rules sync (sync-ai --check)
       | [FAIL] CLAUDE.md (out of sync with .ai/)
       -> Run 'lune run sync-ai' to regenerate AI instruction files from .ai/.
```

Run `lune run sync-ai` to regenerate all 4 adapters cleanly from `.ai/`.

---

## Starter Example Included

The repo ships with a small, generic **server-authoritative item shop** to demonstrate the pattern end to end:

- [`src/shared/ShopCatalog.luau`](src/shared/ShopCatalog.luau) — single source of truth for item prices, uniqueness, and stack limits.
- [`src/shared/logic/PurchaseLogic.luau`](src/shared/logic/PurchaseLogic.luau) — pure Luau validation (zero `game:GetService` calls) rejecting `NaN`, `math.huge`, `-math.huge`, negative/zero/decimal/non-number quantities, unknown items, duplicate unique items, `maxStack` overflow, invalid balances, and insufficient coins.
- [`src/shared/Remotes.luau`](src/shared/Remotes.luau) — central remote names and typed helpers.
- [`src/server/ShopService.server.luau`](src/server/ShopService.server.luau) — server-owned wallets, `0.5s` cooldown check, `PlayerRemoving` cleanup, delegates math/validation to `PurchaseLogic`.
- [`src/client/ShopController.client.luau`](src/client/ShopController.client.luau) — thin client listener using a static `ReplicatedStorage.Shared` path (after `WaitForChild("Shared")`) for strict `luau-lsp` typing.
- [`tests/PurchaseLogic.spec.luau`](tests/PurchaseLogic.spec.luau) — 18 unit tests running directly in Lune without Roblox Studio.

Want a blank slate instead? Run `lune run init --name "My Game" --clean`.

---

## Commands Reference

| Command | Purpose |
| --- | --- |
| `lune run doctor` | Checks Git, Rokit, all 5 pinned tools, config files, and optional `gh` CLI |
| `lune run init --name "<Name>"` | Renames the project and re-syncs AI adapters (`--clean`, `--dry-run`, `--help`) |
| `lune run sync-ai` | Compiles `.ai/` into `AGENTS.md`, `CLAUDE.md`, Cursor, and Copilot files (`--check` for CI) |
| `lune run test` | Discovers and runs every `tests/*.spec.luau` unit test file in pure Lune |
| `lune run check` | Runs all 7 automated guardrail gates in order |
| `stylua src tests .lune` | Formats all Luau scripts to match `stylua.toml` |
| `rojo serve` | Live-syncs `src/` into Roblox Studio |

---

## Documentation

- [docs/START_HERE.md](docs/START_HERE.md) — plain-English beginner walkthrough
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — design principles, Rojo mapping, 7 gates, and AI rule sync internals
- [docs/STUDIO_MCP.md](docs/STUDIO_MCP.md) — optional Level 2 live playtesting with Roblox Studio MCP
- [CONTRIBUTING.md](CONTRIBUTING.md) — branch workflow, commit style, and guardrail rules
- [CHANGELOG.md](CHANGELOG.md) — release notes (`v0.1.0`)
- [LICENSE](LICENSE) — MIT License
