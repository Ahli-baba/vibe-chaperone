# Start Here (Beginner Walkthrough)

Welcome to **vibe-chaperone**! This guide takes you from zero to a working, guardrail-protected Roblox project in about 5 minutes.

No Node.js, no Python, and no complicated frameworks required.

> **Already have a Roblox Studio `.rbxl` game?** You do not have to start over. Paste *"Read `.ai/skills/00-adopt-existing-game.md` and help me bring my existing Studio game into Rojo safely"* into your AI assistant to migrate one system at a time without touching your Workspace maps.

## Prerequisites
Install these first:
1. **Git** — https://git-scm.com/downloads
2. **Rokit** (Roblox toolchain manager) — https://github.com/rojo-rbx/rokit#installation
3. **Roblox Studio** with the **Rojo** plugin installed (https://rojo.space/docs/v7/getting-started/installation/)
4. **An AI coding assistant** (optional, works with Claude Code, Cursor, Codex, Antigravity, or GitHub Copilot)

## Step 1: Get your copy and install the toolchain
Click **Use this template** on GitHub (or clone this repo), open a terminal inside the project folder, and run:

```sh
rokit install
```

This downloads the exact pinned versions of `rojo`, `stylua`, `selene`, `lune`, and `luau-lsp` from `rokit.toml`.

> If Rokit asks whether to trust `JohnnyMorganz/luau-lsp` on your first install, run:
> ```sh
> rokit trust JohnnyMorganz/luau-lsp
> rokit install
> ```

Close and reopen your terminal if a command isn't found right away.

## Step 2: Check your setup
Run:

```sh
lune run doctor
```

Every required tool and config file should show `[PASS]`. If anything shows `[FAIL]`, follow the plain-English fix steps printed directly underneath it.

## Step 3: Name your game
Run `lune run init` to personalize the template:

```sh
# Keep the starter shop example as a reference
lune run init --name "My Awesome Obby"

# OR remove the starter shop and start from a clean blank slate
lune run init --name "My Awesome Obby" --clean
```

Want to preview changes before editing any files? Add `--dry-run`.

This updates `default.project.json`, `.ai/rules.md`, `README.md`, and automatically re-syncs all 4 AI instruction files (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/roblox-guardrails.mdc`, and `.github/copilot-instructions.md`).

## Step 4: Run all 7 guardrails
Run:

```sh
lune run check
```

Here is what each gate checks for you:
1. **Gate 1 (`stylua`)** — keeps code formatting tidy and consistent.
2. **Gate 2 (`selene`)** — catches common Roblox bugs and unused code in `src/` and `tests/`.
3. **Gate 3 (`luau-lsp`)** — verifies strict `--!strict` types using your Rojo sourcemap.
4. **Gate 4 (Architecture)** — ensures `src/shared/logic/` stays pure Luau (no `game:GetService`, `workspace`, `Instance.new`, or `script.Parent`), every `.luau` file starts with `--!strict`, `src/` avoids deprecated `wait`/`spawn`/`delay`, and no `.rbxl`/`.rbxlx`/`.env` files are left in the repo.
5. **Gate 5 (`sync-ai --check`)** — validates all 8 SDLC skill schemas and confirms your AI tool instruction files match `.ai/`.
6. **Gate 6 (`lune run test`)** — runs fast unit tests in `tests/` without opening Studio.
7. **Gate 7 (`rojo build`)** — confirms your project builds cleanly into a Roblox place file.

On the very first run, Gate 3 downloads Roblox's type definitions once and caches them inside `.luau-lsp/`.

## Step 5: Connect Roblox Studio
Start the Rojo sync server:

```sh
rojo serve
```

Then open your place in Roblox Studio, click the **Rojo** plugin button, and click **Connect**. Any file you edit in `src/` syncs live into Studio.

> **Important:** Git tracks your code inside `src/`, **not** maps, terrain, or 3D models inside Workspace. Save or publish your place file in Roblox Studio whenever you edit the 3D world.

## Step 6: The everyday AI loop
1. Ask your AI assistant for a small plan first (it will wait for `"go"` because of the rules in `.ai/rules.md`).
2. Review the plan and reply **`go`**.
3. Run `lune run check` before committing (or let the AI run it for you).
4. Commit your working change on a short-lived branch (`feature/...` or `fix/...`).
5. Playtest live in Roblox Studio when you're ready.

Ready to add a new feature? Scaffold its config, pure logic, and unit tests in one command:

```sh
lune run new-mechanic DailyReward
```

To see the full 6-phase lifecycle (`Planning` → `Analysis` → `Design` → `Implementation` → `Testing & Integration` → `Maintenance`), read [docs/SDLC_WORKFLOW.md](SDLC_WORKFLOW.md).

Want live AI-assisted playtesting inside Studio? Check out the optional [Studio MCP guide](STUDIO_MCP.md).
