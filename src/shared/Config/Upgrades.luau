--!strict
-- Owner: lane A (buildings & upgrades). All upgrade definitions. Each upgrade is bought once.
-- PLACEHOLDER numbers: tuned in the step 6 balance pass.
-- Effect kinds (Types.UpgradeEffect): ClickMultiplier, BuildingMultiplier (one building), IncomeMultiplier (all).

local Types = require(script.Parent.Parent.Types)
local Buildings = require(script.Parent.Buildings)

local Upgrades: { Types.Upgrade } = {
	-- Click
	{ Id = "SharperTools", Source = "Shop", Cost = 100, Effect = { Kind = "ClickMultiplier", Value = 2 } },

	-- One building type each
	{
		Id = "SturdyHuts",
		Source = "Shop",
		Cost = 250,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Hut", Value = 2 },
	},
	{
		Id = "RichSoil",
		Source = "Shop",
		Cost = 2500,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Farm", Value = 2 },
	},
	{
		Id = "BetterBenches",
		Source = "Shop",
		Cost = 25000,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Workshop", Value = 2 },
	},
	{
		Id = "FinerAle",
		Source = "Shop",
		Cost = 250000,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Tavern", Value = 2 },
	},
	{
		Id = "BusierStalls",
		Source = "Shop",
		Cost = 2500000,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Market", Value = 2 },
	},

	-- All building income
	{ Id = "TownCharter", Source = "Shop", Cost = 50000, Effect = { Kind = "IncomeMultiplier", Value = 1.5 } },

	-- Pack-exclusive: only from the pack item with the same Id (Config.Items), never sold in the shop.
	-- A bit stronger than the shop upgrades of the same kind, so finding one in a pack is worth it.
	{ Id = "GoldenRake", Source = "PackExclusive", Cost = 0, Effect = { Kind = "ClickMultiplier", Value = 3 } },
	{ Id = "EnchantedGloves", Source = "PackExclusive", Cost = 0, Effect = { Kind = "ClickMultiplier", Value = 3 } },
	{
		Id = "GoldenPlough",
		Source = "PackExclusive",
		Cost = 0,
		Effect = { Kind = "BuildingMultiplier", BuildingId = "Farm", Value = 3 },
	},
	{ Id = "HarvestMoon", Source = "PackExclusive", Cost = 0, Effect = { Kind = "IncomeMultiplier", Value = 2 } },
}

-- Every BuildingMultiplier must point at a real building. (Config/init.luau checks the other cross-links.)
local buildingIds: { [string]: boolean } = {}
for _, building in Buildings do
	buildingIds[building.Id] = true
end
for _, upgrade in Upgrades do
	local effect = upgrade.Effect
	if effect.Kind == "BuildingMultiplier" then
		assert(
			buildingIds[effect.BuildingId],
			`Config: upgrade "{upgrade.Id}" boosts unknown building "{effect.BuildingId}"`
		)
	end
end

return Upgrades
