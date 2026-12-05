--!strict
-- Owner: balance (step 6). Currency, caps and timing.

return {
	-- Luau numbers are doubles; staying at or below 1e12 keeps every value exact.
	MaxCurrency = 1e12,
	StartingCurrency = 0,

	-- Soft currency per manual click, before upgrades and prestige. PLACEHOLDER.
	ClickValue = 1,
	ClickComboWindowSeconds = 0.85,
	ClickComboStep = 0.1,
	ClickComboMaxMultiplier = 2.0,
	ClickCritChance = 0.08,
	ClickCritMultiplier = 3,

	-- Random world events (clickable birds, wandering merchant, tornado, raid).
	WorldEventIntervalMin = 12,
	WorldEventIntervalMax = 24,
	BirdDurationSeconds = 9,
	BirdRewardIncomeSeconds = 12,
	BirdMinReward = 15,
	MerchantDurationSeconds = 14,
	MerchantRewardIncomeSeconds = 25,
	MerchantMinReward = 35,
	TornadoChance = 0.2,
	TornadoMinBuildings = 2,
	TornadoDurationSeconds = 9,
	TornadoClicksToDisperse = 5,
	TornadoRewardIncomeSeconds = 20,
	TornadoMinReward = 40,
	RaidChance = 0.22,
	RaidMinBuildings = 2,
	RaidDurationSeconds = 10,
	RaidBaseClicks = 6,
	RaidRewardIncomeSeconds = 22,
	RaidMinReward = 45,

	-- How often the server pays out passive building income and sends the HUD a fresh state.
	IncomeTickSeconds = 1,

	-- Offline earnings: share of passive building income, and the time cap.
	OfflineIncomeShare = 1,
	OfflineCapSeconds = 8 * 60 * 60,

	-- Saving
	AutosaveSeconds = 60,
}
