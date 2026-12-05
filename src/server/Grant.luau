--!strict
-- Grant: the ONE server-side function that gives a player currency or an item.
--
-- Everything that rewards a player goes through here: clicks, building income,
-- offline earnings, pack results, duplicate conversion, and (later) Robux purchases
-- via Config.Products. That keeps one code path to check and the currency cap in one place.
--
-- Spending currency is not a grant: use Grant.spend.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)
local PlayerState = require(script.Parent.PlayerState)

local Grant = {}

-- Result of a grant. For items, step 3 fills in Duplicate and CurrencyAwarded.
export type GrantResult = {
	Ok: boolean,
	Duplicate: boolean?,
	CurrencyAwarded: number?,
}

local function addCurrency(data: Types.PlayerData, amount: number): number
	local before = data.Currency
	data.Currency = math.clamp(before + amount, 0, Config.MaxCurrency)
	return data.Currency - before
end

-- `reason` is a short label for logging/debugging, e.g. "Click", "Income", "Duplicate", "Product".
function Grant.apply(player: Player, spec: Types.GrantSpec, reason: string): GrantResult
	local data = PlayerState.get(player)
	if data == nil then
		return { Ok = false }
	end

	if spec.Kind == "Currency" then
		assert(spec.Amount >= 0, `Grant: negative currency grant ({reason}); use Grant.spend`)
		local added = addCurrency(data, spec.Amount)
		return { Ok = true, CurrencyAwarded = added }
	elseif spec.Kind == "Item" then
		-- Step 3: add the item to data.Collection, or convert a duplicate to currency
		-- (Config.Packs.Rarities[...].DuplicateValue) by calling addCurrency.
		error(`Grant: item grants are not built yet (step 3). Item "{spec.ItemId}", reason {reason}`)
	end

	return { Ok = false }
end

-- Takes currency if the player can afford it. Returns true if it was taken.
function Grant.spend(player: Player, amount: number): boolean
	local data = PlayerState.get(player)
	if data == nil or amount < 0 or data.Currency < amount then
		return false
	end
	data.Currency -= amount
	return true
end

return Grant
