--!strict

-- Central list of RemoteEvent and RemoteFunction names for the starter shop.
-- Declaring all remotes in one place prevents typos between server and client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type ShopRemotes = {
	RequestPurchase: RemoteEvent,
	WalletUpdated: RemoteEvent,
	GetShopState: RemoteFunction,
}

local FOLDER_NAME = "Remotes"
local REQUEST_PURCHASE_NAME = "RequestPurchase"
local WALLET_UPDATED_NAME = "WalletUpdated"
local GET_SHOP_STATE_NAME = "GetShopState"

local Remotes = {}

Remotes.FOLDER_NAME = FOLDER_NAME
Remotes.REQUEST_PURCHASE = REQUEST_PURCHASE_NAME
Remotes.WALLET_UPDATED = WALLET_UPDATED_NAME
Remotes.GET_SHOP_STATE = GET_SHOP_STATE_NAME

local function getOrCreateFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = ReplicatedStorage
	return folder
end

local function getOrCreateRemoteEvent(folder: Folder, name: string): RemoteEvent
	local existing = folder:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	return remote
end

local function getOrCreateRemoteFunction(folder: Folder, name: string): RemoteFunction
	local existing = folder:FindFirstChild(name)
	if existing and existing:IsA("RemoteFunction") then
		return existing
	end
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.Parent = folder
	return remote
end

function Remotes.ensureServerRemotes(): ShopRemotes
	local folder = getOrCreateFolder()
	return {
		RequestPurchase = getOrCreateRemoteEvent(folder, REQUEST_PURCHASE_NAME),
		WalletUpdated = getOrCreateRemoteEvent(folder, WALLET_UPDATED_NAME),
		GetShopState = getOrCreateRemoteFunction(folder, GET_SHOP_STATE_NAME),
	}
end

function Remotes.waitForClientRemotes(): ShopRemotes
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	return {
		RequestPurchase = folder:WaitForChild(REQUEST_PURCHASE_NAME) :: RemoteEvent,
		WalletUpdated = folder:WaitForChild(WALLET_UPDATED_NAME) :: RemoteEvent,
		GetShopState = folder:WaitForChild(GET_SHOP_STATE_NAME) :: RemoteFunction,
	}
end

return Remotes
