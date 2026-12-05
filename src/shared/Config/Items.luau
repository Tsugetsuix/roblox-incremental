--!strict
-- Owner: lane B (packs & collection). Every collectable entry. Config.CollectionSize is derived from this list.
-- The order here is the order of the collection screen.
--
-- Packs roll a rarity by Config.Packs weight, then one item of that rarity, each equally likely,
-- so every item of a rarity shares that rarity's weight: more items in a rarity = each one rarer.
-- Common is all creatures (the spec's main drop); Rare and Epic mix creatures, blueprints and upgrades.
-- PLACEHOLDER numbers (creature income): tuned in the step 6 balance pass.

local Types = require(script.Parent.Parent.Types)

local Items: { Types.Item } = {
	-- Creatures: each owned creature adds passive income (CreatureIncomePerSecond).
	{ Id = "Frog", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "FieldMouse", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "Sparrow", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "GardenSnail", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "Hedgehog", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "BarnCat", Category = "Creature", Rarity = "Common", CreatureIncomePerSecond = 0.5 },
	{ Id = "RedFox", Category = "Creature", Rarity = "Rare", CreatureIncomePerSecond = 5 },
	{ Id = "BarnOwl", Category = "Creature", Rarity = "Rare", CreatureIncomePerSecond = 5 },
	{ Id = "GoldenStag", Category = "Creature", Rarity = "Epic", CreatureIncomePerSecond = 40 },

	-- Blueprints for lane A's blueprint buildings (Config/Buildings).
	{ Id = "MillBlueprint", Category = "Building", Rarity = "Rare", BuildingId = "Mill" },
	{ Id = "SmithyBlueprint", Category = "Building", Rarity = "Rare", BuildingId = "Smithy" },
	{ Id = "GranaryBlueprint", Category = "Building", Rarity = "Epic", BuildingId = "Granary" },
	{ Id = "LighthouseBlueprint", Category = "Building", Rarity = "Epic", BuildingId = "Lighthouse" },

	-- Lane A's pack-exclusive upgrades (Config/Upgrades).
	{ Id = "GoldenRake", Category = "Upgrade", Rarity = "Epic", UpgradeId = "GoldenRake" },
	{ Id = "EnchantedGloves", Category = "Upgrade", Rarity = "Rare", UpgradeId = "EnchantedGloves" },
	{ Id = "GoldenPlough", Category = "Upgrade", Rarity = "Rare", UpgradeId = "GoldenPlough" },
	{ Id = "HarvestMoon", Category = "Upgrade", Rarity = "Epic", UpgradeId = "HarvestMoon" },
}

return Items
