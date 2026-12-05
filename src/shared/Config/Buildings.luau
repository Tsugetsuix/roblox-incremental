--!strict
-- Owner: lane A (buildings & upgrades). All building definitions.
-- PLACEHOLDER numbers: tuned in the step 6 balance pass.
-- Shop buildings get roughly 10x dearer each tier and earn roughly 6-8x more.
-- Blueprint buildings sit in the price gaps between shop tiers and earn about 1.5x what a shop
-- building of the same price would, so finding one in a pack is worth it.
-- Cost of the next copy = BaseCost * CostGrowth ^ owned (see shared/Costs.luau).

local Types = require(script.Parent.Parent.Types)

local Buildings: { Types.Building } = {
	{ Id = "Hut", Source = "Shop", BaseCost = 10, CostGrowth = 1.15, IncomePerSecond = 1 },
	{ Id = "Farm", Source = "Shop", BaseCost = 100, CostGrowth = 1.15, IncomePerSecond = 8 },
	{ Id = "Workshop", Source = "Shop", BaseCost = 1100, CostGrowth = 1.15, IncomePerSecond = 50 },
	{ Id = "Tavern", Source = "Shop", BaseCost = 12000, CostGrowth = 1.15, IncomePerSecond = 300 },
	{ Id = "Market", Source = "Shop", BaseCost = 130000, CostGrowth = 1.15, IncomePerSecond = 2000 },
	{ Id = "Guard", Source = "Shop", BaseCost = 150, CostGrowth = 1.22, IncomePerSecond = 2 },

	-- Blueprint: can only be built after its blueprint item (Config.Items, e.g. "MillBlueprint")
	-- is in the collection.
	{ Id = "Mill", Source = "Blueprint", BaseCost = 400, CostGrowth = 1.15, IncomePerSecond = 36 },
	{ Id = "Smithy", Source = "Blueprint", BaseCost = 4000, CostGrowth = 1.15, IncomePerSecond = 210 },
	{ Id = "Granary", Source = "Blueprint", BaseCost = 40000, CostGrowth = 1.15, IncomePerSecond = 1200 },
	{ Id = "Lighthouse", Source = "Blueprint", BaseCost = 1000000, CostGrowth = 1.15, IncomePerSecond = 16000 },
}

return Buildings
