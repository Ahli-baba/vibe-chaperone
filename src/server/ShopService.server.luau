--!strict

-- Server-authoritative shop service.
-- Never trust prices, coin balances, or quantities sent by the client.
-- Every purchase request is validated here using the pure PurchaseLogic module.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local PurchaseLogic = require(Shared.logic.PurchaseLogic)
local Remotes = require(Shared.Remotes)
local ShopCatalog = require(Shared.ShopCatalog)

type PlayerWallet = {
	coins: number,
	inventory: { [string]: number },
	lastPurchaseAt: number,
}

type WalletUpdatePayload = {
	ok: boolean,
	message: string,
	coins: number,
	inventory: { [string]: number },
}

local STARTING_COINS = 200
local PURCHASE_COOLDOWN_SECONDS = 0.5

local wallets: { [Player]: PlayerWallet } = {}
local remotes = Remotes.ensureServerRemotes()

local function cloneInventory(inventory: { [string]: number }): { [string]: number }
	return table.clone(inventory)
end

local function createWallet(player: Player)
	wallets[player] = {
		coins = STARTING_COINS,
		inventory = {},
		lastPurchaseAt = 0,
	}
end

local function removeWallet(player: Player)
	wallets[player] = nil
end

local function sendWalletUpdate(player: Player, wallet: PlayerWallet, ok: boolean, message: string)
	local payload: WalletUpdatePayload = {
		ok = ok,
		message = message,
		coins = wallet.coins,
		inventory = cloneInventory(wallet.inventory),
	}
	remotes.WalletUpdated:FireClient(player, payload)
end

remotes.RequestPurchase.OnServerEvent:Connect(
	function(player: Player, itemId: unknown, quantity: unknown)
		local wallet = wallets[player]
		if not wallet then
			return
		end

		local now = os.clock()
		if now - wallet.lastPurchaseAt < PURCHASE_COOLDOWN_SECONDS then
			sendWalletUpdate(player, wallet, false, "Please wait a moment before buying again.")
			return
		end
		wallet.lastPurchaseAt = now

		local item = ShopCatalog.getById(itemId)
		local owned = if item then (wallet.inventory[item.id] or 0) else 0
		local result = PurchaseLogic.evaluate(item, quantity, wallet.coins, owned)

		if result.ok and item then
			wallet.coins = result.newBalance
			wallet.inventory[item.id] = result.newQuantity
			sendWalletUpdate(
				player,
				wallet,
				true,
				string.format("Bought %s! Remaining coins: %d.", item.name, wallet.coins)
			)
		else
			sendWalletUpdate(player, wallet, false, result.reason)
		end
	end
)

remotes.GetShopState.OnServerInvoke = function(player: Player)
	local wallet = wallets[player]
	if not wallet then
		return {
			coins = 0,
			inventory = {},
		}
	end
	return {
		coins = wallet.coins,
		inventory = cloneInventory(wallet.inventory),
	}
end

Players.PlayerAdded:Connect(createWallet)
Players.PlayerRemoving:Connect(removeWallet)

for _, player in Players:GetPlayers() do
	createWallet(player)
end
