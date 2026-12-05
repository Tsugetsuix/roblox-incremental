--!strict
-- Owner: whoever builds the remote handlers. Click and pack remotes are limited separately.

return {
	-- Max accepted click intents per player per second.
	ClicksPerSecond = 15,
	-- Max accepted pack-open intents per player per second.
	PacksPerSecond = 2,
	-- Max accepted world-event defense/claim intents per player per second.
	WorldEventsPerSecond = 8,
	-- Max accepted garden and trade intents per player per second.
	GardenActionsPerSecond = 6,
	TradeActionsPerSecond = 6,
}
