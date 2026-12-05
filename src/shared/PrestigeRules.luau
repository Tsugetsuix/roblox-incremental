--!strict
-- Owner: lane D. The win condition and prestige rules, as pure functions on PlayerData.
-- Shared so the server (which decides) and the client (which only shows) use the same rules.
--
-- Win: own every item in Config.Items (the collection). That unlocks prestige.
-- Prestige: start over with a bigger permanent multiplier on clicks and passive income.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)

local PrestigeRules = {}

-- How many collection items the player owns.
function PrestigeRules.ownedCount(data: Types.PlayerData): number
	local owned = 0
	for _, item in Config.Items do
		if data.Collection[item.Id] then
			owned += 1
		end
	end
	return owned
end

-- True when the player owns every item: they have won, and may prestige.
function PrestigeRules.isCollectionComplete(data: Types.PlayerData): boolean
	return Config.CollectionSize > 0 and PrestigeRules.ownedCount(data) >= Config.CollectionSize
end

-- The multiplier the player will have after their next prestige.
function PrestigeRules.nextMultiplier(data: Types.PlayerData): number
	return data.PrestigeMultiplier + Config.Prestige.MultiplierPerPrestige
end

return PrestigeRules
