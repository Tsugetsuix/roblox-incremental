--!strict
-- Price formulas that both sides need: the server charges these, the client shows them.
-- The numbers themselves live in Config; this module only does the maths.

local Types = require(script.Parent.Types)

local Costs = {}

-- Price of the next copy of a building when the player already owns `owned`.
-- Rounded up to whole coins, so what the HUD shows is what the server charges.
function Costs.building(building: Types.Building, owned: number): number
	return math.ceil(building.BaseCost * building.CostGrowth ^ owned)
end

return Costs
