# SDLC Workflow & Design Rationale

`vibe-chaperone` structures AI-assisted Roblox development around the **6-phase Software Development Life Cycle (SDLC)** plus **2 onboarding entry points** — so both brand-new beginners and developers bringing an existing Studio game follow one clear, enforceable path.

---

## The Complete SDLC Cycle

```mermaid
flowchart TD
    EA["Entry A: New Game (00-setup-new-game.md)"] --> P1
    EB["Entry B: Existing .rbxl (00-adopt-existing-game.md)"] --> P1
    P1["1. Planning (01-planning.md)"] --> P2["2. Analysis (02-analysis.md)"]
    P2 --> P3["3. Design (03-design.md)"]
    P3 --> P4["4. Implementation (04-implementation.md)"]
    P4 --> P5["5. Testing & Integration (05-testing-and-integration.md)"]
    P5 --> P6["6. Maintenance (06-maintenance.md)"]
    P6 --> P1
```

Every generated AI instruction file (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, and `.github/copilot-instructions.md`) contains a validated **SDLC Skill Routing** table compiled directly from `.ai/skills/*.md`.

---

## SDLC Skill Matrix (8 Focused Skills)

| Phase | Skill | File | Triggers | Exit Gate |
| --- | --- | --- | --- | --- |
| Entry A — Onboarding (New Game) | Setup New Game | [00-setup-new-game.md](../.ai/skills/00-setup-new-game.md) | `"set up this project"`, `"first-time setup"`, `"new game from template"` | `lune run doctor` and `lune run check` both pass (7/7 gates), and Rojo is ready to connect. |
| Entry B — Onboarding (Existing Game) | Adopt Existing Studio Game | [00-adopt-existing-game.md](../.ai/skills/00-adopt-existing-game.md) | `"existing game"`, `"migrate .rbxl"`, `"already have a Studio place"` | Backup saved, scripts mapped cleanly via `default.project.json` without touching Workspace, and `lune run check` passes. |
| 1 — Planning | Planning & MVP Scoping | [01-planning.md](../.ai/skills/01-planning.md) | `"new feature"`, `"plan this game"`, `"build an obby/shop/system"`, `"start a milestone"` | User approves a short vertical-slice plan (`"go"`) and a feature/fix branch is created from `main`. |
| 2 — Analysis | Requirements & Threat Analysis | [02-analysis.md](../.ai/skills/02-analysis.md) | `"before designing a mechanic"`, `"check exploit risks"`, `"analyze requirements"` | Written server-vs-client authority split, exploit edge-case list, and persistence/mobile constraints. |
| 3 — Design | System & Module Design | [03-design.md](../.ai/skills/03-design.md) | `"design the modules"`, `"plan data structures"`, `"add remotes or DataStores"` | Clear module map with pure `src/shared/logic/` signatures, shared config values, and remote/DataStore contracts. |
| 4 — Implementation | Vertical-Slice Implementation | [04-implementation.md](../.ai/skills/04-implementation.md) | `"implement the plan"`, `"write the code"`, `"add a new mechanic"` | Code built in small commits, formatted with `stylua`, and `lune run check` passes all 7 gates. |
| 5 — Testing & Integration | Testing, Security Review & Integration | [05-testing-and-integration.md](../.ai/skills/05-testing-and-integration.md) | `"test this feature"`, `"review before PR"`, `"playtest in Studio"`, `"ship PR"` | `lune run check` passes 7/7, diff security review is clean, Studio playtest done, and Ubuntu + Windows CI pass on the PR. |
| 6 — Maintenance | Maintenance, Debugging & Handoff | [06-maintenance.md](../.ai/skills/06-maintenance.md) | `"fix a bug"`, `"handoff"`, `"end session"`, `"cut a release"`, `"upgrade tools"` | Bug has a passing regression test (with `lune run check` green), or `docs/HANDOFF.md` / `CHANGELOG.md` is updated and committed. |

---

## Design Rationale (IMRaD)

### Introduction
AI coding assistants help beginners and solo Roblox developers generate Luau scripts rapidly, but unguided "vibe coding" creates recurring engineering failures: trusting client-sent prices or quantities, mixing Roblox runtime services into core math (preventing automated testing), omitting `--!strict`, committing binary `.rbxl` files, and letting editor instruction files drift apart across tools.

