--!strict

-- Minimal client controller for the starter demo shop.
-- The client only asks the server to buy an item and displays the server's reply.
-- Connect your own UI buttons to remotes.RequestPurchase:FireServer(itemId, quantity).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

ReplicatedStorage:WaitForChild("Shared")
local Shared = ReplicatedStorage.Shared
local Remotes = require(Shared.Remotes)
local ShopCatalog = require(Shared.ShopCatalog)

type WalletUpdatePayload = {
	ok: boolean,
	message: string,
	coins: number,
	inventory: { [string]: number },
}

local remotes = Remotes.waitForClientRemotes()

remotes.WalletUpdated.OnClientEvent:Connect(function(payload: WalletUpdatePayload)
	if payload.ok then
		print(string.format("[Shop] %s (Coins: %d)", payload.message, payload.coins))
	else
		warn(
			string.format(
				"[Shop] Purchase rejected: %s (Coins: %d)",
				payload.message,
				payload.coins
			)
		)
	end
end)

local ok, initialState = pcall(function()
	return remotes.GetShopState:InvokeServer()
end)

local items = ShopCatalog.getAll()
if ok and type(initialState) == "table" then
	local state = initialState :: { coins: number? }
	print(
		string.format("[Shop] Ready with %d items. Starting coins: %d.", #items, state.coins or 0)
	)
else
	warn("[Shop] Could not load initial shop state from the server.")
end

-- Example for wiring a UI button later:
-- buyButton.Activated:Connect(function()
-- 	remotes.RequestPurchase:FireServer("health_potion", 1)
-- end)
