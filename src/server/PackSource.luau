--!strict
-- PackSource: where a pack comes from. The pack roll and the reveal UI never care which source it was.
--
-- v1 has exactly one source: an "earned" pack bought with soft currency (built in step 3).
-- A paid source can be registered later next to it without touching the roll or the UI flow.
--
-- ===== Paid random item compliance: attach here when monetization is added =====
-- Paid packs are Paid Random Items under Roblox policy. Before any paid source is registered:
--   * Check PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted.
--     If restricted, HIDE the paid purchase surface for that player (don't show it and then refuse).
--   * Show odds before purchase, generated from Config.Packs (the same table the server rolls from).
--   * Add a test path using the Studio Player Emulator for restricted regions.
-- v1 does none of this on purpose: no paid source exists, no PolicyService read, no odds panel.
-- =================================================================================

local PackSource = {}

export type Source = {
	Id: string,
	-- Can this player get a pack from this source right now? Returns a reason string if not.
	canAcquire: (player: Player) -> (boolean, string?),
	-- Pay for one pack (e.g. Grant.spend for the earned source). Returns true if paid.
	acquire: (player: Player) -> boolean,
}

local sources: { [string]: Source } = {}

function PackSource.register(source: Source)
	assert(sources[source.Id] == nil, `PackSource: "{source.Id}" registered twice`)
	sources[source.Id] = source
end

function PackSource.get(id: string): Source?
	return sources[id]
end

return PackSource
