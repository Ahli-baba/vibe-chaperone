# Studio MCP Playtesting (Optional Level 2)

**You do not need Roblox Studio MCP to use `vibe-chaperone`.**

`vibe-chaperone` supports two levels of verification:
- **Level 1 (default, no MCP required):** `lune run check` validates formatting, linting, strict types, architecture rules, AI rule sync, pure-Luau unit tests, and Rojo builds in seconds.
- **Level 2 (optional):** Connect Roblox Studio MCP so your AI assistant can run live playtests inside Roblox Studio *after* Level 1 passes.

## Recommended Playtest Workflow
1. Confirm `lune run check` passes all 7 gates first.
2. Start a playtest in Studio (or ask the user to start it if MCP cannot trigger it).
3. Read **server** and **client** Output logs for errors or unexpected warnings.
4. Exercise both normal gameplay and abuse cases:
   - Valid purchase updates coins and inventory.
   - Rapid button spam hits the server cooldown instead of double-buying.
   - Buying without enough coins or buying an already-owned unique item is rejected cleanly.
5. Stop the playtest and report exactly what was tested.

## What Still Needs a Human
Even with Studio MCP enabled, always double-check these manually:
- **Multi-player sessions:** `Test > Clients and Servers` (two or more players buying or interacting at once).
- **Leaving and rejoining persistence:** Once you add DataStores, test in a separate Studio DataStore so live player data is never touched.
- **Mobile & touch layout:** Check button sizes and spacing on phone-sized viewports.
- **Game Settings toggles:** For example, enabling Studio API access.

## Workspace Safety Rule
Maps, terrain, lighting, and 3D models inside Roblox Studio's `Workspace` are **not** tracked by Git. Before asking an AI to modify or delete anything in `Workspace`, save or publish your place file first so you can undo any mistake.

> For the AI-facing checklist used by agents, see `.ai/skills/05-testing-and-integration.md`.
