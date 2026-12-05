--!strict
-- Owner: lane D. The Prestige remote: once the collection is complete (the win), the player
-- may start over with a bigger permanent multiplier.
--
-- Prestige resets: currency (to the starting amount), buildings, upgrades, the collection
-- and the pity counter. It keeps PrestigeCount (+1) and PrestigeMultiplier (+ the per-prestige step).
-- The multiplier boosts clicks (Click.luau) and passive income (BuildingsIncome.luau).
--
-- This is the one place data is reset rather than granted or spent, so it does not go through
-- Grant: there is no reward and no cost, only a fresh start.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PrestigeRules = require(ReplicatedStorage.Shared.PrestigeRules)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Income = require(script.Parent.Income)
local PlayerState = require(script.Parent.PlayerState)
local RateLimit = require(script.Parent.RateLimit)
local StateSync = require(script.Parent.StateSync)

local Prestige = {}

local limiter = RateLimit.new(Config.Prestige.RequestsPerSecond)

-- Resets one player's progress in place. Exposed for tests; the remote handler is the only caller.
function Prestige.reset(data: Types.PlayerData)
	data.Currency = Config.Economy.StartingCurrency
	data.Buildings = {}
	data.Upgrades = {}
	data.Collection = {}
	data.PityCounter = 0
	data.PrestigeCount += 1
	data.PrestigeMultiplier = PrestigeRules.nextMultiplier(data)
end

local function onPrestige(player: Player)
	if not limiter:allow(player) then
		return
	end
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	-- No payload. The only check: the player has won (owns the whole collection).
	if not PrestigeRules.isCollectionComplete(data) then
		return
	end

	-- Close the income period at the old rate, so no income from before the reset
	-- is paid out later at the new rate (and none of it carries over: currency resets).
	Income.settle(player)
	Prestige.reset(data)
	StateSync.send(player)
end

function Prestige.start()
	Remotes.get(Remotes.Names.Prestige).OnServerEvent:Connect(onPrestige)
end

return Prestige
