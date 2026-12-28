# Changelog

All notable changes to **vibe-chaperone** will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-28

### Added
- **Pinned toolchain & doctor (PR #1):** `rokit.toml` (`rojo@7.8.1`, `stylua@2.7.0`, `selene@0.33.0`, `lune@0.11.2`, `luau-lsp@1.71.0`), `default.project.json`, `stylua.toml`, `selene.toml`, `.luaurc`, shared `.lune/lib/terminal.luau` helper, and `lune run doctor` diagnostics.
- **Starter server-authoritative shop & pure-Lune tests (PR #2):** `src/shared/ShopCatalog.luau`, pure `src/shared/logic/PurchaseLogic.luau` (blocking `NaN`, `math.huge`, `-math.huge`, negative/zero/decimal/non-number quantities, duplicate unique items, `maxStack` overflow, invalid balances, and insufficient coins), `src/shared/Remotes.luau`, `src/server/ShopService.server.luau`, `src/client/ShopController.client.luau`, `.lune/test.luau`, and 18 unit tests in `tests/PurchaseLogic.spec.luau`.
- **7-gate guardrails & cross-platform CI (PR #3):** `.gitattributes` enforcing Unix LF endings, `lune run check` with `stylua`, `selene`, `rojo sourcemap` + `luau-lsp analyze` (auto-cached Roblox type defs), architectural boundary checks, `sync-ai --check` integration, `lune run test`, and `rojo build`, plus `.github/workflows/ci.yml` running on both `ubuntu-latest` and `windows-latest`.
- **Single-source AI rules & sync compiler (PR #4):** Canonical `.ai/rules.md` and 4 modular skills (`first-time-setup`, `roblox-architecture`, `studio-mcp-playtest`, `session-handoff`), `.lune/sync-ai.luau` with `--check` drift detection, and generated adapters (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, `.github/copilot-instructions.md`).
- **Project initializer (PR #5):** `lune run init` supporting `--name`, `--clean` (minimal `--!strict` blank-slate stubs + unit test), `--dry-run`, `--help`, and interactive prompt fallback.
- **Documentation & release readiness (PR #6):** Portfolio `README.md` with badges, copy-paste AI setup prompt, Mermaid architecture diagram, and guardrail demo, plus `docs/START_HERE.md`, `docs/ARCHITECTURE.md`, `docs/STUDIO_MCP.md`, `CONTRIBUTING.md`, and `CHANGELOG.md`.
