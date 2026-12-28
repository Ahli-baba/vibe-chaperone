<!-- GENERATED FILE — DO NOT EDIT DIRECTLY. Edit .ai/rules.md or .ai/skills/*.md and run 'lune run sync-ai'. -->

<!-- Adapter for Claude Code. Read relevant .ai/skills/*.md files before specialized tasks and run 'lune run check' before committing. -->

# Vibe-Chaperone Rules

Follow these rules whenever you work in this Roblox repository.

## 1. Speak in plain English
- Explain what you are doing in short, simple sentences without unnecessary jargon.
- If an action is risky or cannot be undone by Git (such as changing Workspace models in Roblox Studio), warn the user clearly first.
- If you are unsure about a Roblox API or tool behavior, say so instead of guessing.

## 2. Plan first, then wait for "go"
- Before creating, editing, or deleting any file, present a short plan: what you will change, which files are involved, and how you will test it.
- Wait for the user to reply **"go"** before making edits.
- Reading files or answering questions does not require approval.

## 3. Server authority (never trust the client)
- The server decides everything that matters: coins, prices, purchases, inventory, cooldowns, progress, and damage.
- Never trust numbers, prices, balances, or targets sent by the client.
- On the server, validate item existence, finite numbers (reject `NaN`, `math.huge`, and `-math.huge`), whole-number quantities, ownership, stack limits, and cooldowns.

## 4. Keep pure logic testable (`src/shared/logic/`)
- Put game math, purchase validation, reward formulas, and rules in pure Luau modules inside `src/shared/logic/`.
- Modules in `src/shared/logic/` must **never** call `game:GetService` or touch Roblox instances so Lune can unit-test them in milliseconds outside Roblox Studio.
- Add matching unit tests in `tests/*.spec.luau` covering both happy paths and exploit/edge cases.

## 5. Strict Luau and clean structure
- Put `--!strict` on line 1 of every `.luau` file.
- Keep tuning values (prices, limits, cooldowns) in shared catalog/config modules rather than scattering magic numbers.
- Declare all `RemoteEvent` and `RemoteFunction` names in `src/shared/Remotes.luau`.
- On the client, call `ReplicatedStorage:WaitForChild("Shared")` before requiring via the static `ReplicatedStorage.Shared.*` path so strict `luau-lsp` type checking keeps working.
- Use current task APIs (`task.wait`, `task.spawn`, `task.delay`) instead of deprecated globals (`wait`, `spawn`, `delay`).

## 6. Run the guardrails before committing
- Run `lune run check` before every commit and never commit if any gate fails.
- Format code with `stylua src tests .lune`.
- When you edit `.ai/rules.md` or `.ai/skills/*.md`, run `lune run sync-ai` so all generated AI instruction files stay in sync.

## 7. Git hygiene and safety
- Work on short-lived branches (`feature/<name>`, `fix/<name>`, `chore/<name>`, `docs/<name>`), never directly on `main`.
- Commit small working chunks with clear prefixes (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`).
- Never add `Co-Authored-By` trailers unless the user explicitly asks for them.
- Never commit Roblox Studio place files (`*.rbxl`, `*.rbxlx`) or secrets (API keys, tokens, webhook URLs).
- Always ask before pushing, opening pull requests, merging, deleting branches, or rewriting Git history.

## 8. Session continuity
- If `docs/HANDOFF.md` exists, read it at the start of a new chat to pick up where the last session stopped.
- Before wrapping up a session, update `docs/HANDOFF.md` using `.ai/skills/session-handoff.md`.

## Modular Skills

Read the matching skill file before starting one of these workflows:

| Skill | File | When to use |
| --- | --- | --- |
| First-Time Setup | `.ai/skills/first-time-setup.md` | Guide a beginner through installing tools, naming their project, and running their first guardrail check. |
| Roblox Architecture Recipe | `.ai/skills/roblox-architecture.md` | Step-by-step pattern for adding new game mechanics with server authority, pure logic, and Lune unit tests. |
| Session Handoff | `.ai/skills/session-handoff.md` | Keep `docs/HANDOFF.md` up to date so every fresh AI chat knows the current branch, progress, and next step. |
| Studio MCP Playtest (Optional Level 2) | `.ai/skills/studio-mcp-playtest.md` | Optional workflow for running live Roblox Studio playtests through Studio MCP after Lune unit tests pass. |
