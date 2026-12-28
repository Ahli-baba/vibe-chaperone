# Testing, Security Review & Integration

Verify automated guardrails, review the branch diff for exploits, playtest in Studio, and ship via PR + CI.

## Metadata
- **Phase:** 5 — Testing & Integration
- **Triggers:** "test this feature", "review before PR", "playtest in Studio", "ship PR"
- **Exit Gate:** `lune run check` passes 7/7, diff security review is clean, Studio playtest done, and Ubuntu + Windows CI pass on the PR.

## Steps
1. **Tier 1 — Automated Guardrails (`lune run check`)**
   - Run `lune run check` and confirm all 7 gates pass (`stylua`, `selene`, `luau-lsp`, architectural guardrails, `sync-ai --check`, `lune run test`, and `rojo build`).
   - Never merge or skip failing gates.

2. **Tier 2 — Diff Security & Code Review**
   - Inspect only the branch diff (`git diff main...HEAD`).
   - Check for client-trust bugs, missing validation (`NaN`, `math.huge`, negatives, wrong types, ownership, cooldowns, distance), memory leaks (missing `PlayerRemoving` cleanup), duplicated logic, leftover debug prints, and bypassed guardrails.
   - Mark findings as **important** (bug, cheat, crash, broken saving, broken rule) or **small** (naming, polish). Fix every important issue before shipping.

3. **Tier 3 — Live Studio Playtest (Optional Level 2 MCP + Manual)**
   - **If Studio MCP is connected (optional):** start a playtest, inspect server and client Output logs for errors, test happy paths and spam/invalid actions, then stop the playtest.
   - **Ask the user to test manually with exact steps:**
     - Two or more players interacting at once (`Test > Clients and Servers`).
     - Leaving and rejoining persistence (once DataStores are added).
     - Mobile/touch screen button sizes and layout.
     - Any Game Settings toggles (for example Studio API access).
   - **Workspace safety:** Maps, terrain, and models in Studio Workspace are **not** in Git. Always ask before changing or deleting anything in Workspace, and remind the user to save first.

4. **Integration & Pull Request**
   - Always ask before pushing, opening a PR, or merging.
   - Verify both `ubuntu-latest` and `windows-latest` GitHub Actions CI checks pass before merging.
