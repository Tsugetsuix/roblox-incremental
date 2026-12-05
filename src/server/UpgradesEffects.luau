--!strict
-- What a player's owned upgrades add up to. Pure functions on the player's data: no remotes, no changes.
-- Effects of the same kind multiply together (two x2 click upgrades = x4).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Types = require(ReplicatedStorage.Shared.Types)

local UpgradesEffects = {}

-- Multiplier on coins per click.
function UpgradesEffects.clickMultiplier(data: Types.PlayerData): number
	local multiplier = 1
	for _, upgrade in Config.Upgrades do
		local effect = upgrade.Effect
		if data.Upgrades[upgrade.Id] and effect.Kind == "ClickMultiplier" then
			multiplier *= effect.Value
		end
	end
	return multiplier
end

-- Multiplier on the income of one building type.
function UpgradesEffects.buildingMultiplier(data: Types.PlayerData, buildingId: string): number
	local multiplier = 1
	for _, upgrade in Config.Upgrades do
		local effect = upgrade.Effect
		if data.Upgrades[upgrade.Id] and effect.Kind == "BuildingMultiplier" and effect.BuildingId == buildingId then
			multiplier *= effect.Value
		end
	end
	return multiplier
end

-- Multiplier on all building income.
function UpgradesEffects.incomeMultiplier(data: Types.PlayerData): number
	local multiplier = 1
	for _, upgrade in Config.Upgrades do
		local effect = upgrade.Effect
		if data.Upgrades[upgrade.Id] and effect.Kind == "IncomeMultiplier" then
			multiplier *= effect.Value
		end
	end
	return multiplier
end

return UpgradesEffects
