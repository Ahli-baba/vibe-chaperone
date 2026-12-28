--!strict

-- Unit tests for PurchaseLogic and ShopCatalog.
-- Pure Luau only — runs in Lune without Roblox Studio.

local PurchaseLogic = require("../src/shared/logic/PurchaseLogic")
local ShopCatalog = require("../src/shared/ShopCatalog")

type TestCase = {
	name: string,
	fn: () -> (),
}

local function expectEqual<T>(actual: T, expected: T, message: string)
	if actual ~= expected then
		error(
			string.format("%s (expected %s, got %s)", message, tostring(expected), tostring(actual)),
			2
		)
	end
end

local function expectTrue(value: boolean, message: string)
	if value ~= true then
		error(string.format("%s (expected true, got %s)", message, tostring(value)), 2)
	end
end

local function expectFalse(value: boolean, message: string)
	if value ~= false then
		error(string.format("%s (expected false, got %s)", message, tostring(value)), 2)
	end
end

local function getRequiredItem(itemId: string): ShopCatalog.ShopItem
	local item = ShopCatalog.getById(itemId)
	if item == nil then
		error("Test setup failed: missing catalog item " .. itemId)
	end
	return item
end

local tests: { TestCase } = {
	{
		name = "buys 1 stackable item and updates coins and inventory",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, 1, 100, 0)
			expectTrue(result.ok, "purchase should succeed")
			expectEqual(result.totalCost, 25, "totalCost")
			expectEqual(result.newBalance, 75, "newBalance")
			expectEqual(result.newQuantity, 1, "newQuantity")
		end,
	},
	{
		name = "buys multiple stackable items and calculates total cost",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, 3, 100, 2)
			expectTrue(result.ok, "purchase should succeed")
			expectEqual(result.totalCost, 75, "totalCost")
			expectEqual(result.newBalance, 25, "newBalance")
			expectEqual(result.newQuantity, 5, "newQuantity")
		end,
	},
	{
		name = "allows buying with exact coin balance",
		fn = function()
			local boost = getRequiredItem("speed_boost")
			local result = PurchaseLogic.evaluate(boost, 2, 80, 0)
			expectTrue(result.ok, "exact-balance purchase should succeed")
			expectEqual(result.totalCost, 80, "totalCost")
			expectEqual(result.newBalance, 0, "newBalance")
			expectEqual(result.newQuantity, 2, "newQuantity")
		end,
	},
	{
		name = "allows buying a unique item when not yet owned",
		fn = function()
			local sword = getRequiredItem("starter_sword")
			local result = PurchaseLogic.evaluate(sword, 1, 100, 0)
			expectTrue(result.ok, "first unique purchase should succeed")
			expectEqual(result.totalCost, 50, "totalCost")
			expectEqual(result.newBalance, 50, "newBalance")
			expectEqual(result.newQuantity, 1, "newQuantity")
		end,
	},
	{
		name = "rejects NaN quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local nan = 0 / 0
			local result = PurchaseLogic.evaluate(potion, nan, 100, 0)
			expectFalse(result.ok, "NaN quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
			expectEqual(result.newQuantity, 0, "owned must stay unchanged")
		end,
	},
	{
		name = "rejects math.huge quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, math.huge, 100, 0)
			expectFalse(result.ok, "math.huge quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
		end,
	},
	{
		name = "rejects negative math.huge quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, -math.huge, 100, 0)
			expectFalse(result.ok, "-math.huge quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
		end,
	},
	{
		name = "rejects negative quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, -1, 100, 2)
			expectFalse(result.ok, "negative quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
			expectEqual(result.newQuantity, 2, "owned must stay unchanged")
		end,
	},
	{
		name = "rejects zero quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, 0, 100, 0)
			expectFalse(result.ok, "zero quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
		end,
	},
	{
		name = "rejects decimal quantity",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local result = PurchaseLogic.evaluate(potion, 1.5, 100, 0)
			expectFalse(result.ok, "fractional quantity must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
		end,
	},
	{
		name = "rejects non-number quantities",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local strResult = PurchaseLogic.evaluate(potion, "2", 100, 0)
			local nilResult = PurchaseLogic.evaluate(potion, nil, 100, 0)
			local tblResult = PurchaseLogic.evaluate(potion, {}, 100, 0)
			expectFalse(strResult.ok, "string quantity must fail")
			expectFalse(nilResult.ok, "nil quantity must fail")
			expectFalse(tblResult.ok, "table quantity must fail")
		end,
	},
	{
		name = "rejects unknown item",
		fn = function()
			local result = PurchaseLogic.evaluate(nil, 1, 100, 0)
			expectFalse(result.ok, "nil item must fail")
			expectEqual(result.newBalance, 100, "coins must stay unchanged")
		end,
	},
	{
		name = "rejects buying an already-owned unique item",
		fn = function()
			local sword = getRequiredItem("starter_sword")
			local result = PurchaseLogic.evaluate(sword, 1, 200, 1)
			expectFalse(result.ok, "duplicate unique purchase must fail")
			expectEqual(result.newBalance, 200, "coins must stay unchanged")
			expectEqual(result.newQuantity, 1, "owned must stay 1")
		end,
	},
	{
		name = "rejects buying quantity greater than 1 for a unique item",
		fn = function()
			local shield = getRequiredItem("iron_shield")
			local result = PurchaseLogic.evaluate(shield, 2, 500, 0)
			expectFalse(result.ok, "multi-quantity unique purchase must fail")
			expectEqual(result.newBalance, 500, "coins must stay unchanged")
			expectEqual(result.newQuantity, 0, "owned must stay 0")
		end,
	},
	{
		name = "rejects purchase exceeding maxStack",
		fn = function()
			local boost = getRequiredItem("speed_boost") -- maxStack = 5
			local result = PurchaseLogic.evaluate(boost, 2, 500, 4)
			expectFalse(result.ok, "exceeding maxStack must fail")
			expectEqual(result.newBalance, 500, "coins must stay unchanged")
			expectEqual(result.newQuantity, 4, "owned must stay unchanged")
		end,
	},
	{
		name = "rejects purchase when player does not have enough coins",
		fn = function()
			local shield = getRequiredItem("iron_shield") -- price = 120
			local result = PurchaseLogic.evaluate(shield, 1, 119, 0)
			expectFalse(result.ok, "insufficient coins must fail")
			expectEqual(result.newBalance, 119, "coins must stay unchanged")
			expectEqual(result.newQuantity, 0, "owned must stay unchanged")
		end,
	},
	{
		name = "rejects NaN or negative coin balance",
		fn = function()
			local potion = getRequiredItem("health_potion")
			local nanResult = PurchaseLogic.evaluate(potion, 1, 0 / 0, 0)
			local negResult = PurchaseLogic.evaluate(potion, 1, -10, 0)
			expectFalse(nanResult.ok, "NaN balance must fail")
			expectEqual(nanResult.newBalance, 0, "NaN must not leak into newBalance")
			expectFalse(negResult.ok, "negative balance must fail")
			expectEqual(negResult.newBalance, 0, "negative balance must fall back safely")
		end,
	},
	{
		name = "ShopCatalog.getById handles valid, unknown, and non-string IDs",
		fn = function()
			local sword = ShopCatalog.getById("starter_sword")
			expectTrue(sword ~= nil, "starter_sword should exist")
			expectEqual(ShopCatalog.getById("does_not_exist"), nil, "unknown id")
			expectEqual(ShopCatalog.getById(123), nil, "number id")
			expectEqual(ShopCatalog.getById(nil), nil, "nil id")
			expectEqual(#ShopCatalog.getAll(), 4, "catalog should contain 4 starter items")
		end,
	},
}

return tests
