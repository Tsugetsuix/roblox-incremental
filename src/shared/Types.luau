--!strict
-- Shared type definitions. These are the contracts every system builds on.
-- Changing a type here affects everyone: do it in its own small pull request.

local Types = {}

export type Category = "Building" | "Creature" | "Upgrade"

export type RarityId = "Common" | "Rare" | "Epic"

export type Rarity = {
	Id: RarityId,
	-- Relative roll weight inside the single pack pool.
	Weight: number,
	-- Soft currency paid out when a duplicate of this rarity is pulled.
	DuplicateValue: number,
}

-- One collectable entry. Config.Items is the full collection.
export type Item = {
	Id: string,
	Category: Category,
	Rarity: RarityId,
	-- Creatures only: passive currency/sec bonus while owned.
	CreatureIncomePerSecond: number?,
	-- Buildings only: which Config.Buildings entry this blueprint unlocks.
	BuildingId: string?,
	-- Upgrades only: which Config.Upgrades entry this unlocks.
	UpgradeId: string?,
}

export type Building = {
	Id: string,
	-- "Shop": bought directly with soft currency. "Blueprint": unlocked by a pack item first.
	Source: "Shop" | "Blueprint",
	BaseCost: number,
	-- Cost of the next copy = BaseCost * CostGrowth ^ owned.
	CostGrowth: number,
	IncomePerSecond: number,
}

-- What an upgrade boosts. Every Value is a multiplier (2 = double); effects of the same kind multiply together.
export type UpgradeEffect =
	-- Coins per manual click.
	{ Kind: "ClickMultiplier", Value: number }
	-- Income of one building type (BuildingId is a Config.Buildings Id).
	| { Kind: "BuildingMultiplier", BuildingId: string, Value: number }
	-- All building income.
	| { Kind: "IncomeMultiplier", Value: number }

export type Upgrade = {
	Id: string,
	-- "Shop": bought directly. "PackExclusive": only obtainable from packs.
	Source: "Shop" | "PackExclusive",
	-- One-time price in soft currency (unused for PackExclusive).
	Cost: number,
	Effect: UpgradeEffect,
}

-- A future Robux product. Config.Products stays empty in v1.
export type Product = {
	Id: string,
	Kind: "DeveloperProduct" | "GamePass",
	RobloxId: number,
	-- What Grant receives when this product is purchased.
	Grant: GrantSpec,
}

-- The single input shape for the server-side Grant function.
export type GrantSpec = { Kind: "Currency", Amount: number } | { Kind: "Item", ItemId: string }

-- The result of opening one pack, sent to that player over PackOpened for the reveal sequence.
-- One pack gives one item; its category and rarity are in Config.Items (look it up by ItemId).
export type PackResult = {
	ItemId: string,
	-- True if the player already owned the item, so it was converted to currency instead.
	Duplicate: boolean,
	-- Currency paid out for a duplicate (by rarity). 0 for a new item.
	CurrencyAwarded: number,
}

export type GardenPlot = {
	CropId: string,
	-- os.time() when the crop finishes growing.
	ReadyAt: number,
}

-- Everything saved per player. Bump Schema.Version and add a migration when this changes.
export type PlayerData = {
	SchemaVersion: number,
	Currency: number,
	-- BuildingId -> owned count
	Buildings: { [string]: number },
	-- UpgradeId -> owned
	Upgrades: { [string]: boolean },
	-- ItemId -> owned in the current run
	Collection: { [string]: boolean },
	PityCounter: number,
	PrestigeCount: number,
	PrestigeMultiplier: number,
	-- Persistent settlement minigame & milestone progress
	Garden: { [string]: GardenPlot },
	TradeStock: { [string]: number },
	Milestones: { [string]: boolean },
	TornadoesBlocked: number,
	RaidsRepelled: number,
	-- os.time() when the player was last online, for offline earnings.
	LastSeen: number,
}

return Types
