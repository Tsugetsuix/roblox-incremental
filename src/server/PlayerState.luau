--!strict
-- The one place that holds each player's live data on the server.
--
-- For now the data lives in memory only (nothing is saved). Step 5 swaps the inside of
-- load/release for ProfileStore (ServerScriptService.Packages.ProfileStore) with session
-- locking, autosave and BindToClose. The functions below keep the same names and
-- signatures, so nothing else has to change when saving is added.

local Schema = require(script.Parent.Data.Schema)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)

local PlayerState = {}

local dataByPlayer: { [Player]: Types.PlayerData } = {}

-- Called when a player joins. Returns their data, or nil if loading failed (then kick them).
function PlayerState.load(player: Player): Types.PlayerData?
	local data = Schema.migrate(Schema.template())
	dataByPlayer[player] = data
	return data
end

-- Called when a player leaves.
function PlayerState.release(player: Player)
	local data = dataByPlayer[player]
	if data then
		data.LastSeen = os.time()
	end
	dataByPlayer[player] = nil
end

-- Returns the player's live data, or nil if it isn't loaded (yet, or any more).
-- Only server code may change it, and currency/items only through Grant.
function PlayerState.get(player: Player): Types.PlayerData?
	return dataByPlayer[player]
end

return PlayerState
