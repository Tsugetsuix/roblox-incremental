--!strict
-- Sends a player a snapshot of their own data over the StateChanged remote.
-- Call StateSync.send(player) after anything that changes what their HUD should show.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerState = require(script.Parent.PlayerState)

local StateSync = {}

function StateSync.send(player: Player)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	-- FireClient sends a copy; the client can never change the server's table.
	Remotes.get(Remotes.Names.StateChanged):FireClient(player, data)
end

return StateSync
