--!strict
-- Multipliers and persistent state helpers for Frenzies, Building Synergies, Garden buffs, Trade Board, and Milestones.
-- Server-authoritative; persistent fields live on Types.PlayerData (Schema v2).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local PlayerState = require(script.Parent.PlayerState)

local SettlementEffects = {}

export type FrenzyState = {
	Kind: "Harvest" | "Click",
	Multiplier: number,
	ExpiresAt: number,
}

local frenzyByPlayer: { [Player]: FrenzyState } = {}
local marketPrices: { [string]: number } = {}
local marketTrends: { [string]: number } = {}

for _, good in Config.Settlement.Trade.Goods do
	marketPrices[good.Id] = good.BasePrice
	marketTrends[good.Id] = 0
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

function SettlementEffects.getMilestoneProgress(data: Types.PlayerData, def: Config.MilestoneDef): number
	if def.Kind == "Building" and def.TargetId ~= nil then
		return data.Buildings[def.TargetId] or 0
	elseif def.Kind == "Collection" then
		return countCollection(data)
	elseif def.Kind == "Tornado" then
		return data.TornadoesBlocked
	elseif def.Kind == "Raid" then
		return data.RaidsRepelled
	end
	return 0
end

function SettlementEffects.checkMilestones(data: Types.PlayerData)
	for _, def in Config.Settlement.Milestones.List do
		if not data.Milestones[def.Id] then
			if SettlementEffects.getMilestoneProgress(data, def) >= def.TargetCount then
				data.Milestones[def.Id] = true
			end
		end
	end
end

function SettlementEffects.incomeMultiplier(player: Player?, data: Types.PlayerData): number
	SettlementEffects.checkMilestones(data)

	local mult = 1
	local now = os.clock()

	if player ~= nil then
		local frenzy = frenzyByPlayer[player]
		if frenzy ~= nil then
			if now > frenzy.ExpiresAt then
				frenzyByPlayer[player] = nil
			elseif frenzy.Kind == "Harvest" then
				mult *= frenzy.Multiplier
			end
		end
	end

	local cropBonusById: { [string]: number } = {}
	for _, crop in Config.Settlement.Garden.Crops do
		cropBonusById[crop.Id] = crop.IncomeBonus
	end
	local gardenBonus = 0
	for _, plot in data.Garden do
		gardenBonus += cropBonusById[plot.CropId] or 0
	end
	mult *= (1 + gardenBonus)

	local milestoneCount = 0
	for _, unlocked in data.Milestones do
		if unlocked then
			milestoneCount += 1
		end
	end
	mult *= (1 + milestoneCount * Config.Settlement.Milestones.BonusPerMilestone)

	return mult
end

function SettlementEffects.clickMultiplier(player: Player): number
	local frenzy = frenzyByPlayer[player]
	if frenzy ~= nil then
		if os.clock() > frenzy.ExpiresAt then
			frenzyByPlayer[player] = nil
		elseif frenzy.Kind == "Click" then
			return frenzy.Multiplier
		end
	end
	return 1
end

function SettlementEffects.triggerRandomFrenzy(player: Player)
	local now = os.clock()
	if math.random() < 0.5 then
		frenzyByPlayer[player] = {
			Kind = "Harvest",
			Multiplier = Config.Settlement.Frenzy.HarvestMultiplier,
			ExpiresAt = now + Config.Settlement.Frenzy.HarvestDurationSeconds,
		}
	else
		frenzyByPlayer[player] = {
			Kind = "Click",
			Multiplier = Config.Settlement.Frenzy.ClickMultiplier,
			ExpiresAt = now + Config.Settlement.Frenzy.ClickDurationSeconds,
		}
	end
	SettlementEffects.sync(player)
end

function SettlementEffects.recordDefense(player: Player, kind: "Tornado" | "Raid")
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	if kind == "Tornado" then
		data.TornadoesBlocked += 1
	else
		data.RaidsRepelled += 1
	end
	SettlementEffects.checkMilestones(data)
	SettlementEffects.sync(player)
end

function SettlementEffects.sync(player: Player)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	SettlementEffects.checkMilestones(data)
	local nowClock = os.clock()
	local nowTime = os.time()

	local frenzy = frenzyByPlayer[player]
	local frenzyPayload = nil
	if frenzy ~= nil and frenzy.ExpiresAt > nowClock then
		frenzyPayload = {
			Kind = frenzy.Kind,
			Multiplier = frenzy.Multiplier,
			RemainingSeconds = math.ceil(frenzy.ExpiresAt - nowClock),
		}
	else
		frenzyByPlayer[player] = nil
	end

	local gardenPayload: { [string]: { CropId: string, RemainingSeconds: number } } = {}
	for slotKey, plot in data.Garden do
		gardenPayload[slotKey] = {
			CropId = plot.CropId,
			RemainingSeconds = math.max(0, math.ceil(plot.ReadyAt - nowTime)),
		}
	end

	local cropCosts: { [string]: number } = {}
	for _, crop in Config.Settlement.Garden.Crops do
		local activeCount = 0
		for _, plot in data.Garden do
			if plot.CropId == crop.Id then
				activeCount += 1
			end
		end
		cropCosts[crop.Id] = crop.Cost * (activeCount + 1)
	end

	local milestonePayload: { [string]: { Progress: number, Unlocked: boolean } } = {}
	for _, def in Config.Settlement.Milestones.List do
		milestonePayload[def.Id] = {
			Progress = SettlementEffects.getMilestoneProgress(data, def),
			Unlocked = data.Milestones[def.Id] == true,
		}
	end

	Remotes.get(Remotes.Names.SettlementState):FireClient(player, {
		Frenzy = frenzyPayload,
		Garden = gardenPayload,
		CropCosts = cropCosts,
		TradeStock = data.TradeStock,
		TradePrices = marketPrices,
		TradeTrends = marketTrends,
		Milestones = milestonePayload,
		IncomeMultiplier = SettlementEffects.incomeMultiplier(player, data),
	})
end

function SettlementEffects.start()
	Players.PlayerRemoving:Connect(function(player: Player)
		frenzyByPlayer[player] = nil
	end)
end

return SettlementEffects
