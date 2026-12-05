--!strict
-- Buying upgrades with soft currency (the BuyUpgrade remote). Each upgrade is bought once.
-- Only Source = "Shop" upgrades are for sale; "PackExclusive" ones come from packs (lane B).
-- What owned upgrades do: UpgradesEffects.luau.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Grant = require(script.Parent.Grant)
local Income = require(script.Parent.Income)
local PlayerState = require(script.Parent.PlayerState)
local StateSync = require(script.Parent.StateSync)

local Upgrades = {}

local byId: { [string]: Types.Upgrade } = {}
for _, upgrade in Config.Upgrades do
	byId[upgrade.Id] = upgrade
end

local function onBuyUpgrade(player: Player, upgradeId: unknown)
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	-- Validate the payload: must be a shop upgrade the player doesn't own yet.
	if typeof(upgradeId) ~= "string" then
		return
	end
	local upgrade = byId[upgradeId]
	if upgrade == nil or upgrade.Source ~= "Shop" or data.Upgrades[upgrade.Id] then
		return
	end

	-- Pay out income up to now at the old rate, before the upgrade changes it.
	Income.settle(player)

	if not Grant.spend(player, upgrade.Cost) then
		return
	end
	data.Upgrades[upgrade.Id] = true
	StateSync.send(player)
end

function Upgrades.start()
	Remotes.get(Remotes.Names.BuyUpgrade).OnServerEvent:Connect(onBuyUpgrade)
end

return Upgrades
