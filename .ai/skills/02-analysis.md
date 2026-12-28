# Requirements & Threat Analysis

Inspect existing code and separate server authority, client intent, exploit risks, and platform constraints before designing.

## Metadata
- **Phase:** 2 — Analysis
- **Triggers:** "before designing a mechanic", "check exploit risks", "analyze requirements"
- **Exit Gate:** Written server-vs-client authority split, exploit edge-case list, and persistence/mobile constraints.

## Steps
1. **Read existing code first**
   - Check `src/shared/`, `src/shared/Remotes.luau`, and related server/client files before inventing new helpers or folders.
   - Reuse existing modules instead of copying logic.

2. **Split Server Authority vs. Client Intent**
   - **Server Authority (truth):** coins, prices, purchases, inventory, rewards, damage, cooldowns, ownership, and save data.
   - **Client Intent (untrusted input):** button clicks, target requests, animations, UI display, and local sounds.

3. **List exploit and edge cases to block**
   - Invalid numbers: `NaN`, `math.huge`, `-math.huge`, negative numbers, zero, or decimals where whole numbers are required.
   - Bad types: strings, tables, booleans, or `nil` sent over a `RemoteEvent`/`RemoteFunction`.
   - Gameplay abuse: spam/rapid clicks (cooldowns), duplicate unique ownership, `maxStack` overflow, unknown item IDs, out-of-range distance checks.
   - Lifecycle edge cases: player dying mid-action or leaving mid-request (`PlayerRemoving` cleanup).

4. **Check persistence and mobile constraints**
   - Decide whether this feature needs saved progress (`DataStoreService`) or session-only state.
   - Confirm controls work on phones and tablets (touch buttons / prompts, never keyboard-only actions).
