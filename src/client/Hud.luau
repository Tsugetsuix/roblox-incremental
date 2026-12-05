--!strict
-- Main HUD: living settlement backdrop, currency/rate bar, juicy Gather button, and bottom dock.
-- Reads Config and StateClient; fires intents over Remotes only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local PixelArt = require(script.Parent.PixelArt)
local SoundFx = require(script.Parent.SoundFx)
local StateClient = require(script.Parent.StateClient)
local UI = require(script.Parent.UI)

export type Callbacks = {
	OnToggleShop: () -> (),
	OnToggleCollection: () -> (),
}

local Hud = {}

local function getClickMultiplier(data: Types.PlayerData): number
	local mult = 1
	for _, upgrade in Config.Upgrades do
		if data.Upgrades[upgrade.Id] and upgrade.Effect.Kind == "ClickMultiplier" then
			mult *= upgrade.Effect.Value
		end
	end
	return mult * data.PrestigeMultiplier
end

local function getIncomePerSecond(data: Types.PlayerData): number
	local incomeMult = 1
	local buildingMults: { [string]: number } = {}
	for _, upgrade in Config.Upgrades do
		if data.Upgrades[upgrade.Id] then
			local effect = upgrade.Effect
			if effect.Kind == "IncomeMultiplier" then
				incomeMult *= effect.Value
			elseif effect.Kind == "BuildingMultiplier" then
				buildingMults[effect.BuildingId] = (buildingMults[effect.BuildingId] or 1) * effect.Value
			end
		end
	end

	local total = 0
	for _, building in Config.Buildings do
		local count = data.Buildings[building.Id] or 0
		if count > 0 then
			total += building.IncomePerSecond * count * (buildingMults[building.Id] or 1)
		end
	end
	for _, item in Config.Items do
		if item.Category == "Creature" and item.CreatureIncomePerSecond ~= nil and data.Collection[item.Id] then
			total += item.CreatureIncomePerSecond
		end
	end
	return total * incomeMult * data.PrestigeMultiplier
end

local function formatRate(rate: number): string
	if rate > 0 and rate < 1 then
		return string.format("%.1f", rate)
	end
	return Format.number(rate)
end

local function hasAffordableShopItem(data: Types.PlayerData): boolean
	for _, building in Config.Buildings do
		if building.Source == "Shop" then
			local owned = data.Buildings[building.Id] or 0
			if data.Currency >= Costs.building(building, owned) then
				return true
			end
		end
	end
	for _, upgrade in Config.Upgrades do
		if upgrade.Source == "Shop" and not data.Upgrades[upgrade.Id] and data.Currency >= upgrade.Cost then
			return true
		end
	end
	return false
end

local function countOwnedItems(data: Types.PlayerData): number
	local count = 0
	for _, item in Config.Items do
		if data.Collection[item.Id] then
			count += 1
		end
	end
	return count
end

