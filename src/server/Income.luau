--!strict
-- Passive income. Each player is paid for exactly the time since their last payout:
--   * every Config.Economy.IncomeTickSeconds by the tick below (which also sends a fresh state), and
--   * right before anything changes their income rate (Income.settle, called by the buy handlers).
-- Settling before a purchase means a building or upgrade bought just before a tick doesn't earn
-- for time before it was bought.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local BuildingsIncome = require(script.Parent.BuildingsIncome)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Income = {}

-- os.clock() of each player's last payout.
local lastPaid: { [Player]: number } = {}

-- Pays the player their income for the time since their last payout. Call it BEFORE changing
-- anything that affects their income rate (buying a building or an upgrade).
function Income.settle(player: Player)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	local now = os.clock()
	local previous = lastPaid[player]
	lastPaid[player] = now
	if previous == nil then
		return -- first call: start counting from now
	end
	local amount = BuildingsIncome.perSecond(data, player) * (now - previous)
	if amount > 0 then
		Grant.apply(player, { Kind = "Currency", Amount = amount }, "Income")
	end
end

function Income.start()
	Players.PlayerRemoving:Connect(function(player: Player)
		lastPaid[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Economy.IncomeTickSeconds)
			for _, player in Players:GetPlayers() do
				Income.settle(player)
				-- The regular snapshot also fills in the HUD of a client that started late.
				StateSync.send(player)
			end
		end
	end)
end

return Income
