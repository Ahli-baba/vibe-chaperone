# Adopt Existing Studio Game

Safely bring an existing Roblox Studio .rbxl place into Rojo and vibe-chaperone without losing Workspace maps.

## Metadata
- **Phase:** Entry B — Onboarding (Existing Game)
- **Triggers:** "existing game", "migrate .rbxl", "already have a Studio place"
- **Exit Gate:** Backup saved, scripts mapped cleanly via `default.project.json` without touching Workspace, and `lune run check` passes.

## Steps
1. **Back up the place file first**
   - Ask the user to save a backup copy of their `.rbxl` / `.rbxlx` file **outside** the Git repository.
   - Remind them never to commit `.rbxl` or `.rbxlx` files into Git.

2. **Install and check the toolchain**
   - Run `rokit install` (or `rokit trust JohnnyMorganz/luau-lsp` first if prompted).
   - Run `lune run doctor` and fix any `[FAIL]` items before moving any scripts.

3. **Map code folders only (protect Workspace)**
   - Keep maps, terrain, lighting, and 3D models inside Roblox Studio's `Workspace`.
   - Only sync script folders through `default.project.json` (`ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayerScripts.Client`).
   - Warn the user clearly before changing any Rojo mapping that could overwrite existing Studio scripts.

4. **Migrate one system at a time**
   - Do **not** rewrite the whole game at once.
   - Move one small system into `src/`, add `--!strict` on line 1, extract its pure math/rules into `src/shared/logic/`, and write a matching unit test in `tests/*.spec.luau`.

5. **Verify and reconnect Studio**
   - Run `lune run check` and confirm all 7 gates pass.
   - Run `rojo serve`, connect from Roblox Studio's Rojo plugin, and playtest the migrated system before moving on to the next one.
