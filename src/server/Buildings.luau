--!strict
-- Buildings: buying them with soft currency, and the passive income they produce.
-- Step 1 only sells Shop buildings (the Hut). Blueprint buildings are unlocked by packs in step 3.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Buildings = {}

local byId: { [string]: Types.Building } = {}
for _, building in Config.Buildings do
	byId[building.Id] = building
end

-- Total passive currency per second from all buildings this player owns.
function Buildings.incomePerSecond(data: Types.PlayerData): number
	local total = 0
	for id, count in data.Buildings do
		local building = byId[id]
		if building then
			total += building.IncomePerSecond * count
		end
	end
	return total
end

local function onBuyBuilding(player: Player, buildingId: unknown)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	-- Validate the payload: must be the Id of a building sold in the shop.
	if typeof(buildingId) ~= "string" then
		return
	end
	local building = byId[buildingId]
	if building == nil or building.Source ~= "Shop" then
		return
	end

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
