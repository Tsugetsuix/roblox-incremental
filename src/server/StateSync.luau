--!strict
-- Sends the player's current state snapshot to their client via StateChanged.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local PlayerState = require(script.Parent.PlayerState)

local StateSync = {}

function StateSync.send(player: Player)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats ~= nil then
		local coins = leaderstats:FindFirstChild(Strings.get("Common.Currency"))
		if coins ~= nil and coins:IsA("IntValue") then
			coins.Value = math.floor(data.Currency)
		end
	end

	Remotes.get(Remotes.Names.StateChanged):FireClient(player, data)
end

return StateSync
