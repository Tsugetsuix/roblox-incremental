--!strict
-- Owner: packs (step 3). Every collectable entry. Config.CollectionSize is derived from this list.
-- PLACEHOLDER content: one entry per category so the pack flow can be tested.

local Types = require(script.Parent.Parent.Types)

local Items: { Types.Item } = {
	{
		Id = "Frog",
		Category = "Creature",
		Rarity = "Common",
		CreatureIncomePerSecond = 0.5,
	},
	{
		Id = "MillBlueprint",
		Category = "Building",
		Rarity = "Rare",
		BuildingId = "Mill",
	},
	{
		Id = "GoldenRake",
		Category = "Upgrade",
		Rarity = "Epic",
		UpgradeId = "GoldenRake",
	},
}

return Items
