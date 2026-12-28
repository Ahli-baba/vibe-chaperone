<!-- GENERATED FILE — DO NOT EDIT DIRECTLY. Edit .ai/rules.md or .ai/skills/*.md and run 'lune run sync-ai'. -->

<!-- Adapter for Claude Code. Read relevant .ai/skills/*.md files before specialized tasks and run 'lune run check' before committing. -->

# Vibe-Chaperone Rules

Follow these rules whenever you work in this Roblox repository.

## 1. Speak in plain English
- Explain what you are doing in short, simple sentences without unnecessary jargon.
- If an action is risky or cannot be undone by Git (such as changing Workspace models in Roblox Studio), warn the user clearly first.
- If you are unsure about a Roblox API or tool behavior, say so instead of guessing.

## 2. Plan first, then wait for "go"
- Before creating, editing, or deleting any file, follow Planning & Analysis (`.ai/skills/01-planning.md` and `.ai/skills/02-analysis.md`) and share a short plan: what changes, which files are involved, and how you will test it.
- Wait for the user to reply **"go"** before making edits.
- Reading files or answering questions does not require approval.

## 3. Server authority (never trust the client)
- The server decides everything that matters: coins, prices, purchases, inventory, cooldowns, progress, and damage.
- Never trust numbers, prices, balances, or targets sent by the client.
- On the server, validate item existence, finite numbers (reject `NaN`, `math.huge`, and `-math.huge`), whole-number quantities, ownership, stack limits, and cooldowns.

## 4. Keep pure logic testable (`src/shared/logic/`)
- Put game math, purchase validation, reward formulas, and rules in pure Luau modules inside `src/shared/logic/`.
- Modules in `src/shared/logic/` must **never** call `game:GetService`, touch `workspace`, or call `Instance.new` so Lune can unit-test them in milliseconds outside Roblox Studio.
- Add matching unit tests in `tests/*.spec.luau` covering both happy paths and exploit/edge cases.

## 5. Strict Luau and clean structure
- Put `--!strict` on line 1 of every `.luau` file.
- Keep tuning values (prices, limits, cooldowns) in shared catalog/config modules rather than scattering magic numbers.
- Declare all `RemoteEvent` and `RemoteFunction` names in `src/shared/Remotes.luau`.
- On the client, call `ReplicatedStorage:WaitForChild("Shared")` before requiring via the static `ReplicatedStorage.Shared.*` path so strict `luau-lsp` type checking keeps working.
- Design player controls and UI for mobile/touch too (never require keyboard-only actions).
- Use current task APIs (`task.wait`, `task.spawn`, `task.delay`) instead of deprecated globals (`wait`, `spawn`, `delay`).

## 6. Run the guardrails — never bypass them
- Run `lune run check` before every commit and never commit if any gate fails.
- **Never** delete `--!strict`, skip or delete tests, or weaken lint rules just to make `lune run check` pass. Fix the root cause.
- Format code with `stylua src tests .lune`.
- When you edit `.ai/rules.md` or `.ai/skills/*.md`, run `lune run sync-ai` so all generated AI instruction files stay in sync.

## 7. Git hygiene and safety
- Work on short-lived branches (`feature/<name>`, `fix/<name>`, `chore/<name>`, `docs/<name>`), never directly on `main`.
- Commit small working chunks with clear prefixes (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`).
- Never add `Co-Authored-By` trailers unless the user explicitly asks for them.
- Never commit Roblox Studio place files (`*.rbxl`, `*.rbxlx`) or secrets (API keys, tokens, webhook URLs, `.env`).
- Always ask before pushing, opening pull requests, merging, deleting branches, or rewriting Git history.

## 8. SDLC workflow and session continuity
- Follow the numbered skills in `.ai/skills/00-*` through `.ai/skills/06-*` so every task moves cleanly from onboarding/planning through testing and maintenance.
- If `docs/HANDOFF.md` exists, read it at the start of a new chat to pick up where the last session stopped.
- Before wrapping up a session, update `docs/HANDOFF.md` using `.ai/skills/06-maintenance.md`.

## SDLC Skill Routing

Follow the Software Development Life Cycle (SDLC) in order. Read the matching skill file before starting a phase:

| Phase | Skill | File | When to use (Triggers) | Exit Gate |
| --- | --- | --- | --- | --- |
| Entry B — Onboarding (Existing Game) | Adopt Existing Studio Game | `.ai/skills/00-adopt-existing-game.md` | "existing game", "migrate .rbxl", "already have a Studio place" | Backup saved, scripts mapped cleanly via `default.project.json` without touching Workspace, and `lune run check` passes. |
| Entry A — Onboarding (New Game) | Setup New Game | `.ai/skills/00-setup-new-game.md` | "set up this project", "first-time setup", "new game from template" | `lune run doctor` and `lune run check` both pass (7/7 gates), and Rojo is ready to connect. |
| 1 — Planning | Planning & MVP Scoping | `.ai/skills/01-planning.md` | "new feature", "plan this game", "build an obby/shop/system", "start a milestone" | User approves a short vertical-slice plan ("go") and a feature/fix branch is created from `main`. |
| 2 — Analysis | Requirements & Threat Analysis | `.ai/skills/02-analysis.md` | "before designing a mechanic", "check exploit risks", "analyze requirements" | Written server-vs-client authority split, exploit edge-case list, and persistence/mobile constraints. |
| 3 — Design | System & Module Design | `.ai/skills/03-design.md` | "design the modules", "plan data structures", "add remotes or DataStores" | Clear module map with pure `src/shared/logic/` signatures, shared config values, and remote/DataStore contracts. |
| 4 — Implementation | Vertical-Slice Implementation | `.ai/skills/04-implementation.md` | "implement the plan", "write the code", "add a new mechanic" | Code built in small commits, formatted with `stylua`, and `lune run check` passes all 7 gates. |
| 5 — Testing & Integration | Testing, Security Review & Integration | `.ai/skills/05-testing-and-integration.md` | "test this feature", "review before PR", "playtest in Studio", "ship PR" | `lune run check` passes 7/7, diff security review is clean, Studio playtest done, and Ubuntu + Windows CI pass on the PR. |
| 6 — Maintenance | Maintenance, Debugging & Handoff | `.ai/skills/06-maintenance.md` | "fix a bug", "handoff", "end session", "cut a release", "upgrade tools" | Bug has a passing regression test (with `lune run check` green), or `docs/HANDOFF.md` / `CHANGELOG.md` is updated and committed. |
