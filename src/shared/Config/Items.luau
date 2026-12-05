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

	-- Blueprints for lane A's blueprint buildings (Config/Buildings).
	{ Id = "SmithyBlueprint", Category = "Building", Rarity = "Rare", BuildingId = "Smithy" },
	{ Id = "GranaryBlueprint", Category = "Building", Rarity = "Epic", BuildingId = "Granary" },
	{ Id = "LighthouseBlueprint", Category = "Building", Rarity = "Epic", BuildingId = "Lighthouse" },

	-- Lane A's pack-exclusive upgrades (Config/Upgrades).
	{ Id = "EnchantedGloves", Category = "Upgrade", Rarity = "Rare", UpgradeId = "EnchantedGloves" },
	{ Id = "GoldenPlough", Category = "Upgrade", Rarity = "Rare", UpgradeId = "GoldenPlough" },
	{ Id = "HarvestMoon", Category = "Upgrade", Rarity = "Epic", UpgradeId = "HarvestMoon" },
}

return Items
