--!strict
-- Runtime multipliers and state for Frenzies, Building Synergies, Garden buffs, Trade Board, and Milestones.
-- Server-authoritative; never modifies Currency directly.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local PlayerState = require(script.Parent.PlayerState)

local SettlementEffects = {}

export type GardenPlot = {
	CropId: string,
	ReadyAt: number,
}

export type FrenzyState = {
	Kind: "Harvest" | "Click",
	Multiplier: number,
	ExpiresAt: number,
}

export type RuntimeState = {
	Frenzy: FrenzyState?,
	Garden: { [number]: GardenPlot },
	TradeStock: { [string]: number },
	TornadoesBlocked: number,
	RaidsRepelled: number,
	UnlockedMilestones: { [string]: boolean },
}

local stateByPlayer: { [Player]: RuntimeState } = {}
local marketPrices: { [string]: number } = {}
local marketTrends: { [string]: number } = {}

for _, good in Config.Settlement.Trade.Goods do
	marketPrices[good.Id] = good.BasePrice
	marketTrends[good.Id] = 0
end

function SettlementEffects.getRuntime(player: Player): RuntimeState
	local rt = stateByPlayer[player]
	if rt == nil then
		rt = {
			Frenzy = nil,
			Garden = {},
			TradeStock = {},
			TornadoesBlocked = 0,
			RaidsRepelled = 0,
			UnlockedMilestones = {},
		}
		stateByPlayer[player] = rt
	end
	return rt
end

function SettlementEffects.getMarket(): ({ [string]: number }, { [string]: number })
	return marketPrices, marketTrends
end

function SettlementEffects.rollMarketPrices()
	for _, good in Config.Settlement.Trade.Goods do
		local oldPrice = marketPrices[good.Id] or good.BasePrice
		local mult = good.MinMult + math.random() * (good.MaxMult - good.MinMult)
		local newPrice = math.max(1, math.floor(good.BasePrice * mult + 0.5))
		marketPrices[good.Id] = newPrice
		marketTrends[good.Id] = if newPrice > oldPrice then 1 elseif newPrice < oldPrice then -1 else 0
	end
end

function SettlementEffects.buildingSynergyMultiplier(data: Types.PlayerData, buildingId: string): number
	local mult = 1
	for _, syn in Config.Settlement.Synergies do
		if syn.Target == buildingId then
			local sourceCount = data.Buildings[syn.Source] or 0
			if sourceCount > 0 then
				mult += math.min(syn.MaxBonus, sourceCount * syn.BonusPerSource)
			end
		end
	end
	return mult
end

local function countCollection(data: Types.PlayerData): number
	local count = 0
	for _, item in Config.Items do
		if data.Collection[item.Id] then
			count += 1
		end
	end
	return count
end

function SettlementEffects.getMilestoneProgress(rt: RuntimeState, data: Types.PlayerData, def: any): number
	if def.Kind == "Building" and def.TargetId ~= nil then
		return data.Buildings[def.TargetId] or 0
	elseif def.Kind == "Collection" then
		return countCollection(data)
	elseif def.Kind == "Tornado" then
		return rt.TornadoesBlocked
	elseif def.Kind == "Raid" then
		return rt.RaidsRepelled
	end
	return 0
end

function SettlementEffects.checkMilestones(player: Player, data: Types.PlayerData)
	local rt = SettlementEffects.getRuntime(player)
	for _, def in Config.Settlement.Milestones.List do
		if not rt.UnlockedMilestones[def.Id] then
			if SettlementEffects.getMilestoneProgress(rt, data, def) >= def.TargetCount then
				rt.UnlockedMilestones[def.Id] = true
			end
		end
	end
end

function SettlementEffects.incomeMultiplier(player: Player?, data: Types.PlayerData): number
	if player == nil then
		return 1
	end
	local rt = SettlementEffects.getRuntime(player)
	SettlementEffects.checkMilestones(player, data)

	local mult = 1
	local now = os.clock()

	-- Active Harvest Frenzy
	if rt.Frenzy ~= nil then
		if now > rt.Frenzy.ExpiresAt then
			rt.Frenzy = nil
		elseif rt.Frenzy.Kind == "Harvest" then
			mult *= rt.Frenzy.Multiplier
		end
	end

	-- Growing Garden crop buffs
	local cropBonusById: { [string]: number } = {}
	for _, crop in Config.Settlement.Garden.Crops do
		cropBonusById[crop.Id] = crop.IncomeBonus
	end
	local gardenBonus = 0
	for _, plot in rt.Garden do
		gardenBonus += cropBonusById[plot.CropId] or 0
	end
	mult *= (1 + gardenBonus)

	-- Unlocked milestones
	local milestoneCount = 0
	for _, unlocked in rt.UnlockedMilestones do
		if unlocked then
			milestoneCount += 1
		end
	end
	mult *= (1 + milestoneCount * Config.Settlement.Milestones.BonusPerMilestone)

	return mult
