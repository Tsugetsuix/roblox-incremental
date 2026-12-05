--!strict
-- Settlement Shop modal (replaces temporary TestShop).
-- Tabbed Buildings | Upgrades view using Config, Costs, Strings, and Palette.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local Pager = require(script.Parent.Pager)
local PixelArt = require(script.Parent.PixelArt)
local SoundFx = require(script.Parent.SoundFx)
local StateClient = require(script.Parent.StateClient)
local UI = require(script.Parent.UI)

local Shop = {}

-- Cards per page of each tab (2 columns).
local BUILDINGS_PER_PAGE = 6 -- 3 rows
local UPGRADES_PER_PAGE = 8 -- 4 rows

local blueprintByBuildingId: { [string]: string } = {}
for _, item in Config.Items do
	if item.Category == "Building" and item.BuildingId ~= nil then
		blueprintByBuildingId[item.BuildingId] = item.Id
	end
end

local function isBuildingUnlocked(data: Types.PlayerData, building: Types.Building): boolean
	if building.Source == "Shop" then
		return true
	end
	local itemId = blueprintByBuildingId[building.Id]
	return itemId ~= nil and data.Collection[itemId] == true
end

local function effectText(effect: Types.UpgradeEffect): string
	if effect.Kind == "BuildingMultiplier" then
		return Strings.format("Shop.Effect.BuildingMultiplier", {
			value = effect.Value,
			building = Strings.get("Shop.Building." .. effect.BuildingId),
		})
	end
	return Strings.format("Shop.Effect." .. effect.Kind, { value = effect.Value })
end

