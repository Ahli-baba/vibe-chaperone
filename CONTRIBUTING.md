# Contributing to vibe-chaperone

Thanks for helping improve **vibe-chaperone**! Keeping contributions small and readable helps both beginners and maintainers.

## Getting Set Up
1. Install [Git](https://git-scm.com/downloads) and [Rokit](https://github.com/rojo-rbx/rokit#installation).
2. Run `rokit install` inside the repository (run `rokit trust JohnnyMorganz/luau-lsp` first if prompted).
3. Run `lune run doctor` to confirm everything shows `[PASS]`.

## Workflow
1. Create a short-lived branch from an up-to-date `main`:
   - `feature/<short-name>` — new features or helpers
   - `fix/<short-name>` — bug fixes
   - `docs/<short-name>` — documentation updates
   - `chore/<short-name>` — tooling, config, or CI changes
2. Use clear commit prefixes: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
3. Keep changes focused — one feature or fix per pull request.

## Editing AI Rules and Skills
Never edit `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, or `.github/copilot-instructions.md` by hand.

Instead:
1. Edit `.ai/rules.md` or `.ai/skills/*.md`.
2. Run `lune run sync-ai` to regenerate all 4 adapters.
3. Commit both the `.ai/` source file and the regenerated adapters together.

## Before Opening a Pull Request
Run:

```sh
lune run check
```

All 7 guardrail gates must pass locally and in GitHub Actions (`ubuntu-latest` and `windows-latest`):
- `stylua --check src tests .lune` (format with `stylua src tests .lune`)
- `selene src tests`
- `rojo sourcemap` + `luau-lsp analyze`
- Architectural guardrails (pure `src/shared/logic/`, `--!strict` headers, no `.rbxl`/`.rbxlx` files)
- `lune run sync-ai --check`
- `lune run test`
- `rojo build`

## Safety Reminders
- Never commit Roblox Studio place files (`*.rbxl`, `*.rbxlx`) or secrets (API keys, tokens, webhook URLs).
- Keep all docs, error messages, and comments in plain English.
