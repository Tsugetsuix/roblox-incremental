--!strict
-- Owner: buildings (step 1-2). All building definitions.
-- PLACEHOLDER content: one shop building for step 1, and one blueprint building that the
-- placeholder pack item "MillBlueprint" points at.

local Types = require(script.Parent.Parent.Types)

local Buildings: { Types.Building } = {
	{
		Id = "Hut",
		Source = "Shop",
		BaseCost = 10,
		CostGrowth = 1.15,
		IncomePerSecond = 1,
	},
	{
		Id = "Mill",
		Source = "Blueprint",
		BaseCost = 200,
		CostGrowth = 1.15,
		IncomePerSecond = 12,
	},
}

return Buildings
