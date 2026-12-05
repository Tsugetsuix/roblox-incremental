--!strict
-- Config: every balance number in the game. No magic numbers anywhere else.
--
-- Each system has its own file in this folder so people (and agents) working on
-- different systems never edit the same file. This module only combines them,
-- derives values, and checks that the pieces fit together.
--
-- Use the names below (Config.Items, Config.MaxCurrency, ...), not the sub-files directly.

local Economy = require(script.Economy)
local Buildings = require(script.Buildings)
local Upgrades = require(script.Upgrades)
local Items = require(script.Items)
local Packs = require(script.Packs)
local Prestige = require(script.Prestige)
local RateLimits = require(script.RateLimits)
local Plots = require(script.Plots)
local Products = require(script.Products)
local Settlement = require(script.Settlement)

local Config = {
	Economy = Economy,
	Buildings = Buildings,
	Upgrades = Upgrades,
	Items = Items,
	Packs = Packs,
	Prestige = Prestige,
	RateLimits = RateLimits,
	Plots = Plots,
	Products = Products,
	Settlement = Settlement,

	-- Short names used throughout the spec.
	MaxCurrency = Economy.MaxCurrency,
	PityThreshold = Packs.PityThreshold,
	-- Derived: the collection is exactly Config.Items.
	CollectionSize = #Items,
}

-- Fail loudly at startup if the config files disagree with each other.
local function validate()
	local function uniqueIds(list: { { Id: string } }, label: string): { [string]: boolean }
		local seen: { [string]: boolean } = {}
		for _, entry in list do
			assert(not seen[entry.Id], `Config: duplicate {label} Id "{entry.Id}"`)
			seen[entry.Id] = true
		end
		return seen
	end

	local buildingIds = uniqueIds(Buildings, "building")
	local upgradeIds = uniqueIds(Upgrades, "upgrade")
	uniqueIds(Items, "item")
	uniqueIds(Products, "product")

	local rarityIds: { [string]: boolean } = {}
	for _, rarity in Packs.Rarities do
		rarityIds[rarity.Id] = true
	end

	for _, item in Items do
		assert(rarityIds[item.Rarity], `Config: item "{item.Id}" has unknown rarity "{item.Rarity}"`)
		if item.Category == "Building" then
			assert(
				item.BuildingId ~= nil and buildingIds[item.BuildingId],
				`Config: building item "{item.Id}" must point at a Config.Buildings Id`
			)
		elseif item.Category == "Upgrade" then
			assert(
				item.UpgradeId ~= nil and upgradeIds[item.UpgradeId],
				`Config: upgrade item "{item.Id}" must point at a Config.Upgrades Id`
			)
		elseif item.Category == "Creature" then
			assert(item.CreatureIncomePerSecond ~= nil, `Config: creature "{item.Id}" needs CreatureIncomePerSecond`)
		end
	end
end

validate()

return table.freeze(Config)
