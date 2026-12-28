# Vertical-Slice Implementation

Build a planned mechanic in strict server-authoritative order with unit tests and small commits.

## Metadata
- **Phase:** 4 — Implementation
- **Triggers:** "implement the plan", "write the code", "add a new mechanic"
- **Exit Gate:** Code built in small commits, formatted with `stylua`, and `lune run check` passes all 7 gates.

## Steps
1. **Build in strict dependency order**
   1. **Shared config / catalog (`src/shared/`):** single `--!strict` source of truth for prices, limits, and cooldowns.
   2. **Pure logic (`src/shared/logic/`):** deterministic rules and validation (zero `game:GetService`, `workspace`, or `Instance.new` calls).
   3. **Unit tests (`tests/*.spec.luau`):** cover both happy paths and exploit/edge cases (`NaN`, `math.huge`, `-math.huge`, negatives, wrong types, duplicates).
   4. **Remotes (`src/shared/Remotes.luau`):** add remote names and typed helpers in one place.
   5. **Server service (`src/server/`):** initialize state on `PlayerAdded` (plus already-connected players), clean up on `PlayerRemoving`, enforce cooldowns, validate via pure logic, and mutate state only when approved.
   6. **Thin client controller (`src/client/`):** call `ReplicatedStorage:WaitForChild("Shared")` first, then require via static `ReplicatedStorage.Shared.*` paths so strict `luau-lsp` type checking stays working.

2. **Follow Luau quality standards**
   - Put `--!strict` on line 1 of every `.luau` file.
   - Use `task.wait`, `task.spawn`, and `task.delay` instead of deprecated globals (`wait`, `spawn`, `delay`).
   - Keep controls and UI usable on phone/touch screens (no keyboard-only mechanics).

3. **Verify and commit in small working chunks**
   - Format with `stylua src tests .lune`.
   - Run `lune run check` and confirm all 7 gates pass before every commit.
   - Commit with clear prefixes (`feat:`, `fix:`, `test:`, `refactor:`, `chore:`, `docs:`) and never add `Co-Authored-By` trailers.
