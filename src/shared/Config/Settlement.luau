--!strict
-- Balanced configuration for Frenzies, Building Synergies, Milestones, Garden, and Trade Board.

export type SynergyDef = {
	Source: string,
	Target: string,
	BonusPerSource: number,
	MaxBonus: number,
}

export type CropDef = {
	Id: string,
	Cost: number,
	GrowSeconds: number,
	RewardCoins: number,
	IncomeBonus: number,
}

export type GoodDef = {
	Id: string,
	BasePrice: number,
	MinMult: number,
	MaxMult: number,
}

export type MilestoneDef = {
	Id: string,
	Kind: "Building" | "Collection" | "Tornado" | "Raid",
	TargetId: string?,
	TargetCount: number,
}

local Settlement = {
	Synergies = {
		{ Source = "Farm", Target = "Hut", BonusPerSource = 0.05, MaxBonus = 1.0 },
		{ Source = "Mill", Target = "Farm", BonusPerSource = 0.08, MaxBonus = 1.0 },
		{ Source = "Market", Target = "Tavern", BonusPerSource = 0.08, MaxBonus = 1.0 },
		{ Source = "Smithy", Target = "Guard", BonusPerSource = 0.10, MaxBonus = 1.0 },
	} :: { SynergyDef },

	Frenzy = {
		TriggerChance = 0.35,
		HarvestMultiplier = 2.5,
		HarvestDurationSeconds = 12,
		ClickMultiplier = 4,
		ClickDurationSeconds = 10,
	},

	Milestones = {
		BonusPerMilestone = 0.02,
		List = {
			{ Id = "Huts10", Kind = "Building", TargetId = "Hut", TargetCount = 10 },
			{ Id = "Farms5", Kind = "Building", TargetId = "Farm", TargetCount = 5 },
			{ Id = "Guards3", Kind = "Building", TargetId = "Guard", TargetCount = 3 },
			{ Id = "Tornadoes2", Kind = "Tornado", TargetId = nil, TargetCount = 2 },
			{ Id = "Raids2", Kind = "Raid", TargetId = nil, TargetCount = 2 },
			{ Id = "Collection3", Kind = "Collection", TargetId = nil, TargetCount = 3 },
		} :: { MilestoneDef },
	},

	Garden = {
		GridSize = 9,
		UnlockBuildingId = "Farm",
		Crops = {
			{ Id = "Wheat", Cost = 30, GrowSeconds = 20, RewardCoins = 55, IncomeBonus = 0.03 },
			{ Id = "Clover", Cost = 90, GrowSeconds = 30, RewardCoins = 165, IncomeBonus = 0.06 },
			{ Id = "GoldenBerry", Cost = 250, GrowSeconds = 45, RewardCoins = 450, IncomeBonus = 0.10 },
		} :: { CropDef },
	},

	Trade = {
		UnlockBuildingId = "Market",
		TickSeconds = 30,
		MaxStockPerGood = 10,
		Goods = {
			{ Id = "Grain", BasePrice = 40, MinMult = 0.75, MaxMult = 1.35 },
			{ Id = "Timber", BasePrice = 120, MinMult = 0.75, MaxMult = 1.35 },
			{ Id = "Iron", BasePrice = 320, MinMult = 0.75, MaxMult = 1.35 },
		} :: { GoodDef },
	},
}

return Settlement
