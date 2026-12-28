# Roblox Architecture Recipe

Step-by-step pattern for adding new game mechanics with server authority, pure logic, and Lune unit tests.

## The 7-step flow
Build every new mechanic in this order so logic stays clean, safe, and testable:

1. **Shared catalog / config (`src/shared/`)**
   - Put item definitions, prices, cooldowns, and limits in one `--!strict` module (see `src/shared/ShopCatalog.luau`).
2. **Pure logic module (`src/shared/logic/`)**
   - Put all validation, math, and state-transition rules here (see `src/shared/logic/PurchaseLogic.luau`).
   - Do **not** call `game:GetService` or reference Roblox instances.
   - Always validate unknown inputs (`NaN`, `math.huge`, negative values, wrong types, duplicates).
3. **Unit tests (`tests/*.spec.luau`)**
   - Test both normal behavior and exploit/edge cases with `lune run test` (see `tests/PurchaseLogic.spec.luau`).
4. **Remotes (`src/shared/Remotes.luau`)**
   - Declare every `RemoteEvent` and `RemoteFunction` name in one shared place instead of hardcoding strings.
5. **Server service (`src/server/`)**
   - Maintain player state on the server, initialize on `PlayerAdded` (plus already-connected players), and clean up on `PlayerRemoving`.
   - Enforce cooldowns, look up trusted data from the shared catalog, run your pure logic module, and mutate state only when approved.
6. **Thin client controller (`src/client/`)**
   - Wait for `ReplicatedStorage:WaitForChild("Shared")`, then require modules via the static `ReplicatedStorage.Shared.*` path so strict `luau-lsp` type checking works.
   - Only send player intent to the server and render the server's response — never compute authoritative prices or balances on the client.
7. **Verify everything**
   - Run `lune run check` and confirm all 7 guardrail gates pass before committing.
