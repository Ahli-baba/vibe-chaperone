<p align="center">
  <img src="docs/assets/where-do-i-start.png" alt="Where do I start?" width="640" />
</p>

---

## Why This Exists

<div align="justify">

AI coding tools write Roblox scripts fast, but without a clear process they skip planning, trust the player's computer (making games easy to cheat), mix game math with Roblox objects so nothing can be tested automatically, and leave you wondering where to start.

**vibe-chaperone** gives both you and your AI a simple step-by-step routine plus automatic safety checks, with zero Node.js or Python needed.

</div>

## How It Works

<div align="justify">

- **Guides your AI step by step:** Covers both starting a brand-new game and bringing an existing Roblox Studio game, from planning to bug fixes.
- **Checks your code automatically:** One command (`lune run check`) runs 7 safety checks before you save changes: formatting, bugs, strict types, anti-cheat boundaries, rule sync, unit tests, and build verification.
- **Tests game math in seconds:** Keeps core rules pure Luau so tests run outside Roblox Studio (includes a starter item shop with 18 exploit-blocking tests).
- **Works in any AI editor:** One source of rules in `.ai/` automatically stays synced across Claude Code, Cursor, Codex, Antigravity, and GitHub Copilot.

</div>

## Start in 30 Seconds

<div align="justify">

**Starting a brand-new game?** Click **Use this template**, open the folder in your AI editor, and paste:

</div>

```text
Read .ai/skills/00-setup-new-game.md and help me set up this Roblox project step by step in plain English.
```

<div align="justify">

**Bringing an existing Roblox Studio game (`.rbxl`)?** Paste:

</div>

```text
Read .ai/skills/00-adopt-existing-game.md and help me bring my existing Studio game into Rojo safely without losing Workspace.
```

<div align="justify">

Or run directly in your terminal:

</div>

```sh
rokit install
lune run doctor
lune run init --name "My Game"
lune run check
```

## See It Catch a Mistake

<div align="justify">

Instead of only giving advice in a doc, `lune run check` catches unsafe Roblox code and prints plain-English fixes:

</div>

```text
[FAIL] Gate 4: Architectural guardrails (4 violation(s))
       -> src/shared/logic/_temp_gate4_test.luau calls Instance.new - keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau references script.Parent - keep src/shared/logic/ free of Roblox hierarchy references.
       -> src/shared/logic/_temp_gate4_test.luau references workspace/Workspace - keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau calls deprecated wait() - use task.wait() instead.
```

## Where You Actually Work

<div align="justify">

You only ever edit **`src/`** (your game code), **`tests/`** (fast unit tests), and optionally **`.ai/`** (custom AI rules). Everything else in the root folder is automatic plumbing for Git, Rojo, and your AI editor.

</div>

## What It Covers (and Doesn't)

<div align="justify">

- **Covers:** Roblox scripts, game systems, anti-cheat server rules, fast unit testing, and AI workflow.
- **Does not cover:** 3D modeling, maps, animations, or sound (keep maps and 3D models saved directly in Roblox Studio).

</div>

## Learn More

<div align="justify">

- [Start Here Guide](docs/START_HERE.md): plain-English beginner walkthrough
- [SDLC Workflow & Design Rationale](docs/SDLC_WORKFLOW.md): full 6-phase workflow, 8 skills, and engineering write-up
- [Architecture & Commands](docs/ARCHITECTURE.md): how all 7 checks, `sync-ai`, and `new-mechanic` work under the hood
- [Studio MCP Playtesting (Optional)](docs/STUDIO_MCP.md): live playtesting inside Roblox Studio
- [Contributing](.github/CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)

</div>
