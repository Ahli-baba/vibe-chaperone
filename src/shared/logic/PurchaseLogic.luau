--!strict

-- Pure Luau purchase validation rules for the starter demo shop.
-- This module must NEVER call game:GetService or touch Roblox instances,
-- so it can be unit-tested quickly in Lune outside Roblox Studio.

export type ShopItem = {
	id: string,
	name: string,
	price: number,
	unique: boolean,
	maxStack: number,
}

export type PurchaseResult = {
	ok: boolean,
	reason: string,
	totalCost: number,
	newBalance: number,
	newQuantity: number,
}

local PurchaseLogic = {}

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	local num = value :: number
	-- NaN is the only value not equal to itself; huge/-huge are not finite.
	return num == num and num > -math.huge and num < math.huge
end

local function isWholeNonNegative(value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	return num >= 0 and math.floor(num) == num
end

local function isPositiveInteger(value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	return num >= 1 and math.floor(num) == num
end

local function reject(reason: string, safeCoins: number, safeOwned: number): PurchaseResult
	return {
		ok = false,
		reason = reason,
		totalCost = 0,
		newBalance = safeCoins,
		newQuantity = safeOwned,
	}
end

function PurchaseLogic.evaluate(
	item: ShopItem?,
	quantity: unknown,
	currentCoins: unknown,
	currentOwned: unknown
): PurchaseResult
	local safeCoins = if isFiniteNumber(currentCoins) and (currentCoins :: number) >= 0
		then currentCoins :: number
		else 0
	local safeOwned = if isWholeNonNegative(currentOwned) then currentOwned :: number else 0

	if item == nil then
		return reject("Item does not exist.", safeCoins, safeOwned)
	end

	if not isFiniteNumber(item.price) or item.price < 0 then
		return reject("Item price is invalid.", safeCoins, safeOwned)
	end

	if not isFiniteNumber(currentCoins) or (currentCoins :: number) < 0 then
		return reject("Player coin balance is invalid.", safeCoins, safeOwned)
	end

	if not isWholeNonNegative(currentOwned) then
		return reject("Player inventory count is invalid.", safeCoins, safeOwned)
	end

	if not isPositiveInteger(quantity) then
		return reject("Quantity must be a whole number of at least 1.", safeCoins, safeOwned)
	end

	local coins = currentCoins :: number
	local owned = currentOwned :: number
	local qty = quantity :: number

	if item.unique and owned >= 1 then
		return reject("You already own this unique item.", coins, owned)
	end

	if item.unique and qty > 1 then
		return reject("Unique items can only be bought one at a time.", coins, owned)
	end

	if owned + qty > item.maxStack then
		return reject("Purchase exceeds the maximum stack limit for this item.", coins, owned)
	end

	local totalCost = item.price * qty
	if not isFiniteNumber(totalCost) or totalCost > coins then
		return reject("Not enough coins.", coins, owned)
	end

	return {
		ok = true,
		reason = "Purchase approved.",
		totalCost = totalCost,
		newBalance = coins - totalCost,
		newQuantity = owned + qty,
	}
end

return PurchaseLogic
