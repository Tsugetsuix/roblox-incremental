--!strict
-- Random world events: clickable flying birds, wandering merchants, tornadoes, and unknown force raids.
-- Server-authoritative: spawns events per player, validates defense/claims, and pays via Grant.apply.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local BuildingsIncome = require(script.Parent.BuildingsIncome)
local Grant = require(script.Parent.Grant)
local Income = require(script.Parent.Income)
local PlayerState = require(script.Parent.PlayerState)
local SettlementEffects = require(script.Parent.SettlementEffects)
local StateSync = require(script.Parent.StateSync)

local WorldEvents = {}

export type EventKind = "Bird" | "Merchant" | "Tornado" | "Raid"

type ActiveEvent = {
	Id: string,
	Kind: EventKind,
	ExpiresAt: number,
	ClicksRemaining: number,
}

local activeByPlayer: { [Player]: ActiveEvent } = {}
local nextEventSeq = 0

local function countTotalBuildings(buildings: { [string]: number }): number
	local total = 0
	for _, count in buildings do
		total += count
	end
	return total
end

local function pickRandomOwnedBuilding(buildings: { [string]: number }): string?
	local owned: { string } = {}
	for id, count in buildings do
		if count > 0 and id ~= "Guard" then
			table.insert(owned, id)
		end
	end
	if #owned == 0 then
		for id, count in buildings do
			if count > 0 then
				table.insert(owned, id)
			end
		end
	end
	if #owned == 0 then
		return nil
	end
	return owned[math.random(1, #owned)]
end

local function getEventDuration(kind: EventKind): number
	if kind == "Tornado" then
		return Config.Economy.TornadoDurationSeconds
	elseif kind == "Raid" then
		return Config.Economy.RaidDurationSeconds
	elseif kind == "Merchant" then
		return Config.Economy.MerchantDurationSeconds
	end
	return Config.Economy.BirdDurationSeconds
end

local function computeReward(kind: EventKind, incomePerSecond: number): number
	if kind == "Raid" then
		return math.max(
			Config.Economy.RaidMinReward,
			math.floor(incomePerSecond * Config.Economy.RaidRewardIncomeSeconds + 0.5)
		)
	elseif kind == "Tornado" then
		return math.max(
			Config.Economy.TornadoMinReward,
			math.floor(incomePerSecond * Config.Economy.TornadoRewardIncomeSeconds + 0.5)
		)
	elseif kind == "Merchant" then
		return math.max(
			Config.Economy.MerchantMinReward,
			math.floor(incomePerSecond * Config.Economy.MerchantRewardIncomeSeconds + 0.5)
		)
	end
	return math.max(
		Config.Economy.BirdMinReward,
		math.floor(incomePerSecond * Config.Economy.BirdRewardIncomeSeconds + 0.5)
	)
end

local function spawnForPlayer(player: Player)
	local data = PlayerState.get(player)
	if player.Parent == nil or data == nil then
		return
	end
	nextEventSeq += 1

	local hasEnoughBuildings = countTotalBuildings(data.Buildings) >= Config.Economy.TornadoMinBuildings
	local roll = math.random()
	local kind: EventKind
	if hasEnoughBuildings and roll < Config.Economy.TornadoChance then
		kind = "Tornado"
	elseif hasEnoughBuildings and roll < Config.Economy.TornadoChance + Config.Economy.RaidChance then
		kind = "Raid"
	elseif math.random() < 0.65 then
		kind = "Bird"
	else
		kind = "Merchant"
	end

	local duration = getEventDuration(kind)
	local guards = data.Buildings.Guard or 0
	local clicksRequired = 1
	local guardBlocked = false
	if kind == "Tornado" then
		clicksRequired = Config.Economy.TornadoClicksToDisperse
	elseif kind == "Raid" then
		clicksRequired = math.max(0, Config.Economy.RaidBaseClicks - guards * 2)
		guardBlocked = clicksRequired == 0
	end

	local id = `evt_{nextEventSeq}`
	activeByPlayer[player] = {
		Id = id,
		Kind = kind,
		ExpiresAt = os.clock() + duration,
		ClicksRemaining = clicksRequired,
	}

	Remotes.get(Remotes.Names.WorldEventSpawned):FireClient(player, {
		Id = id,
		Kind = kind,
		Duration = duration,
		ClicksRequired = clicksRequired,
		GuardBlocked = guardBlocked,
	})

	if kind == "Raid" and guardBlocked then
		task.delay(2.0, function()
			local current = activeByPlayer[player]
			if current == nil or current.Id ~= id or player.Parent == nil then
				return
			end
			activeByPlayer[player] = nil
			local latest = PlayerState.get(player)
			if latest == nil then
				return
			end
			local amount = computeReward("Raid", BuildingsIncome.perSecond(latest, player))
			Grant.apply(player, { Kind = "Currency", Amount = amount }, "WorldEvent")
			SettlementEffects.recordDefense(player, "Raid")
			StateSync.send(player)
			Remotes.get(Remotes.Names.WorldEventClaimed):FireClient(player, {
				Id = id,
				Kind = "Raid",
				Amount = amount,
			})
		end)
		return
	end

	if kind == "Tornado" or kind == "Raid" then
		task.delay(duration, function()
			local current = activeByPlayer[player]
			if current == nil or current.Id ~= id or player.Parent == nil then
				return
			end
			activeByPlayer[player] = nil
			local latest = PlayerState.get(player)
			if latest == nil then
				return
			end
			local victim = pickRandomOwnedBuilding(latest.Buildings)
			if victim ~= nil then
				Income.settle(player)
				latest.Buildings[victim] = math.max(0, (latest.Buildings[victim] or 0) - 1)
				StateSync.send(player)
			end
			Remotes.get(Remotes.Names.WorldEventClaimed):FireClient(player, {
				Id = id,
				Kind = kind,
				Amount = 0,
				DestroyedBuildingId = victim,
			})
		end)
	end
end

local function onClaim(player: Player, eventId: unknown)
	if typeof(eventId) ~= "string" then
		return
	end
	local active = activeByPlayer[player]
	if active == nil or active.Id ~= eventId or os.clock() > active.ExpiresAt then
		return
	end
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	active.ClicksRemaining -= 1
	if active.ClicksRemaining > 0 then
		return
	end

	activeByPlayer[player] = nil
	local amount = computeReward(active.Kind, BuildingsIncome.perSecond(data, player))
	Grant.apply(player, { Kind = "Currency", Amount = amount }, "WorldEvent")
	if active.Kind == "Tornado" or active.Kind == "Raid" then
		SettlementEffects.recordDefense(player, active.Kind)
	elseif math.random() < Config.Settlement.Frenzy.TriggerChance then
		SettlementEffects.triggerRandomFrenzy(player)
	end
	StateSync.send(player)
	Remotes.get(Remotes.Names.WorldEventClaimed):FireClient(player, {
		Id = active.Id,
		Kind = active.Kind,
		Amount = amount,
	})
end

local function runPlayerLoop(player: Player)
	task.spawn(function()
		while player.Parent ~= nil do
			local waitSeconds = math.random(Config.Economy.WorldEventIntervalMin, Config.Economy.WorldEventIntervalMax)
			task.wait(waitSeconds)
			if player.Parent == nil then
				return
			end
			spawnForPlayer(player)
		end
	end)
end

function WorldEvents.start()
	Remotes.get(Remotes.Names.ClaimWorldEvent).OnServerEvent:Connect(onClaim)
	Players.PlayerAdded:Connect(runPlayerLoop)
	Players.PlayerRemoving:Connect(function(player: Player)
		activeByPlayer[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		runPlayerLoop(player)
	end
end

return WorldEvents
