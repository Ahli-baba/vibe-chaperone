# vibe-chaperone

> Adult supervision for AI-assisted Roblox development — complete 6-phase SDLC skills, pure-Luau testing, and 7 automated guardrail gates (Rojo + Rokit + Lune).

[![CI](https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml/badge.svg)](https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Luau: Strict](https://img.shields.io/badge/Luau-strict-00A2FF.svg)](.luaurc)
[![Runtime: Pure Lune + Rokit](https://img.shields.io/badge/runtime-pure%20Lune%20%2B%20Rokit-brightgreen.svg)](rokit.toml)

AI coding assistants are fast at writing Roblox scripts — and just as fast at trusting the client, leaking `game:GetService` or `workspace` into untestable logic, using deprecated `wait()` calls, skipping `--!strict`, and letting editor rule files drift apart.

**vibe-chaperone** is a lean, zero-Node, zero-Python Roblox starter template that pairs a **complete 8-skill SDLC workflow** (covering both brand-new games and existing Studio `.rbxl` places) with **deterministic, automated guardrails** across **Claude Code, Cursor, Codex, Antigravity, and GitHub Copilot**.

---

## Fastest Start (Copy-Paste AI Prompts)

### Starting a brand-new game
Click **Use this template**, open the folder in your AI editor, and paste:

```text
Read .ai/skills/00-setup-new-game.md and help me set up this Roblox project step by step in plain English.
```

### Bringing an existing Roblox Studio `.rbxl` game
Paste this instead so your Workspace maps stay untouched:

```text
Read .ai/skills/00-adopt-existing-game.md and help me bring my existing Studio game into Rojo safely without losing Workspace.
```

---

## 60-Second CLI Quickstart

```sh
# 1. Install pinned tools (rojo, stylua, selene, lune, luau-lsp)
rokit install

# 2. Verify your environment and config files
lune run doctor

# 3. Rename the template for your game (add --clean to remove the starter shop)
lune run init --name "My Game"

# 4. Scaffold a new server-authoritative mechanic (config + pure logic + unit tests)
lune run new-mechanic DailyReward

# 5. Run all 7 automated guardrail gates
lune run check
```

> New to Rojo, Rokit, or Git? Read [docs/START_HERE.md](docs/START_HERE.md) for the step-by-step beginner guide.

---

## Project Layout (What You Actually Touch)

There are several config files in the root folder because Git, Rojo, Rokit, StyLua, Selene, Luau LSP, and AI editors auto-discover them there. **As a developer, you only ever work in 2–3 folders:**

- **`src/`** — Your Roblox game code (`shared/`, `shared/logic/`, `server/`, `client/`)
- **`tests/`** — Fast pure-Luau unit tests (`*.spec.luau`)
- **`.ai/`** *(optional)* — Edit here only if you want to customize AI rules or skills, then run `lune run sync-ai`

Everything else in the root (`rokit.toml`, `stylua.toml`, `selene.toml`, `.luaurc`, `default.project.json`, `AGENTS.md`, `CLAUDE.md`) is automatic plumbing you rarely need to open.

---

## SDLC Workflow & Architecture at a Glance

```mermaid
flowchart LR
    subgraph ENTRY["Entry Points"]
        EA["New Game (00-setup-new-game)"]
        EB["Existing .rbxl (00-adopt-existing-game)"]
    end

    subgraph SDLC["6-Phase SDLC Cycle (.ai/skills/)"]
        P1["1. Planning"] --> P2["2. Analysis"]
        P2 --> P3["3. Design"]
        P3 --> P4["4. Implementation"]
        P4 --> P5["5. Testing & Integration"]
        P5 --> P6["6. Maintenance"]
        P6 --> P1
    end

    EA --> P1
    EB --> P1

    SDLC --> SYNC["lune run sync-ai (schema + routing)"]
    SYNC --> ADAPTERS["AGENTS.md / CLAUDE.md / Cursor / Copilot"]
    CODE["src/ + tests/ + .lune/"] --> CHECK["lune run check (7 Gates)"]
    ADAPTERS --> CHECK
    CHECK --> CI["GitHub Actions (Ubuntu + Windows)"]
    CODE --> ROJO["rojo serve / rojo build"]
    ROJO --> STUDIO["Roblox Studio"]
```

---

## Complete SDLC Skill Set (8 Focused Skills)

Every skill in `.ai/skills/` has validated metadata (`Phase`, `Triggers`, `Exit Gate`) and compiles into an **SDLC Skill Routing** table across all 4 AI editors:

| Phase | Skill | File | Purpose |
| --- | --- | --- | --- |
| Entry A | Setup New Game | [00-setup-new-game.md](.ai/skills/00-setup-new-game.md) | Tool install, `lune run init`, first check, Studio connect |
| Entry B | Adopt Existing Game | [00-adopt-existing-game.md](.ai/skills/00-adopt-existing-game.md) | Safely migrate an existing `.rbxl` without touching Workspace |
| 1. Planning | Planning & MVP Scoping | [01-planning.md](.ai/skills/01-planning.md) | 30-second player loop, vertical slice, branch plan, wait for `"go"` |
| 2. Analysis | Requirements & Threat Analysis | [02-analysis.md](.ai/skills/02-analysis.md) | Server authority vs. client intent, exploit list, persistence & mobile |
| 3. Design | System & Module Design | [03-design.md](.ai/skills/03-design.md) | Config tuning, pure-logic APIs, `Remotes.luau`, safe DataStore schema |
| 4. Implementation | Vertical-Slice Implementation | [04-implementation.md](.ai/skills/04-implementation.md) | Strict build order, `--!strict`, `task.*` APIs, small commits |
| 5. Testing & Integration | Testing, Security Review & Integration | [05-testing-and-integration.md](.ai/skills/05-testing-and-integration.md) | 7 gates, diff exploit review, Studio MCP + manual playtest, PR + CI |
| 6. Maintenance | Maintenance, Debugging & Handoff | [06-maintenance.md](.ai/skills/06-maintenance.md) | Regression-test-first fixes, `docs/HANDOFF.md`, releases & upgrades |

> Read [docs/SDLC_WORKFLOW.md](docs/SDLC_WORKFLOW.md) for the full lifecycle matrix and IMRaD design rationale (Introduction, Methods, Results, Discussion, Scope & Limitations).

---

## The 7 Automated Guardrail Gates

Every commit and pull request runs `lune run check`:

| Gate | Check | What it catches |
| --- | --- | --- |
| 1 | `stylua --check src tests .lune` | Inconsistent formatting or CRLF/LF line endings |
| 2 | `selene src tests` | Common Roblox bugs, dead locals, and lint issues |
| 3 | `rojo sourcemap` + `luau-lsp analyze` | Strict `--!strict` type errors using cached Roblox type defs |
| 4 | Architectural guardrails | Comment/string-aware checks: bans `game:GetService`, `Instance.new`, `script.Parent`, and `workspace`/`Workspace` in `src/shared/logic/`, requires `--!strict` on line 1, bans deprecated bare `wait()`/`spawn()`/`delay()` in `src/`, and blocks `.rbxl`/`.rbxlx`/`.env` files |
| 5 | `lune run sync-ai --check` | Incomplete SDLC skill metadata or any drift between `.ai/` and the 4 generated AI adapters |
| 6 | `lune run test` | Failing pure-Luau unit tests in `tests/*.spec.luau` |
| 7 | `rojo build -o build.rbxl` | Broken Rojo project structure (deletes the temp `.rbxl` file right after) |

---

## See the Guardrails Work

Try any of these to watch `vibe-chaperone` catch mistakes with plain-English fixes:

### 1. Leak Roblox APIs or deprecated globals into pure logic
Add a temporary file `src/shared/logic/_temp_gate4_test.luau` containing `workspace`, `Instance.new("Part")`, `script.Parent`, and `wait(1)`, then run `lune run check`:

```text
[FAIL] Gate 4: Architectural guardrails (4 violation(s))
       -> src/shared/logic/_temp_gate4_test.luau calls Instance.new — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau references script.Parent — keep src/shared/logic/ free of Roblox hierarchy references.
       -> src/shared/logic/_temp_gate4_test.luau references workspace/Workspace — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau calls deprecated wait() — use task.wait() instead.
```

*(Strings and `task.wait(1)` produce zero false positives.)*

### 2. Hand-edit a generated adapter or break a skill's metadata
Append a comment to `CLAUDE.md` — or create a skill file missing `## Metadata` — and run `lune run check`:

```text
[FAIL] Gate 5: AI rules sync (sync-ai --check)
       | [FAIL] Invalid skill schema: .ai/skills/99-invalid-test.md
       |        -> Missing '- **Phase:** ...' under '## Metadata'.
       |        -> Missing '- **Triggers:** ...' under '## Metadata'.
       |        -> Missing '- **Exit Gate:** ...' under '## Metadata'.
       |        -> Missing '## Steps' section.
```

Run `lune run sync-ai` once fixed to regenerate all 4 adapters cleanly.

### 3. Scaffold a tested pure-logic mechanic in one command
```sh
lune run new-mechanic DailyReward
```

Creates `src/shared/DailyRewardConfig.luau`, pure `src/shared/logic/DailyRewardLogic.luau`, and `tests/DailyRewardLogic.spec.luau` — formatted with `stylua`, refusing to overwrite existing files, and passing all 7/7 gates immediately.

---

## Starter Example Included

The repo ships with a small, generic **server-authoritative item shop** demonstrating the full pattern:

- [`src/shared/ShopCatalog.luau`](src/shared/ShopCatalog.luau) — single source of truth for item prices, uniqueness, and stack limits.
- [`src/shared/logic/PurchaseLogic.luau`](src/shared/logic/PurchaseLogic.luau) — pure Luau validation rejecting `NaN`, `math.huge`, `-math.huge`, negative/zero/decimal/non-number quantities, unknown items, duplicate unique items, `maxStack` overflow, invalid balances, and insufficient coins.
- [`src/shared/Remotes.luau`](src/shared/Remotes.luau) — central remote names and typed helpers.
- [`src/server/ShopService.server.luau`](src/server/ShopService.server.luau) — server-owned wallets, `0.5s` cooldown check, `PlayerRemoving` cleanup, delegates validation to `PurchaseLogic`.
- [`src/client/ShopController.client.luau`](src/client/ShopController.client.luau) — thin client listener using a static `ReplicatedStorage.Shared` path (after `WaitForChild("Shared")`) for strict `luau-lsp` typing.
- [`tests/PurchaseLogic.spec.luau`](tests/PurchaseLogic.spec.luau) — 18 unit tests running directly in Lune without Roblox Studio.

Want a blank slate instead? Run `lune run init --name "My Game" --clean`.

---

## Commands Reference

| Command | Purpose |
| --- | --- |
| `lune run doctor` | Checks Git, Rokit, all 5 pinned tools, config files, and optional `gh` CLI |
| `lune run init --name "<Name>"` | Renames the project and re-syncs AI adapters (`--clean`, `--dry-run`, `--help`) |
| `lune run new-mechanic <Name>` | Scaffolds `<Name>Config`, pure `<Name>Logic`, and `<Name>Logic.spec` (`--dry-run`, `--help`) |
| `lune run sync-ai` | Validates SDLC skills and compiles `.ai/` into all 4 AI adapters (`--check` for CI) |
| `lune run test` | Discovers and runs every `tests/*.spec.luau` unit test file in pure Lune |
| `lune run check` | Runs all 7 automated guardrail gates in order |
| `stylua src tests .lune` | Formats all Luau scripts to match `stylua.toml` |
| `rojo serve` | Live-syncs `src/` into Roblox Studio |

---

## Scope & Documentation

`vibe-chaperone` focuses strictly on **Roblox game systems and code architecture** (not 3D modeling/Blender, map building, or sound design).

- [docs/START_HERE.md](docs/START_HERE.md) — plain-English beginner walkthrough (plus existing `.rbxl` guidance)
- [docs/SDLC_WORKFLOW.md](docs/SDLC_WORKFLOW.md) — 6-phase SDLC skill matrix & IMRaD design rationale
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — Rojo mapping, 7 gates, `sync-ai` schema validation, and `new-mechanic` scaffold
- [docs/STUDIO_MCP.md](docs/STUDIO_MCP.md) — optional Level 2 live playtesting with Roblox Studio MCP
- [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) — branch workflow, commit style, and guardrail rules
- [CHANGELOG.md](CHANGELOG.md) — release notes (`v0.1.0` → `v0.2.0`)
- [LICENSE](LICENSE) — MIT License
