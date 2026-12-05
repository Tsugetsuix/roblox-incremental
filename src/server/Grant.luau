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

-- Result of a grant. Item grants always fill in Duplicate and CurrencyAwarded.
export type GrantResult = {
	Ok: boolean,
	Duplicate: boolean?,
	CurrencyAwarded: number?,
}

local itemsById: { [string]: Types.Item } = {}
for _, item in Config.Items do
	itemsById[item.Id] = item
end

local duplicateValueByRarity: { [string]: number } = {}
for _, rarity in Config.Packs.Rarities do
	duplicateValueByRarity[rarity.Id] = rarity.DuplicateValue
end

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
		local item = itemsById[spec.ItemId]
		if item == nil then
			warn(`Grant: unknown item "{spec.ItemId}" ({reason})`)
			return { Ok = false }
		end
		if not data.Collection[item.Id] then
			data.Collection[item.Id] = true
			-- A pack-exclusive upgrade item also gives its upgrade (lane A applies the effect).
			if item.Category == "Upgrade" and item.UpgradeId ~= nil then
				data.Upgrades[item.UpgradeId] = true
			end
			return { Ok = true, Duplicate = false, CurrencyAwarded = 0 }
		end
		-- A duplicate is never worth nothing: it converts to currency by rarity.
		local added = addCurrency(data, duplicateValueByRarity[item.Rarity])
		return { Ok = true, Duplicate = true, CurrencyAwarded = added }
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
