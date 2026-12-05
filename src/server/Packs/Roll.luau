--!strict
-- The pack roll: which item one pack gives. It only reads Config.Packs and Config.Items and never
-- changes player data, so the future odds disclosure can be generated from the same rules.
--
-- Normal pull: pick a rarity by its Weight, then one item of that rarity, each equally likely.
-- Mercy rule: once data.PityCounter reaches Config.PityThreshold, the pull is a random item the
-- player doesn't own yet. Updating PityCounter after the pull is the caller's job.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)

local Roll = {}

local itemsByRarity: { [string]: { Types.Item } } = {}
for _, item in Config.Items do
	local list = itemsByRarity[item.Rarity]
	if list == nil then
		list = {}
		itemsByRarity[item.Rarity] = list
	end
	table.insert(list, item)
end

-- Check at startup that every rarity that can be rolled has something to give.
local totalWeight = 0
local lastRollable: Types.RarityId? = nil
for _, rarity in Config.Packs.Rarities do
	assert(rarity.Weight >= 0, `Packs: rarity "{rarity.Id}" has a negative Weight`)
	if rarity.Weight > 0 then
		assert(itemsByRarity[rarity.Id] ~= nil, `Packs: rarity "{rarity.Id}" has a Weight but no items in Config.Items`)
		lastRollable = rarity.Id
	end
	totalWeight += rarity.Weight
end
assert(lastRollable ~= nil, "Packs: every rarity has Weight 0, so nothing can be rolled")

local function pickRarity(rng: Random): Types.RarityId
	local roll = rng:NextNumber() * totalWeight
	for _, rarity in Config.Packs.Rarities do
		if roll < rarity.Weight then
			return rarity.Id
		end
		roll -= rarity.Weight
	end
	-- Only reached through floating-point rounding at the very top of the range.
	return lastRollable :: Types.RarityId
end

local function unownedItems(data: Types.PlayerData): { Types.Item }
	local missing = {}
	for _, item in Config.Items do
		if not data.Collection[item.Id] then
			table.insert(missing, item)
		end
	end
	return missing
end

-- Returns the item one pack gives this player. Does not change their data.
function Roll.pick(data: Types.PlayerData, rng: Random): Types.Item
	if data.PityCounter >= Config.PityThreshold then
		local missing = unownedItems(data)
		if #missing > 0 then
			return missing[rng:NextInteger(1, #missing)]
		end
		-- Collection complete: there is nothing left to guarantee, so roll normally.
	end

	local pool = itemsByRarity[pickRarity(rng)]
	return pool[rng:NextInteger(1, #pool)]
end

return Roll