local function buildLivingBackdrop(): (Frame, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = "SettlementBackdrop"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local sky = UI.frame({
		Name = "Sky",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Water,
		Parent = gui,
	})
	UI.shade(sky, Palette.Water, Palette.Parchment)

	-- Drifting pixel clouds
	for i = 1, 3 do
		local cloud = UI.frame({
			Name = "Cloud" .. i,
			Size = UDim2.fromScale(0.14, 0.05),
			Position = UDim2.fromScale((i - 1) * 0.32 + 0.08, 0.14 + (i % 2) * 0.08),
			Color = Palette.Cream,
			Parent = sky,
		})
		cloud.BackgroundTransparency = 0.25
		local tween = TweenService:Create(
			cloud,
			TweenInfo.new(18 + i * 5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
			{ Position = cloud.Position + UDim2.fromScale(0.12, 0) }
		)
		tween:Play()
	end

	UI.frame({
		Name = "Hills",
		Size = UDim2.fromScale(1, 0.28),
		Position = UDim2.fromScale(0, 0.72),
		Color = Palette.MossDark,
		Parent = sky,
	})
	local meadow = UI.frame({
		Name = "Meadow",
		Size = UDim2.fromScale(1, 0.19),
		Position = UDim2.fromScale(0, 0.81),
		Color = Palette.Moss,
		Parent = sky,
	})

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return sky, meadow
end

function Hud.start(callbacks: Callbacks)
	buildLivingBackdrop()
	local _, canvas = UI.screen("Hud")

	-- Settlement skyline on the 640x360 canvas: renders every bought building across the landscape.
	local skyline = UI.frame({
		Name = "Skyline",
		Size = UI.px(620, 60),
		Position = UI.px(UI.DesignWidth / 2, 286),
		AnchorPoint = Vector2.new(0.5, 1),
		Parent = canvas,
	})
	skyline.BackgroundTransparency = 1

	local MAX_VISIBLE_BUILDINGS = 36
	local buildingNodes: { [string]: { Frame } } = {}
	for _, building in Config.Buildings do
		buildingNodes[building.Id] = {}
	end

	local function getBuildingSlotPosition(buildingIndex: number, copyIndex: number): UDim2
		local seed = buildingIndex * 131 + copyIndex * 37
		local x = 16 + ((seed * 73) % 564)
		local y = 6 + ((seed * 29) % 28)
		return UI.px(x, y)
	end

	local frogSlot = UI.frame({
		Name = "SkylineFrog",
		Size = UI.px(32, 32),
		Position = UI.px(480, 0),
		Parent = skyline,
	})
	frogSlot.BackgroundTransparency = 1
	frogSlot.Visible = false
	PixelArt.drawItem(frogSlot, "Frog")
	task.spawn(function()
		while frogSlot.Parent ~= nil do
			if frogSlot.Visible then
				local hop = TweenService:Create(
					frogSlot,
					TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
					{ Position = UI.px(480, -8) }
				)
				hop:Play()
			end
			task.wait(2.4)
		end
	end)

	-- Top currency + rate bar (centered away from Roblox top bar)
	local currencyOuter, currencyInner = UI.panel({
		Name = "CurrencyPanel",
		Size = UI.px(248, 34),
		Position = UI.px(UI.DesignWidth / 2, 18),
		AnchorPoint = Vector2.new(0.5, 0),
		Parent = canvas,
	})
	UI.shade(currencyInner, Palette.Cream, Palette.ParchmentDark)
	PixelArt.drawCoin(currencyInner, 18, UI.px(8, 6))

	local currencyText = UI.label({
		Name = "Amount",
		Size = UI.px(136, 30),
		Position = UI.px(32, 0),
		Text = `0 {Strings.get("Common.Currency")}`,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = currencyInner,
	})

	local rateOuter = UI.frame({
		Name = "RatePill",
		Size = UI.px(72, 22),
		Position = UI.px(168, 4),
		Color = Palette.Moss,
		Parent = currencyInner,
	})
	local rateText = UI.label({
		Name = "Rate",
		Size = UDim2.fromScale(1, 1),
		Text = Strings.format("Packs.RatePerSec", { rate = "0" }),
		TextColor = Palette.Cream,
		TextSize = 11,
		Parent = rateOuter,
	})

	-- Pity & progress strip below currency bar
	local pityLabel = UI.label({
		Name = "PityLabel",
		Size = UI.px(220, 16),
		Position = UI.px(UI.DesignWidth / 2, 55),
		AnchorPoint = Vector2.new(0.5, 0),
		Text = Strings.format("Packs.PityMeter", { current = 0, max = Config.PityThreshold }),
		TextColor = Palette.Ink,
		TextSize = 11,
		Parent = canvas,
	})

	-- Centerpiece Gather button
	local clickRemote = Remotes.get(Remotes.Names.Click)
	local clickPos = UI.px(UI.DesignWidth / 2, 206)
	local currentClickValue = Config.Economy.ClickValue

	local clickButton = UI.button({
		Name = "ClickButton",
		Size = UI.px(176, 52),
		Position = clickPos,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Clay,
		TextColor = Palette.Cream,
		TextSize = 18,
		Text = `{Strings.get("Hud.ClickButton")}  +{Format.number(currentClickValue)}`,
		Parent = canvas,
	}, function()
		clickRemote:FireServer()
		SoundFx.click()
		local outer = canvas:FindFirstChild("ClickButton")
		if outer and outer:IsA("GuiObject") then
			UI.pop(outer, 1.15, 0.16)
		end
		UI.ripple(canvas, clickPos, Palette.Gold)
		UI.burst(canvas, clickPos, Palette.Gold, 8)
		UI.floatText(
			canvas,
			Strings.format("Packs.ClickPower", { amount = Format.number(currentClickValue) }),
			clickPos - UI.px(math.random(-24, 24), 28),
			Palette.Gold
		)
	end)
	UI.shade(clickButton, Palette.Cream, Palette.ParchmentDark)

	-- Bottom dock: Shop | Open Pack | Almanac
	local dockY = UI.DesignHeight - 16

	local shopButton = UI.button({
		Name = "ShopButton",
		Size = UI.px(124, 42),
		Position = UI.px(UI.DesignWidth / 2 - 96, dockY),
		AnchorPoint = Vector2.new(1, 1),
		Color = Palette.Clay,
		TextColor = Palette.Cream,
		TextSize = 15,
		Text = Strings.get("Packs.TabShop"),
		Parent = canvas,
	}, callbacks.OnToggleShop)
	UI.shade(shopButton, Palette.Cream, Palette.ParchmentDark)

	local shopBadge = UI.frame({
		Name = "AffordableDot",
		Size = UI.px(8, 8),
		Position = UI.px(108, 4),
		Color = Palette.Gold,
		Parent = shopButton,
	})
	shopBadge.Visible = false

	local openPackRemote = Remotes.get(Remotes.Names.OpenPack)
	local packButton = UI.button({
		Name = "OpenPackButton",
		Size = UI.px(172, 46),
		Position = UI.px(UI.DesignWidth / 2, dockY),
		AnchorPoint = Vector2.new(0.5, 1),
		Color = Palette.Stone,
		TextColor = Palette.Cream,
		TextSize = 14,
		Text = `{Strings.get("Packs.OpenButton")}\n{Strings.format("Packs.OpenCost", {
			cost = Format.number(Config.Packs.PackCost),
		})}`,
		Parent = canvas,
	}, function()
		openPackRemote:FireServer(Config.Packs.EarnedSourceId)
		local outer = canvas:FindFirstChild("OpenPackButton")
		if outer and outer:IsA("GuiObject") then
			UI.pop(outer, 1.07, 0.12)
		end
	end)
	UI.shade(packButton, Palette.Cream, Palette.ParchmentDark)

	local collectionButton = UI.button({
		Name = "CollectionButton",
		Size = UI.px(124, 42),
		Position = UI.px(UI.DesignWidth / 2 + 96, dockY),
		AnchorPoint = Vector2.new(0, 1),
		Color = Palette.Water,
		TextColor = Palette.Cream,
		TextSize = 13,
		Text = Strings.get("Collection.Button"),
		Parent = canvas,
	}, callbacks.OnToggleCollection)
	UI.shade(collectionButton, Palette.Cream, Palette.ParchmentDark)

	local lastCurrency = -1
	StateClient.onChange(function(data: Types.PlayerData)
		if lastCurrency >= 0 and data.Currency > lastCurrency then
			UI.pop(currencyOuter, 1.04, 0.1)
		end
		lastCurrency = data.Currency

		currencyText.Text = `{Format.number(data.Currency)} {Strings.get("Common.Currency")}`
		rateText.Text = Strings.format("Packs.RatePerSec", { rate = formatRate(getIncomePerSecond(data)) })
		pityLabel.Text = Strings.format("Packs.PityMeter", {
			current = data.PityCounter,
			max = Config.PityThreshold,
		})

		currentClickValue = Config.Economy.ClickValue * getClickMultiplier(data)
		clickButton.Text = `{Strings.get("Hud.ClickButton")}  +{Format.number(currentClickValue)}`

		local canBuyPack = data.Currency >= Config.Packs.PackCost
		packButton.BackgroundColor3 = if canBuyPack then Palette.Gold else Palette.Stone
		packButton.TextColor3 = if canBuyPack then Palette.Ink else Palette.Cream

		shopBadge.Visible = hasAffordableShopItem(data)

		local ownedItems = countOwnedItems(data)
		collectionButton.Text = `{Strings.get("Collection.Button")}\n{Strings.format("Collection.Progress", {
			owned = ownedItems,
			total = Config.CollectionSize,
		})}`

		local remainingCap = MAX_VISIBLE_BUILDINGS
		for bIndex, building in Config.Buildings do
			local owned = math.min(data.Buildings[building.Id] or 0, remainingCap)
			remainingCap -= owned
			local nodes = buildingNodes[building.Id]
			while #nodes < owned do
				local copyIndex = #nodes + 1
				local node = UI.frame({
					Name = `{building.Id}_{copyIndex}`,
					Size = UI.px(24, 24),
					Position = getBuildingSlotPosition(bIndex, copyIndex),
					Parent = skyline,
				})
				node.BackgroundTransparency = 1
				PixelArt.drawBuilding(node, building.Id)
				UI.pop(node, 1.35, 0.22)
				table.insert(nodes, node)
			end
			for idx, node in nodes do
				node.Visible = idx <= owned
			end
		end
		frogSlot.Visible = data.Collection.Frog == true
	end)
end

return Hud
