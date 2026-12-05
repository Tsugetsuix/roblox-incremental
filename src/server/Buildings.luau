--!strict
-- Server handler for buying buildings and ticking passive building income.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Buildings = {}

local byId: { [string]: Types.Building } = {}
local blueprintItemByBuildingId: { [string]: string } = {}

for _, building in Config.Buildings do
	byId[building.Id] = building
end

for _, item in Config.Items do
	if item.Category == "Building" and item.BuildingId ~= nil then
		blueprintItemByBuildingId[item.BuildingId] = item.Id
	end
end

function Buildings.getConfig(buildingId: string): Types.Building?
	return byId[buildingId]
end

function Buildings.getCost(building: Types.Building, owned: number): number
	return math.floor(building.BaseCost * (building.CostGrowth ^ owned))
end

function Buildings.isUnlocked(data: Types.PlayerData, building: Types.Building): boolean
	if building.Source == "Shop" then
		return true
	end
	local itemId = blueprintItemByBuildingId[building.Id]
	return itemId ~= nil and data.Collection[itemId] == true
end

function Buildings.getIncomePerSecond(data: Types.PlayerData): number
	local total = 0
	for buildingId, owned in data.Buildings do
		if owned > 0 then
			local building = byId[buildingId]
			if building ~= nil then
				total += building.IncomePerSecond * owned
			end
		end
	end
	return total * data.PrestigeMultiplier
end

function Buildings.start()
	local buyRemote = Remotes.get(Remotes.Names.BuyBuilding)

	buyRemote.OnServerEvent:Connect(function(player: Player, buildingId: unknown)
		if typeof(buildingId) ~= "string" then
			return
		end

		local building = byId[buildingId]
		if building == nil then
			return
		end

		local data = PlayerState.get(player)
		if data == nil then
			return
		end

		if not Buildings.isUnlocked(data, building) then
			return
		end

		local owned = data.Buildings[buildingId] or 0
		local cost = Buildings.getCost(building, owned)
		if not Grant.spend(player, cost) then
			return
		end

		data.Buildings[buildingId] = owned + 1
		StateSync.send(player)
	end)

	task.spawn(function()
		local tickSeconds = Config.Economy.IncomeTickSeconds
		while true do
			task.wait(tickSeconds)
			for _, player in Players:GetPlayers() do
				local data = PlayerState.get(player)
				if data ~= nil then
					local income = Buildings.getIncomePerSecond(data) * tickSeconds
					if income > 0 then
						Grant.apply(player, { Kind = "Currency", Amount = income }, "Income")
						StateSync.send(player)
					end
				end
			end
		end
	end)
end

return Buildings
