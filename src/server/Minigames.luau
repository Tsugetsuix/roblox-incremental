--!strict
-- Garden Plot and Trade Board minigames.
-- Server-authoritative: rate-limited, validates unlocks, stores in PlayerData, and uses Grant.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Grant = require(script.Parent.Grant)
local Income = require(script.Parent.Income)
local PlayerState = require(script.Parent.PlayerState)
local RateLimit = require(script.Parent.RateLimit)
local SettlementEffects = require(script.Parent.SettlementEffects)
local StateSync = require(script.Parent.StateSync)

local Minigames = {}

local gardenLimiter = RateLimit.new(Config.RateLimits.GardenActionsPerSecond)
local tradeLimiter = RateLimit.new(Config.RateLimits.TradeActionsPerSecond)

local cropById: { [string]: Config.CropDef } = {}
for _, crop in Config.Settlement.Garden.Crops do
	cropById[crop.Id] = crop
end

local goodById: { [string]: Config.GoodDef } = {}
for _, good in Config.Settlement.Trade.Goods do
	goodById[good.Id] = good
end

local function onGardenAction(player: Player, payload: unknown)
	if not gardenLimiter:allow(player) or typeof(payload) ~= "table" then
		return
	end
	local action = (payload :: any).Action
	local slot = (payload :: any).Slot
	local cropId = (payload :: any).CropId
	if typeof(action) ~= "string" or typeof(slot) ~= "number" then
		return
	end
	if slot < 1 or slot > Config.Settlement.Garden.GridSize or slot ~= math.floor(slot) then
		return
	end

	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	if (data.Buildings[Config.Settlement.Garden.UnlockBuildingId] or 0) <= 0 then
		return
	end

	local slotKey = tostring(slot)
	if action == "Plant" then
		if typeof(cropId) ~= "string" then
			return
		end
		local crop = cropById[cropId]
		if crop == nil or data.Garden[slotKey] ~= nil then
			return
		end
		local activeCount = 0
		for _, plot in data.Garden do
			if plot.CropId == crop.Id then
				activeCount += 1
			end
		end
		local cost = crop.Cost * (activeCount + 1)
		if not Grant.spend(player, cost) then
			return
		end
		Income.settle(player)
		data.Garden[slotKey] = {
			CropId = crop.Id,
			ReadyAt = os.time() + crop.GrowSeconds,
		}
		StateSync.send(player)
		SettlementEffects.sync(player)
	elseif action == "Harvest" then
		local plot = data.Garden[slotKey]
		if plot == nil or os.time() < plot.ReadyAt then
			return
		end
		local crop = cropById[plot.CropId]
		Income.settle(player)
		data.Garden[slotKey] = nil
		if crop ~= nil then
			Grant.apply(player, { Kind = "Currency", Amount = crop.RewardCoins }, "Garden")
		end
		StateSync.send(player)
		SettlementEffects.sync(player)
	end
end

local function onTradeAction(player: Player, payload: unknown)
	if not tradeLimiter:allow(player) or typeof(payload) ~= "table" then
		return
	end
	local action = (payload :: any).Action
	local goodId = (payload :: any).GoodId
	if typeof(action) ~= "string" or typeof(goodId) ~= "string" then
		return
	end
	if goodById[goodId] == nil then
		return
	end

	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	if (data.Buildings[Config.Settlement.Trade.UnlockBuildingId] or 0) <= 0 then
		return
	end

	local prices = SettlementEffects.getMarket()
	local price = prices[goodId]
	if price == nil then
		return
	end

	local owned = data.TradeStock[goodId] or 0
	if action == "Buy" then
		if owned >= Config.Settlement.Trade.MaxStockPerGood then
			return
		end
		if not Grant.spend(player, price) then
			return
		end
		data.TradeStock[goodId] = owned + 1
		StateSync.send(player)
		SettlementEffects.sync(player)
	elseif action == "Sell" then
		if owned <= 0 then
			return
		end
		data.TradeStock[goodId] = owned - 1
		Grant.apply(player, { Kind = "Currency", Amount = price }, "Trade")
		StateSync.send(player)
		SettlementEffects.sync(player)
	end
end

function Minigames.start()
	Remotes.get(Remotes.Names.GardenAction).OnServerEvent:Connect(onGardenAction)
	Remotes.get(Remotes.Names.TradeAction).OnServerEvent:Connect(onTradeAction)

	task.spawn(function()
		local elapsed = 0
		while true do
			task.wait(1)
			elapsed += 1
			if elapsed >= Config.Settlement.Trade.TickSeconds then
				elapsed = 0
				SettlementEffects.rollMarketPrices()
			end
			for _, player in Players:GetPlayers() do
				SettlementEffects.sync(player)
			end
		end
	end)
end

return Minigames
