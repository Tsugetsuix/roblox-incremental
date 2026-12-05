--!strict
-- Passive income: every Config.Economy.IncomeTickSeconds, each player gets their building
-- income for the time that actually passed, then a fresh state snapshot.
-- The regular snapshot also makes sure a client that started late still gets its HUD filled in.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Buildings = require(script.Parent.Buildings)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Income = {}

local function tick(elapsed: number)
	for _, player in Players:GetPlayers() do
		local data = PlayerState.get(player)
		if data ~= nil then
			local amount = Buildings.incomePerSecond(data) * elapsed
			if amount > 0 then
				Grant.apply(player, { Kind = "Currency", Amount = amount }, "Income")
			end
			StateSync.send(player)
		end
	end
end

function Income.start()
	task.spawn(function()
		while true do
			-- task.wait returns the real time waited, so income stays correct if the server lags.
			local elapsed = task.wait(Config.Economy.IncomeTickSeconds)
			tick(elapsed)
		end
	end)
end

return Income