**vibe-chaperone** pairs a **structured 8-skill SDLC workflow** with **deterministic, automated guardrails** powered solely by a lean Roblox-native toolchain (`Rojo`, `Rokit`, `Lune`, `StyLua`, `Selene`, `luau-lsp`) with zero Node.js or Python dependencies.

### Methods
The architecture combines four reinforcing mechanisms:
1. **Single-Source SDLC Knowledge Base (`.ai/` -> 4 Adapters):** Canonical rules (`.ai/rules.md`) and 8 numbered skills (`.ai/skills/00-*` through `06-*`) are validated for required metadata (`# Title`, 1-line summary, `Phase`, `Triggers`, `Exit Gate`, `## Steps`) and compiled into `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, and `.github/copilot-instructions.md` by `.lune/sync-ai.luau`.
2. **Server-Authoritative Pure-Logic Boundary:** Game math, validation, and rules live in `src/shared/logic/` with zero Roblox runtime dependencies, tested outside Studio by `lune run test` and scaffolded in one command via `lune run new-mechanic <Name>`.
3. **Seven Automated Guardrail Gates (`lune run check`):** Enforces formatting (`stylua`), linting (`selene`), static strict typing (`rojo sourcemap` + `luau-lsp analyze`), comment/string-aware architectural boundaries (pure logic, `--!strict`, deprecated `wait`/`spawn`/`delay`, `.rbxl`/`.env` guards), byte-exact AI sync + skill schema validation, pure-Lune unit tests, and `rojo build`.
4. **Cross-Platform CI:** GitHub Actions executes `lune run doctor` and `lune run check` on both `ubuntu-latest` and `windows-latest` for every push to `main` and every pull request, with `.gitattributes` enforcing Unix LF endings.

### Results
Across the `v0.1.0` and `v0.2.0` pull requests:
- **Deterministic cross-platform CI:** All 7/7 guardrail gates pass cleanly on both `ubuntu-latest` (~6–11s) and `windows-latest` (~19–29s).
- **Fast exploit/edge-case verification:** 18 unit tests in `tests/PurchaseLogic.spec.luau` cover happy paths and reject `NaN`, `math.huge`, `-math.huge`, negative/zero/decimal/non-number quantities, duplicate unique items, and stack overflow in milliseconds outside Studio.
- **Verified negative tests:** Automated checks were confirmed to catch (a) `game:GetService`, `Instance.new`, `script.Parent`, and `workspace` in `src/shared/logic/`, (b) deprecated `wait()` calls in `src/` (without false-positiving on `task.wait()` or strings), (c) stray `.env` secret files, (d) hand-edited AI adapters (`CLAUDE.md`), and (e) incomplete SDLC skill metadata.
- **Safe scaffolding:** Isolated tests confirmed `lune run init --name "Sky Obby"`, `lune run init --name "Sky Obby" --clean`, and `lune run new-mechanic DailyReward` all pass 7/7 gates immediately, and `new-mechanic` refuses to overwrite existing files.

### Discussion
Two practical lessons shaped the final design:
- **Prompt rules alone fail; linters alone lack context.** Soft rules drift as AI chats grow longer, while linters do not know *why* a repository separates pure logic from server services or asks for a plan before editing. Coupling SDLC skills with executable gates creates a reliable self-correcting loop.
- **Eight sharp skills beat twenty noisy ones.** Covering **both** starting scenarios (`00-setup-new-game` and `00-adopt-existing-game`) plus the **6 SDLC phases** gives complete lifecycle coverage while keeping generated routing tables compact enough for AI models to follow accurately.

### Scope & Limitations
- **In scope:** Roblox code architecture, server authority, pure-Luau testing, strict typing, Git/PR hygiene, multi-editor AI rule sync, and optional Studio MCP playtest guidance.
- **Intentionally out of scope:** 3D modeling/Blender pipelines, map building, animations, sound design, and live-ops marketing. Scoping strictly to **game systems & code architecture** keeps the toolchain lean and testable.
- **Technical limits:**
  - Lune runs pure Luau only — physics, UI layout, replication timing, `DataStoreService`, and multi-player race conditions still require live Roblox Studio testing.
  - Static pattern scanning in Gate 4 is fast and catches common leaks, but does not replace human or AI diff security review (Phase 5 Tier 2).
  - Different AI models vary in how reliably they load referenced `.ai/skills/*.md` files unless explicitly prompted by the user or routed via clear cues.
