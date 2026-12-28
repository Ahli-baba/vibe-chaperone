<p align="center">
  <img src="docs/assets/where-do-i-start.png" alt="Where do I start?" width="640" />
</p>

<h3 align="center">Keep AI-built Roblox code clean and safe.</h3>

<p align="center">
  <a href="https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml"><img src="https://github.com/Ahli-baba/vibe-chaperone/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT" /></a>
  <a href=".luaurc"><img src="https://img.shields.io/badge/Luau-strict-00A2FF.svg" alt="Luau: Strict" /></a>
  <a href="rokit.toml"><img src="https://img.shields.io/badge/runtime-pure%20Lune%20%2B%20Rokit-brightgreen.svg" alt="Runtime: Pure Lune + Rokit" /></a>
</p>

---

## Why This Exists

AI coding tools write Roblox scripts fast, but without a clear process they skip planning, trust the player's computer (making games easy to cheat), mix game math with Roblox objects so nothing can be tested automatically, and leave you wondering where to start.

**vibe-chaperone** gives both you and your AI a simple step-by-step routine plus automatic safety checks — with zero Node.js or Python needed.

## How It Works

- **Guides your AI step by step:** Covers both starting a brand-new game and bringing an existing Roblox Studio game, from planning to bug fixes.
- **Checks your code automatically:** One command (`lune run check`) runs 7 safety checks before you save changes — formatting, bugs, strict types, anti-cheat boundaries, rule sync, unit tests, and build verification.
- **Tests game math in seconds:** Keeps core rules pure Luau so tests run outside Roblox Studio (includes a starter item shop with 18 exploit-blocking tests).
- **Works in any AI editor:** One source of rules in `.ai/` automatically stays synced across Claude Code, Cursor, Codex, Antigravity, and GitHub Copilot.

## Start in 30 Seconds

**Starting a brand-new game?** Click **Use this template**, open the folder in your AI editor, and paste:

```text
Read .ai/skills/00-setup-new-game.md and help me set up this Roblox project step by step in plain English.
```

**Bringing an existing Roblox Studio game (`.rbxl`)?** Paste:

```text
Read .ai/skills/00-adopt-existing-game.md and help me bring my existing Studio game into Rojo safely without losing Workspace.
```

Or run directly in your terminal:

```sh
rokit install
lune run doctor
lune run init --name "My Game"
lune run check
```

## See It Catch a Mistake

Instead of only giving advice in a doc, `lune run check` catches unsafe Roblox code and prints plain-English fixes:

```text
[FAIL] Gate 4: Architectural guardrails (4 violation(s))
       -> src/shared/logic/_temp_gate4_test.luau calls Instance.new — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau references script.Parent — keep src/shared/logic/ free of Roblox hierarchy references.
       -> src/shared/logic/_temp_gate4_test.luau references workspace/Workspace — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune.
       -> src/shared/logic/_temp_gate4_test.luau calls deprecated wait() — use task.wait() instead.
```

## Where You Actually Work

You only ever edit **`src/`** (your game code), **`tests/`** (fast unit tests), and optionally **`.ai/`** (custom AI rules). Everything else in the root folder is automatic plumbing for Git, Rojo, and your AI editor.

## What It Covers (and Doesn't)

- **Covers:** Roblox scripts, game systems, anti-cheat server rules, fast unit testing, and AI workflow.
- **Does not cover:** 3D modeling, maps, animations, or sound (keep maps and 3D models saved directly in Roblox Studio).

## Learn More

- [Start Here Guide](docs/START_HERE.md) — plain-English beginner walkthrough
- [SDLC Workflow & Design Rationale](docs/SDLC_WORKFLOW.md) — full 6-phase workflow, 8 skills, and engineering write-up
- [Architecture & Commands](docs/ARCHITECTURE.md) — how all 7 checks, `sync-ai`, and `new-mechanic` work under the hood
- [Studio MCP Playtesting (Optional)](docs/STUDIO_MCP.md) — live playtesting inside Roblox Studio
- [Contributing](.github/CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)
