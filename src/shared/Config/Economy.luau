--!strict
-- Owner: balance (step 6). Currency, caps and timing.

return {
	-- Luau numbers are doubles; staying at or below 1e12 keeps every value exact.
	MaxCurrency = 1e12,
	StartingCurrency = 0,

	-- Soft currency per manual click, before upgrades and prestige. PLACEHOLDER.
	ClickValue = 1,
	-- How often passive building income is awarded, in seconds.
	IncomeTickSeconds = 1,

	-- Offline earnings: share of passive building income, and the time cap.
	OfflineIncomeShare = 1,
	OfflineCapSeconds = 8 * 60 * 60,

	-- Saving
	AutosaveSeconds = 60,
}
