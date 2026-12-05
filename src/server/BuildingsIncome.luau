--!strict
-- How much passive income a player's buildings make per second, with upgrades and the
-- prestige multiplier applied.
-- Pure function on the player's data; Income.luau does the paying.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)
local SettlementEffects = require(script.Parent.SettlementEffects)
local UpgradesEffects = require(script.Parent.UpgradesEffects)

local BuildingsIncome = {}

function BuildingsIncome.perSecond(data: Types.PlayerData, player: Player?): number
	local total = 0
	for _, building in Config.Buildings do
		local count = data.Buildings[building.Id] or 0
		if count > 0 then
			total += building.IncomePerSecond * count * UpgradesEffects.buildingMultiplier(data, building.Id) * SettlementEffects.buildingSynergyMultiplier(
				data,
				building.Id
			)
		end
	end
	for _, item in Config.Items do
		if item.Category == "Creature" and item.CreatureIncomePerSecond ~= nil and data.Collection[item.Id] then
			total += item.CreatureIncomePerSecond
		end
	end
	return total
		* UpgradesEffects.incomeMultiplier(data)
		* data.PrestigeMultiplier
		* SettlementEffects.incomeMultiplier(player, data)
end

return BuildingsIncome