function Shop.start(): { SetOpen: (open: boolean) -> (), IsOpen: () -> boolean }
	local gui, canvas = UI.screen("Shop")
	gui.Enabled = false

	-- Dimmed backdrop
	local dim = UI.frame({
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Ink,
		Parent = gui,
	})
	dim.ZIndex = 0
	dim.BackgroundTransparency = 0.45

	local modalOuter, modal = UI.panel({
		Name = "ShopModal",
		Size = UI.px(460, 272),
		Position = UI.px(UI.DesignWidth / 2, UI.DesignHeight / 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(modal, Palette.Parchment, Palette.ParchmentDark)

	-- Header bar
	local header = UI.frame({
		Name = "Header",
		Size = UI.px(456, 30),
		Color = Palette.Bark,
		Parent = modal,
	})
	UI.label({
		Name = "Title",
		Size = UI.px(240, 30),
		Position = UI.px(12, 0),
		Text = Strings.get("Packs.ShopTitle"),
		TextColor = Palette.Cream,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	UI.button({
		Name = "CloseButton",
		Size = UI.px(28, 26),
		Position = UI.px(426, 2),
		Color = Palette.Ember,
		TextColor = Palette.Cream,
		TextSize = 14,
		Text = Strings.get("Packs.Close"),
		Parent = header,
	}, function()
		gui.Enabled = false
	end)

	-- Tabs
	local buildingsPage = UI.frame({
		Name = "BuildingsPage",
		Size = UI.px(436, 196),
		Position = UI.px(10, 64),
		Parent = modal,
	})
	buildingsPage.BackgroundTransparency = 1

	local upgradesPage = UI.frame({
		Name = "UpgradesPage",
		Size = UI.px(436, 196),
		Position = UI.px(10, 64),
		Parent = modal,
	})
	upgradesPage.BackgroundTransparency = 1
	upgradesPage.Visible = false

	local buildingsTabBtn: TextButton
	local upgradesTabBtn: TextButton

	local function selectTab(showBuildings: boolean)
		buildingsPage.Visible = showBuildings
		upgradesPage.Visible = not showBuildings
		buildingsTabBtn.BackgroundColor3 = if showBuildings then Palette.Clay else Palette.Stone
		upgradesTabBtn.BackgroundColor3 = if showBuildings then Palette.Stone else Palette.Water
	end

	buildingsTabBtn = UI.button({
		Name = "BuildingsTab",
		Size = UI.px(130, 24),
		Position = UI.px(10, 35),
		Color = Palette.Clay,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Packs.TabBuildings"),
		Parent = modal,
	}, function()
		selectTab(true)
	end)

	upgradesTabBtn = UI.button({
		Name = "UpgradesTab",
		Size = UI.px(130, 24),
		Position = UI.px(146, 35),
		Color = Palette.Stone,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Packs.TabUpgrades"),
		Parent = modal,
	}, function()
		selectTab(false)
	end)

	local renderers: { (data: Types.PlayerData) -> () } = {}

	-- Page controls sit on the tab row, right side; each page frame carries its own (shown with its tab).
	local pagerPosition = UI.px(436, -29)
	local buildingsPager = Pager.new({
		Parent = buildingsPage,
		Position = pagerPosition,
		AnchorPoint = Vector2.new(1, 0),
		PerPage = BUILDINGS_PER_PAGE,
		Total = #Config.Buildings,
	})
	local upgradesPager = Pager.new({
		Parent = upgradesPage,
		Position = pagerPosition,
		AnchorPoint = Vector2.new(1, 0),
		PerPage = UPGRADES_PER_PAGE,
		Total = #Config.Upgrades,
	})

	-- Buildings grid (2 columns x 3 rows per page)
	local buyBuilding = Remotes.get(Remotes.Names.BuyBuilding)
	for index, building in Config.Buildings do
		local slot = Pager.slot(index, BUILDINGS_PER_PAGE)
		local col = slot % 2
		local row = math.floor(slot / 2)
		local cardOuter, card = UI.panel({
			Name = "Card" .. building.Id,
			Size = UI.px(214, 58),
			Position = UI.px(col * 222, row * 64),
			Color = Palette.Cream,
			Parent = buildingsPage,
		})
		buildingsPager.add(cardOuter, index)

		local iconHolder = UI.frame({
			Name = "Icon",
			Size = UI.px(24, 24),
			Position = UI.px(8, 15),
			Color = Palette.ParchmentDark,
			Parent = card,
		})
		PixelArt.drawBuilding(iconHolder, building.Id)

		local nameLabel = UI.label({
			Name = "Name",
			Size = UI.px(100, 18),
			Position = UI.px(38, 6),
			Text = Strings.get("Shop.Building." .. building.Id),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		local statsLabel = UI.label({
			Name = "Stats",
			Size = UI.px(100, 16),
			Position = UI.px(38, 26),
			Text = Strings.format("Packs.PerSecond", { rate = Format.number(building.IncomePerSecond) }),
			TextColor = Palette.Bark,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})

		local buyBtn = UI.button({
			Name = "Buy",
			Size = UI.px(66, 36),
			Position = UI.px(140, 9),
			Color = Palette.Stone,
			TextColor = Palette.Cream,
			TextSize = 11,
			Text = "",
			Parent = card,
		}, function()
			buyBuilding:FireServer(building.Id)
			SoundFx.buy()
		end)
		buyBtn.TextWrapped = true

		table.insert(renderers, function(data: Types.PlayerData)
			local owned = data.Buildings[building.Id] or 0
			nameLabel.Text = `{Strings.get("Shop.Building." .. building.Id)} ({owned})`
			statsLabel.Text = Strings.format("Packs.PerSecond", { rate = Format.number(building.IncomePerSecond) })

			if not isBuildingUnlocked(data, building) then
				buyBtn.Text = Strings.get("Packs.LockedBlueprint")
				buyBtn.BackgroundColor3 = Palette.Stone
				return
			end

			local cost = Costs.building(building, owned)
			buyBtn.Text = Format.number(cost)
			buyBtn.BackgroundColor3 = if data.Currency >= cost then Palette.Moss else Palette.Stone
		end)
	end

	-- Upgrades grid (2 columns x 4 rows per page)
	local buyUpgrade = Remotes.get(Remotes.Names.BuyUpgrade)
	for index, upgrade in Config.Upgrades do
		local slot = Pager.slot(index, UPGRADES_PER_PAGE)
		local col = slot % 2
		local row = math.floor(slot / 2)
		local cardOuter, card = UI.panel({
			Name = "Upgrade" .. upgrade.Id,
			Size = UI.px(214, 44),
			Position = UI.px(col * 222, row * 48),
			Color = Palette.Cream,
			Parent = upgradesPage,
		})
		upgradesPager.add(cardOuter, index)

		UI.label({
			Name = "Name",
			Size = UI.px(136, 16),
			Position = UI.px(8, 4),
			Text = Strings.get("Shop.Upgrade." .. upgrade.Id),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Name = "Effect",
			Size = UI.px(136, 14),
			Position = UI.px(8, 22),
			Text = effectText(upgrade.Effect),
			TextColor = Palette.Bark,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})

		local buyBtn = UI.button({
			Name = "Buy",
			Size = UI.px(62, 28),
			Position = UI.px(144, 6),
			Color = Palette.Stone,
			TextColor = Palette.Cream,
			TextSize = 11,
			Text = "",
			Parent = card,
		}, function()
			if upgrade.Source == "Shop" then
				buyUpgrade:FireServer(upgrade.Id)
				SoundFx.buy()
			end
		end)

		table.insert(renderers, function(data: Types.PlayerData)
			if data.Upgrades[upgrade.Id] then
				buyBtn.Text = Strings.get("Shop.Bought")
				buyBtn.BackgroundColor3 = Palette.MossDark
			elseif upgrade.Source == "PackExclusive" then
				buyBtn.Text = Strings.get("Packs.PackExclusive")
				buyBtn.BackgroundColor3 = Palette.Rarity.Epic
			else
				buyBtn.Text = Format.number(upgrade.Cost)
				buyBtn.BackgroundColor3 = if data.Currency >= upgrade.Cost then Palette.Water else Palette.Stone
			end
		end)
	end

	StateClient.onChange(function(data: Types.PlayerData)
		for _, render in renderers do
			render(data)
		end
	end)

	return {
		SetOpen = function(open: boolean)
			gui.Enabled = open
			if open then
				UI.pop(modalOuter, 1.03, 0.14)
			end
		end,
		IsOpen = function(): boolean
			return gui.Enabled
		end,
	}
end

return Shop
