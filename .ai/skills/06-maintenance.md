# Maintenance, Debugging & Handoff

Fix bugs with regression tests first, keep docs/HANDOFF.md current between chats, and manage releases safely.

## Metadata
- **Phase:** 6 — Maintenance
- **Triggers:** "fix a bug", "handoff", "end session", "cut a release", "upgrade tools"
- **Exit Gate:** Bug has a passing regression test (with `lune run check` green), or `docs/HANDOFF.md` / `CHANGELOG.md` is updated and committed.

## Steps
1. **Debug and fix root causes (regression test first)**
   - Reproduce the exact bug first (read the full error message, stack trace, or Studio Output log).
   - For logic bugs, write a **failing unit test** in `tests/*.spec.luau` first, then fix the root cause so the test passes and stays protected forever.
   - **Never** delete `--!strict`, skip or weaken tests, or suppress lint rules just to make `lune run check` pass.

2. **Session handoff (`docs/HANDOFF.md`)**
   - Every new AI chat starts with a blank memory. Update `docs/HANDOFF.md` at the end of a session or whenever the user says *"handoff"*:

```markdown
# Project Handoff

## Goal
<One-sentence summary of the current milestone or feature>

## Branch & Status
- Branch: `<branch-name>`
- Last commit: `<short-hash> <message>`
- Checks: `lune run check` passing / failing (<details>)

## What's Done
- <Short bullet of completed work>

## Exact Next Step
<The single next task to start in the next chat>

## Open Questions
- <Any decision waiting on the user, or "None">

## Ready-to-Paste Next Prompt
Read `docs/HANDOFF.md` and run `git status` and `git branch`. Then propose a short plan for <next step> and wait for my "go".
```

3. **Releases and safe upgrades**
   - Update `CHANGELOG.md` before each release and ask the user before creating or pushing SemVer Git tags (`v0.x.y`).
   - Keep DataStore schemas backward-compatible with explicit version migrations when evolving saved data.
   - After updating tool versions in `rokit.toml`, run `rokit install`, `lune run doctor`, and `lune run check`.
