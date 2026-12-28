# Changelog

All notable changes to **vibe-chaperone** will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-12-29

### Added
- **Complete 8-skill SDLC architecture (PR #7):** Replaced the 4 `v0.1.0` skill files with 2 onboarding entry points (`00-setup-new-game.md`, `00-adopt-existing-game.md`) and 6 numbered SDLC phase skills (`01-planning.md` through `06-maintenance.md`), each with standardized `## Metadata` (`Phase`, `Triggers`, `Exit Gate`).
- **SDLC skill schema validation & routing table (PR #8):** Upgraded `.lune/sync-ai.luau` to validate required metadata and `## Steps` in both sync and `--check` modes, escape table pipes, and compile a structured `## SDLC Skill Routing` table into all 4 AI adapters.
- **Tighter Gate 4 & mechanic scaffold (PR #9):** Upgraded `.lune/check.luau` with a comment/string-aware scanner banning `game:GetService`, `Instance.new`, `script.Parent`, and `workspace`/`Workspace` in `src/shared/logic/`, banning deprecated bare `wait()`/`spawn()`/`delay()` in `src/`, and blocking stray `.env` secret files; added `lune run new-mechanic <Name>` with overwrite protection and `--dry-run`.
- **SDLC & IMRaD documentation (PR #10):** Added `docs/SDLC_WORKFLOW.md` (Mermaid cycle diagram, 8-skill matrix, and IMRaD design rationale), updated `docs/START_HERE.md` and `docs/ARCHITECTURE.md`, and upgraded the flagship `README.md` with dual new/existing-game copy-paste prompts.

### Changed
- Strengthened `.ai/rules.md` with mobile-first controls, `workspace`/`Instance.new` pure-logic boundaries, explicit never-bypass-guardrails rules, and `00`–`06` SDLC routing.
- Moved `CONTRIBUTING.md` to `.github/CONTRIBUTING.md` and added a beginner **Project Layout (What You Actually Touch)** guide in `README.md` (PR #11).

## [0.1.0] - 2026-12-28

### Added
- **Pinned toolchain & doctor (PR #1):** `rokit.toml` (`rojo@7.8.1`, `stylua@2.7.0`, `selene@0.33.0`, `lune@0.11.2`, `luau-lsp@1.71.0`), `default.project.json`, `stylua.toml`, `selene.toml`, `.luaurc`, shared `.lune/lib/terminal.luau` helper, and `lune run doctor` diagnostics.
- **Starter server-authoritative shop & pure-Lune tests (PR #2):** `src/shared/ShopCatalog.luau`, pure `src/shared/logic/PurchaseLogic.luau` (blocking `NaN`, `math.huge`, `-math.huge`, negative/zero/decimal/non-number quantities, duplicate unique items, `maxStack` overflow, invalid balances, and insufficient coins), `src/shared/Remotes.luau`, `src/server/ShopService.server.luau`, `src/client/ShopController.client.luau`, `.lune/test.luau`, and 18 unit tests in `tests/PurchaseLogic.spec.luau`.
- **7-gate guardrails & cross-platform CI (PR #3):** `.gitattributes` enforcing Unix LF endings, `lune run check` with `stylua`, `selene`, `rojo sourcemap` + `luau-lsp analyze` (auto-cached Roblox type defs), architectural boundary checks, `sync-ai --check` integration, `lune run test`, and `rojo build`, plus `.github/workflows/ci.yml` running on both `ubuntu-latest` and `windows-latest`.
- **Single-source AI rules & sync compiler (PR #4):** Canonical `.ai/rules.md` and 4 modular skills (`first-time-setup`, `roblox-architecture`, `studio-mcp-playtest`, `session-handoff`), `.lune/sync-ai.luau` with `--check` drift detection, and generated adapters (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, `.github/copilot-instructions.md`).
- **Project initializer (PR #5):** `lune run init` supporting `--name`, `--clean` (minimal `--!strict` blank-slate stubs + unit test), `--dry-run`, `--help`, and interactive prompt fallback.
- **Documentation & release readiness (PR #6):** Portfolio `README.md` with badges, copy-paste AI setup prompt, Mermaid architecture diagram, and guardrail demo, plus `docs/START_HERE.md`, `docs/ARCHITECTURE.md`, `docs/STUDIO_MCP.md`, `CONTRIBUTING.md`, and `CHANGELOG.md`.
