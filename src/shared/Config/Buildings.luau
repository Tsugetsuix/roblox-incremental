--!strict
-- Owner: lane A (buildings & upgrades). All building definitions.
-- PLACEHOLDER numbers: tuned in the step 6 balance pass.
-- Shop buildings get roughly 10x dearer each tier and earn roughly 6-8x more.
-- Cost of the next copy = BaseCost * CostGrowth ^ owned (see shared/Costs.luau).

local Types = require(script.Parent.Parent.Types)

local Buildings: { Types.Building } = {
	{ Id = "Hut", Source = "Shop", BaseCost = 10, CostGrowth = 1.15, IncomePerSecond = 1 },
	{ Id = "Farm", Source = "Shop", BaseCost = 100, CostGrowth = 1.15, IncomePerSecond = 8 },
	{ Id = "Workshop", Source = "Shop", BaseCost = 1100, CostGrowth = 1.15, IncomePerSecond = 50 },
	{ Id = "Tavern", Source = "Shop", BaseCost = 12000, CostGrowth = 1.15, IncomePerSecond = 300 },
	{ Id = "Market", Source = "Shop", BaseCost = 130000, CostGrowth = 1.15, IncomePerSecond = 2000 },

	-- Blueprint: can only be built after its blueprint item ("MillBlueprint") is in the collection.
	{ Id = "Mill", Source = "Blueprint", BaseCost = 200, CostGrowth = 1.15, IncomePerSecond = 12 },
}

return Buildings
