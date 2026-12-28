# First-Time Setup

Guide a beginner through installing tools, naming their project, and running their first guardrail check.

## When to use this skill
Use this when a user pastes something like *"Read `.ai/skills/first-time-setup.md` and help me set up this project"*.

## Steps
1. **Check the environment**
   - Run `lune run doctor`.
   - If `lune` or `rokit` is not found yet, walk the user through installing Git (https://git-scm.com/downloads) and Rokit (https://github.com/rojo-rbx/rokit#installation), restarting their terminal, and running `rokit install`.
   - If Rokit asks to trust a tool, explain what the tool is in one sentence and show the exact `rokit trust <owner/repo>` command.

2. **Ask for their game details**
   - Ask two short questions:
     1. What would you like to name your Roblox game?
     2. Do you want to **keep** the starter shop example as a reference, or **remove** it for a blank slate?

3. **Initialize the project**
   - Run `lune run init --name "<GameName>"` (or add `--clean` if they chose a blank slate).
   - Explain in plain English what files were updated.

4. **Verify all 7 guardrails**
   - Run `lune run check`.
   - Summarize in one short sentence what passed: formatting, Roblox linting, strict type checking, architecture guardrails, AI rules sync, unit tests, and Rojo build.

5. **Connect Roblox Studio**
   - Explain how to run `rojo serve`, open Roblox Studio, click the **Rojo** plugin button, and press **Connect**.
   - Remind the user: Git tracks `src/` scripts, **not** Studio Workspace maps or 3D models — save/publish the Roblox place file manually when editing the 3D world.
