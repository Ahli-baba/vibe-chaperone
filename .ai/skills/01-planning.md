# Planning & MVP Scoping

Turn a game idea or feature request into a small, buildable vertical slice and wait for approval.

## Metadata
- **Phase:** 1 — Planning
- **Triggers:** "new feature", "plan this game", "build an obby/shop/system", "start a milestone"
- **Exit Gate:** User approves a short vertical-slice plan ("go") and a feature/fix branch is created from `main`.

## Steps
1. **State the core player loop**
   - Describe the 30-second player loop in 1–2 plain sentences (`Action -> Reward -> Upgrade`).
   - If the request is too broad (for example "build a whole simulator"), propose the smallest playable MVP loop first.

2. **Cut scope to one vertical slice**
   - Keep each task to **1 branch = 1 pull request**.
   - List clearly what is **in scope** right now and what is **out of scope** (saved for later).

3. **Write a short, concrete plan**
   - List the exact files you will create, edit, or delete.
   - State how you will verify the change (`lune run test`, `lune run check`, and Studio playtest steps if applicable).

4. **Confirm Git branch hygiene**
   - Check `git status` and `git branch` — never plan edits directly on `main`.
   - Propose a clear branch name (`feature/<short-name>`, `fix/<short-name>`, `docs/<short-name>`, or `chore/<short-name>`).

5. **Stop and wait for "go"**
   - Do not create, edit, or delete any file until the user approves the plan with **"go"**.
