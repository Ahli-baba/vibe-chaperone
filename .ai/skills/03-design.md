# System & Module Design

Define strict module boundaries, config tuning, pure-logic APIs, remote contracts, and DataStore schemas before coding.

## Metadata
- **Phase:** 3 — Design
- **Triggers:** "design the modules", "plan data structures", "add remotes or DataStores"
- **Exit Gate:** Clear module map with pure `src/shared/logic/` signatures, shared config values, and remote/DataStore contracts.

## Steps
1. **Keep tuning values in shared config modules**
   - Put prices, cooldowns, reward rates, limits, and durations in `src/shared/*Config.luau` or `src/shared/*Catalog.luau` (see `src/shared/ShopCatalog.luau`).
   - Never scatter magic numbers across server or logic scripts.

2. **Design pure logic APIs (`src/shared/logic/`)**
   - Write down the exact function inputs and return types before coding (see `src/shared/logic/PurchaseLogic.luau`).
   - Pure logic modules must have **zero** `game:GetService`, `workspace`, or `Instance.new` dependencies so Lune can test them directly.
   - Avoid circular `require` chains between modules.

3. **Declare remote contracts centrally (`src/shared/Remotes.luau`)**
   - List every `RemoteEvent` and `RemoteFunction` name in `src/shared/Remotes.luau`.
   - Document the exact untrusted client inputs and the server's validated reply payload.

4. **Plan safe persistence (only if saving progress)**
   - Use a separate Studio DataStore key so playtests never touch real player data.
   - Include a schema version field, wrap calls in `pcall`, prefer `UpdateAsync` over blind `SetAsync`, and plan saves on both `PlayerRemoving` and `game:BindToClose`.

5. **Keep client UI thin and mobile-first**
   - The client only sends intent and renders server state.
   - Size interactive buttons for touch screens and avoid keyboard-only inputs.
