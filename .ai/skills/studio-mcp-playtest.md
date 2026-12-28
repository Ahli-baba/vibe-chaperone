# Studio MCP Playtest (Optional Level 2)

Optional workflow for running live Roblox Studio playtests through Studio MCP after Lune unit tests pass.

## Level 1 vs. Level 2
- **Level 1 (default, no Studio MCP required):** Build and verify pure logic, types, linting, formatting, and Rojo builds using `lune run check`.
- **Level 2 (optional):** Use Roblox Studio MCP to playtest live gameplay behavior inside Studio after Level 1 passes.

## Playtest checklist
1. Confirm `lune run check` passes first.
2. Start a playtest in Studio (or ask the user to start it if MCP cannot).
3. Inspect both **server** and **client** Output logs for errors or unexpected warnings.
4. Test both happy-path actions and abuse cases (button spam / cooldowns, buying without enough coins, buying unique items twice).
5. Stop the playtest when finished.

## Things to ask the user to test manually
Studio MCP cannot fully cover every real-world check. Ask the user with short, exact steps for:
- Two or more players interacting at once (`Test > Clients and Servers`).
- Leaving and rejoining persistence (once DataStores are added).
- Mobile/touch screen button sizes and layout.
- Any Game Settings toggles (for example API access).

## Safety rule for Workspace
Maps, terrain, and models in Studio Workspace are **not** stored in Git. Always ask before changing or deleting anything in Workspace, and remind the user to save the place first.
