--!strict
-- TEMPORARY test shop, added by lane A so buildings and upgrades can be tested in Studio.
-- Lane C replaces this file with the real shop screen; delete it then (and its line in Main.client.luau).
--
-- Left column: every Shop building (name, cost, owned). Right column: every Shop upgrade
-- (name, cost, effect). Blueprint buildings and pack-exclusive upgrades come from packs, so they're not here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local UI = require(script.Parent.UI)

local BUTTON_WIDTH = 150
local BUTTON_HEIGHT = 30
local ROW_STEP = 34
local MARGIN = 8
local TOP = 60

local TestShop = {}

local function effectText(effect: Types.UpgradeEffect): string
	if effect.Kind == "BuildingMultiplier" then
		return Strings.format("Shop.Effect.BuildingMultiplier", {
			value = effect.Value,
			building = Strings.get("Shop.Building." .. effect.BuildingId),
		})
	end
	return Strings.format("Shop.Effect." .. effect.Kind, { value = effect.Value })
end

function TestShop.start()
	local _, canvas = UI.createScreen("TestShop")
	local renderers: { (data: Types.PlayerData) -> () } = {}

	local buyBuilding = Remotes.get(Remotes.Names.BuyBuilding)
	local row = 0
	for _, building in Config.Buildings do
		if building.Source == "Shop" then
			local button = UI.button(
				canvas,
				"",
				UDim2.fromOffset(BUTTON_WIDTH, BUTTON_HEIGHT),
				UDim2.fromOffset(MARGIN, TOP + row * ROW_STEP),
				11
			)
			button.Name = "Building" .. building.Id
			button.Activated:Connect(function()
				buyBuilding:FireServer(building.Id)
			end)
			row += 1

			table.insert(renderers, function(data: Types.PlayerData)
				local owned = data.Buildings[building.Id] or 0
				local cost = Costs.building(building, owned)
				button.Text = `{Strings.get("Shop.Building." .. building.Id)}  ({owned})\n`
					.. Strings.format("Common.CostLabel", { cost = Format.number(cost) })
				button.BackgroundColor3 = if data.Currency >= cost then Palette.Clay else Palette.Stone
			end)
		end
	end

	local buyUpgrade = Remotes.get(Remotes.Names.BuyUpgrade)
	row = 0
	for _, upgrade in Config.Upgrades do
		if upgrade.Source == "Shop" then
			-- Right-aligned: scale 1 is the right edge of the 640x360 design canvas.
			local button = UI.button(
				canvas,
				"",
				UDim2.fromOffset(BUTTON_WIDTH, BUTTON_HEIGHT),
				UDim2.new(1, -MARGIN, 0, TOP + row * ROW_STEP),
				11
			)
			button.Name = "Upgrade" .. upgrade.Id
			button.AnchorPoint = Vector2.new(1, 0)
			button.Activated:Connect(function()
				buyUpgrade:FireServer(upgrade.Id)
			end)
			row += 1

			table.insert(renderers, function(data: Types.PlayerData)
				local name = Strings.get("Shop.Upgrade." .. upgrade.Id)
				if data.Upgrades[upgrade.Id] then
					button.Text = `{name}\n{Strings.get("Shop.Bought")}`
					button.BackgroundColor3 = Palette.MossDark
				else
					button.Text = `{name}  {Format.number(upgrade.Cost)}\n{effectText(upgrade.Effect)}`
					button.BackgroundColor3 = if data.Currency >= upgrade.Cost then Palette.Water else Palette.Stone
				end
			end)
		end
	end

	Remotes.get(Remotes.Names.StateChanged).OnClientEvent:Connect(function(data: Types.PlayerData)
		for _, render in renderers do
			render(data)
		end
	end)
end

return TestShop
