--!strict

-- Shared catalog of items available in the starter demo shop.
-- Keep all prices and limits here so the server always has one source of truth.

export type ShopItem = {
	id: string,
	name: string,
	price: number,
	unique: boolean,
	maxStack: number,
}

local ITEMS: { ShopItem } = {
	{
		id = "starter_sword",
		name = "Starter Sword",
		price = 50,
		unique = true,
		maxStack = 1,
	},
	{
		id = "iron_shield",
		name = "Iron Shield",
		price = 120,
		unique = true,
		maxStack = 1,
	},
	{
		id = "health_potion",
		name = "Health Potion",
		price = 25,
		unique = false,
		maxStack = 10,
	},
	{
		id = "speed_boost",
		name = "Speed Boost",
		price = 40,
		unique = false,
		maxStack = 5,
	},
}

local ITEMS_BY_ID: { [string]: ShopItem } = {}
for _, item in ITEMS do
	ITEMS_BY_ID[item.id] = item
end

local ShopCatalog = {}

function ShopCatalog.getById(itemId: unknown): ShopItem?
	if type(itemId) ~= "string" then
		return nil
	end
	return ITEMS_BY_ID[itemId]
end

function ShopCatalog.getAll(): { ShopItem }
	return table.clone(ITEMS)
end

return ShopCatalog
