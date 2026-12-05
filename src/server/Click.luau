--!strict
-- The manual click: a secondary accelerator next to building income.
-- Includes server-authoritative rapid-click combo streaks and occasional crit hits.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local RateLimit = require(script.Parent.RateLimit)
local StateSync = require(script.Parent.StateSync)
local SettlementEffects = require(script.Parent.SettlementEffects)
local UpgradesEffects = require(script.Parent.UpgradesEffects)

local Click = {}

local limiter = RateLimit.new(Config.RateLimits.ClicksPerSecond)

type ComboState = {
	LastTime: number,
	Streak: number,
}
local combos: { [Player]: ComboState } = {}

local function onClick(player: Player)
	-- Over the limit: drop the click silently (an autoclicker gets no reward, no error spam).
	if not limiter:allow(player) then
		return
	end
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	local now = os.clock()
	local combo = combos[player]
	if combo == nil then
		combo = { LastTime = 0, Streak = 0 }
		combos[player] = combo
	end

	if now - combo.LastTime <= Config.Economy.ClickComboWindowSeconds then
		combo.Streak += 1
	else
		combo.Streak = 0
	end
	combo.LastTime = now

	local comboMult = math.min(
		Config.Economy.ClickComboMaxMultiplier,
		1 + combo.Streak * Config.Economy.ClickComboStep
	)
	local critMult = if math.random() < Config.Economy.ClickCritChance
		then Config.Economy.ClickCritMultiplier
		else 1

	local baseAmount = Config.Economy.ClickValue
		* UpgradesEffects.clickMultiplier(data)
		* SettlementEffects.clickMultiplier(player)
	local amount = math.max(1, math.floor(baseAmount * comboMult * critMult + 0.5))
	Grant.apply(player, { Kind = "Currency", Amount = amount }, "Click")
	StateSync.send(player)
end

function Click.start()
	Players.PlayerRemoving:Connect(function(player: Player)
		combos[player] = nil
	end)
	Remotes.get(Remotes.Names.Click).OnServerEvent:Connect(onClick)
end

return Click
