--!strict
-- Buying buildings with soft currency (the BuyBuilding remote).
-- Shop buildings can always be bought. Blueprint buildings only once their blueprint item
-- (a Config.Items entry with Category "Building" pointing at them) is in the player's collection.
-- Income from buildings: BuildingsIncome.luau (rate) and Income.luau (payout).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Grant = require(script.Parent.Grant)
local Income = require(script.Parent.Income)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Buildings = {}

local byId: { [string]: Types.Building } = {}
for _, building in Config.Buildings do
	byId[building.Id] = building
end

-- BuildingId -> the item Ids of its blueprints.
local blueprintItems: { [string]: { string } } = {}
for _, item in Config.Items do
	if item.Category == "Building" and item.BuildingId ~= nil then
		local list = blueprintItems[item.BuildingId] or {}
		table.insert(list, item.Id)
		blueprintItems[item.BuildingId] = list
	end
end

-- Can this player build this building at all (ignoring the price)?
function Buildings.isUnlocked(data: Types.PlayerData, building: Types.Building): boolean
	if building.Source == "Shop" then
		return true
	end
	for _, itemId in blueprintItems[building.Id] or {} do
		if data.Collection[itemId] then
			return true
		end
	end
	return false
end

local function onBuyBuilding(player: Player, buildingId: unknown)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	-- Validate the payload: must be the Id of a building this player has unlocked.
	if typeof(buildingId) ~= "string" then
		return
	end
	local building = byId[buildingId]
	if building == nil or not Buildings.isUnlocked(data, building) then
		return
	end

	-- Pay out income up to now at the old rate, before the new building starts earning.
	Income.settle(player)

	local owned = data.Buildings[building.Id] or 0
	if not Grant.spend(player, Costs.building(building, owned)) then
		return
	end
	data.Buildings[building.Id] = owned + 1
	StateSync.send(player)
end

function Buildings.start()
	Remotes.get(Remotes.Names.BuyBuilding).OnServerEvent:Connect(onBuyBuilding)
end

return Buildings
