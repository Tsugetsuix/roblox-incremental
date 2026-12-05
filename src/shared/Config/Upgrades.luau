--!strict
-- Owner: buildings (step 2). All upgrade definitions.
-- PLACEHOLDER content: one pack-exclusive upgrade that the placeholder pack item "GoldenRake" points at.

local Types = require(script.Parent.Parent.Types)

local Upgrades: { Types.Upgrade } = {
	{
		Id = "GoldenRake",
		Source = "PackExclusive",
		Cost = 0,
		Effect = { Kind = "ClickMultiplier", Value = 2 },
	},
}

return Upgrades