end

function SettlementEffects.clickMultiplier(player: Player): number
	local rt = SettlementEffects.getRuntime(player)
	if rt.Frenzy ~= nil then
		if os.clock() > rt.Frenzy.ExpiresAt then
			rt.Frenzy = nil
		elseif rt.Frenzy.Kind == "Click" then
			return rt.Frenzy.Multiplier
		end
	end
	return 1
end

function SettlementEffects.triggerRandomFrenzy(player: Player)
	local rt = SettlementEffects.getRuntime(player)
	local now = os.clock()
	if math.random() < 0.5 then
		rt.Frenzy = {
			Kind = "Harvest",
			Multiplier = Config.Settlement.Frenzy.HarvestMultiplier,
			ExpiresAt = now + Config.Settlement.Frenzy.HarvestDurationSeconds,
		}
	else
		rt.Frenzy = {
			Kind = "Click",
			Multiplier = Config.Settlement.Frenzy.ClickMultiplier,
			ExpiresAt = now + Config.Settlement.Frenzy.ClickDurationSeconds,
		}
	end
	SettlementEffects.sync(player)
end

function SettlementEffects.recordDefense(player: Player, kind: "Tornado" | "Raid")
	local rt = SettlementEffects.getRuntime(player)
	if kind == "Tornado" then
		rt.TornadoesBlocked += 1
	else
		rt.RaidsRepelled += 1
	end
	local data = PlayerState.get(player)
	if data ~= nil then
		SettlementEffects.checkMilestones(player, data)
	end
	SettlementEffects.sync(player)
end

function SettlementEffects.sync(player: Player)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	local rt = SettlementEffects.getRuntime(player)
	SettlementEffects.checkMilestones(player, data)
	local now = os.clock()

	local frenzyPayload = nil
	if rt.Frenzy ~= nil and rt.Frenzy.ExpiresAt > now then
		frenzyPayload = {
			Kind = rt.Frenzy.Kind,
			Multiplier = rt.Frenzy.Multiplier,
			RemainingSeconds = math.ceil(rt.Frenzy.ExpiresAt - now),
		}
	else
		rt.Frenzy = nil
	end

	local gardenPayload: { [string]: { CropId: string, RemainingSeconds: number } } = {}
	for slot, plot in rt.Garden do
		gardenPayload[tostring(slot)] = {
			CropId = plot.CropId,
			RemainingSeconds = math.max(0, math.ceil(plot.ReadyAt - now)),
		}
	end

	local milestonePayload: { [string]: { Progress: number, Unlocked: boolean } } = {}
	for _, def in Config.Settlement.Milestones.List do
		milestonePayload[def.Id] = {
			Progress = SettlementEffects.getMilestoneProgress(rt, data, def),
			Unlocked = rt.UnlockedMilestones[def.Id] == true,
		}
	end

	local cropCosts: { [string]: number } = {}
	for _, crop in Config.Settlement.Garden.Crops do
		local activeCount = 0
		for _, plot in rt.Garden do
			if plot.CropId == crop.Id then
				activeCount += 1
			end
		end
		cropCosts[crop.Id] = crop.Cost * (activeCount + 1)
	end

	Remotes.get(Remotes.Names.SettlementState):FireClient(player, {
		Frenzy = frenzyPayload,
		Garden = gardenPayload,
		CropCosts = cropCosts,
		TradeStock = rt.TradeStock,
		TradePrices = marketPrices,
		TradeTrends = marketTrends,
		Milestones = milestonePayload,
		IncomeMultiplier = SettlementEffects.incomeMultiplier(player, data),
	})
end

function SettlementEffects.start()
	Players.PlayerRemoving:Connect(function(player: Player)
		stateByPlayer[player] = nil
	end)
end

return SettlementEffects
