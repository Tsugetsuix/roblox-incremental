--!strict
-- Owner: lane D (prestige, step 4).
-- PrestigeMultiplier boosts clicks and passive income. It starts at StartingMultiplier and
-- grows by MultiplierPerPrestige each prestige (1 -> 1.5 -> 2 -> ...).

return {
	StartingMultiplier = 1,
	-- Added to PrestigeMultiplier each time the player prestiges. PLACEHOLDER.
	MultiplierPerPrestige = 0.5,
	-- Rate limit on the Prestige remote (a prestige is rare; this only stops spam).
	RequestsPerSecond = 1,
}
