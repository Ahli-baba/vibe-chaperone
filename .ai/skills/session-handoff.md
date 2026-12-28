# Session Handoff

Keep `docs/HANDOFF.md` up to date so every fresh AI chat knows the current branch, progress, and next step.

## Why this matters
Every new AI chat starts with a blank memory. Keeping a short, accurate `docs/HANDOFF.md` prevents repeated questions, lost context, and accidental edits to the wrong branch.

## When to update
- At the end of a work session or milestone.
- Whenever the user says *"handoff"* or wants to switch to a fresh chat.

## Template for `docs/HANDOFF.md`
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
