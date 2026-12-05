--!strict
-- Owner: packs (step 3-4). The single pack pool, rarities and the mercy rule.
-- The future odds disclosure must be generated from THIS table, the same one the server rolls from.

local Types = require(script.Parent.Parent.Types)

local Rarities: { Types.Rarity } = {
	{ Id = "Common", Weight = 70, DuplicateValue = 5 },
	{ Id = "Rare", Weight = 25, DuplicateValue = 25 },
	{ Id = "Epic", Weight = 5, DuplicateValue = 125 },
}

return {
	-- Id of the earned pack source (bought with soft currency). The client sends it with OpenPack.
	EarnedSourceId = "Earned",

	-- Soft currency cost of one earned pack. PLACEHOLDER.
	PackCost = 50,

	Rarities = Rarities,

	-- Duplicate pulls in a row before the next pull is forced to an unowned item.
	PityThreshold = 10,
}
