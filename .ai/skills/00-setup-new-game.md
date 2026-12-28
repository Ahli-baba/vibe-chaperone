# Setup New Game

Guide a beginner through installing tools, naming a new project, and running their first guardrail check.

## Metadata
- **Phase:** Entry A — Onboarding (New Game)
- **Triggers:** "set up this project", "first-time setup", "new game from template"
- **Exit Gate:** `lune run doctor` and `lune run check` both pass (7/7 gates), and Rojo is ready to connect.

## Steps
1. **Check the environment**
   - Run `lune run doctor`.
   - If `lune` or `rokit` is not found yet, walk the user through installing Git (https://git-scm.com/downloads) and Rokit (https://github.com/rojo-rbx/rokit#installation), closing and reopening their terminal, and running `rokit install`.
   - If Rokit asks to trust a tool (for example `JohnnyMorganz/luau-lsp`), explain what the tool does in one sentence and give the exact `rokit trust <owner/repo>` command.

2. **Ask for their game details**
   - Ask two short questions:
     1. What would you like to name your Roblox game?
     2. Do you want to **keep** the starter shop example as a reference, or **remove** it for a blank slate?

3. **Initialize the project**
   - Run `lune run init --name "<GameName>"` (or add `--clean` for a blank slate; use `--dry-run` first if the user wants a preview).
   - Explain in plain English which files were updated.

4. **Verify all 7 guardrails**
   - Run `lune run check`.
   - Summarize in one short sentence what passed: formatting, Roblox linting, strict type checking, architecture guardrails, AI rules sync, unit tests, and Rojo build.

5. **Connect Roblox Studio**
   - Show how to run `rojo serve`, open Roblox Studio, click the **Rojo** plugin button, and press **Connect**.
   - Remind the user: Git tracks `src/` scripts, **not** Studio Workspace maps or 3D models — save or publish the Roblox place file manually when editing the 3D world.
