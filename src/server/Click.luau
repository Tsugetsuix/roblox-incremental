--!strict
-- Server handler for the Click remote. Rate-limited by Config.RateLimits.ClicksPerSecond.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local RateLimiter = require(script.Parent.RateLimiter)
local StateSync = require(script.Parent.StateSync)

local Click = {}

function Click.start()
	local clickRemote = Remotes.get(Remotes.Names.Click)
	local limiter = RateLimiter.new(Config.RateLimits.ClicksPerSecond)

	clickRemote.OnServerEvent:Connect(function(player: Player)
		if PlayerState.get(player) == nil then
			return
		end
		if not limiter:allow(player) then
			return
		end

		Grant.apply(player, { Kind = "Currency", Amount = Config.Economy.ClickValue }, "Click")
		StateSync.send(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		limiter:clear(player)
	end)
end

return Click
