--!strict
-- Player save data: current schema version, the starting template, and migrations.
--
-- When you change Types.PlayerData:
--   1. Bump Schema.Version by 1.
--   2. Add migrations[oldVersion] that upgrades data from oldVersion to oldVersion + 1.
--   3. Update Schema.template().
-- Never edit or remove an existing migration: old saves still depend on it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)

local Schema = {}

Schema.Version = 1

function Schema.template(): Types.PlayerData
	return {
		SchemaVersion = Schema.Version,
		Currency = Config.Economy.StartingCurrency,
		Buildings = {},
		Upgrades = {},
		Collection = {},
		PityCounter = 0,
		PrestigeCount = 0,
		PrestigeMultiplier = Config.Prestige.StartingMultiplier,
		LastSeen = os.time(),
	}
end

-- migrations[n] turns version-n data into version-(n + 1) data, in place.
local migrations: { [number]: (data: { [string]: any }) -> () } = {
	-- Example for later:
	-- [1] = function(data)
	-- 	data.NewField = 0
	-- end,
}

-- Brings saved data of any older version up to Schema.Version. Returns the same table.
function Schema.migrate(data: { [string]: any }): Types.PlayerData
	local version = data.SchemaVersion or 1
	assert(version <= Schema.Version, `Schema: save is from a newer version ({version}) than this server`)
	while version < Schema.Version do
		local step = migrations[version]
		assert(step ~= nil, `Schema: no migration from version {version}`)
		step(data)
		version += 1
		data.SchemaVersion = version
	end
	return data :: any
end

return Schema
