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
	OnToggleTown: (() -> ())?,
	OnSettlementState: ((cb: (any) -> ()) -> ())?,
}

local Hud = {}

local function getClickMultiplier(data: Types.PlayerData): number
	local mult = 1
	for _, upgrade in Config.Upgrades do
		if data.Upgrades[upgrade.Id] and upgrade.Effect.Kind == "ClickMultiplier" then
			mult *= upgrade.Effect.Value
		end
	end
	return mult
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
	return total * incomeMult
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

local function buildLivingBackdrop(): (Frame, Frame, BoolValue)
	local gui = Instance.new("ScreenGui")
	gui.Name = "SettlementBackdrop"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local sky = UI.frame({
		Name = "Sky",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.SkyTop,
		Parent = gui,
	})
	UI.shade(sky, Palette.SkyTop, Palette.SkyHorizon)

	-- Pixel sun & moon for the rising/setting day-night arc
	local sun = UI.frame({
		Name = "Sun",
		Size = UI.px(72, 72),
		Position = UDim2.fromScale(0.1, 0.65),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = sky,
	})
	sun.BackgroundTransparency = 1
	PixelArt.drawSun(sun)

	local moon = UI.frame({
		Name = "Moon",
		Size = UI.px(72, 54),
		Position = UDim2.fromScale(0.1, 0.65),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = sky,
	})
	moon.BackgroundTransparency = 1
	moon.Visible = false
	PixelArt.drawMoon(moon)

	-- Drifting multi-block pixel clouds (kept below the top HUD bar)
	for i = 1, 3 do
		local cloud = UI.frame({
			Name = "Cloud" .. i,
			Size = UDim2.fromScale(0.14, 0.06),
			Position = UDim2.fromScale((i - 1) * 0.32 + 0.06, 0.24 + (i % 2) * 0.08),
			Parent = sky,
		})
		cloud.BackgroundTransparency = 1
		PixelArt.drawCloud(cloud)
		local tween = TweenService:Create(
			cloud,
			TweenInfo.new(20 + i * 5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
			{ Position = cloud.Position + UDim2.fromScale(0.12, 0) }
		)
		tween:Play()
	end

	UI.frame({
		Name = "HillsBack",
		Size = UDim2.fromScale(1, 0.30),
		Position = UDim2.fromScale(0, 0.70),
		Color = Palette.LeafDark,
		Parent = sky,
	})
	UI.frame({
		Name = "Hills",
		Size = UDim2.fromScale(1, 0.26),
		Position = UDim2.fromScale(0, 0.74),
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
	UI.shade(meadow, Palette.Moss, Palette.MossDark)

	-- Day/Night cycle tint synced with Sun & Moon rise/set arc
	local nightOverlay = UI.frame({
		Name = "NightOverlay",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Ink,
		Parent = sky,
	})
	nightOverlay.BackgroundTransparency = 1
	nightOverlay.ZIndex = 2
	local isNightValue = Instance.new("BoolValue")
	isNightValue.Name = "IsNight"
	isNightValue.Value = false
	isNightValue.Parent = gui

	task.spawn(function()
		local startClock = os.clock()
		local cycle = Config.Economy.DayNightCycleSeconds
		while sky.Parent ~= nil do
			local phase = ((os.clock() - startClock) % cycle) / cycle
			local isDay = phase < 0.5
			isNightValue.Value = not isDay
			local arcT = if isDay then phase * 2 else (phase - 0.5) * 2
			local xScale = 0.08 + arcT * 0.84
			local yScale = 0.68 - math.sin(arcT * math.pi) * 0.56

			sun.Visible = isDay
			moon.Visible = not isDay
			if isDay then
				sun.Position = UDim2.fromScale(xScale, yScale)
				nightOverlay.BackgroundTransparency = 0.86 + math.sin(arcT * math.pi) * 0.14
			else
				moon.Position = UDim2.fromScale(xScale, yScale)
				nightOverlay.BackgroundTransparency = 0.86 - math.sin(arcT * math.pi) * 0.44
			end
			task.wait(0.05)
		end
	end)

	-- Dynamic weather: periodic pixel rain shower
	local rainLayer = UI.frame({
		Name = "RainLayer",
		Size = UDim2.fromScale(1, 1),
		Parent = sky,
	})
	rainLayer.BackgroundTransparency = 1
	rainLayer.ZIndex = 3
	task.spawn(function()
		local raining = false
		while sky.Parent ~= nil do
			task.wait(Config.Economy.WeatherChangeSeconds)
			raining = not raining
			if raining then
				for _ = 1, 14 do
					if sky.Parent == nil or not raining then
						break
					end
					local drop = UI.frame({
						Name = "RainDrop",
						Size = UI.px(2, 10),
						Position = UDim2.fromScale(math.random(), -0.05),
						Color = Palette.SkyHorizon,
						Parent = rainLayer,
					})
					drop.BackgroundTransparency = 0.35
					local fall = TweenService:Create(
						drop,
						TweenInfo.new(0.65, Enum.EasingStyle.Linear),
						{ Position = drop.Position + UDim2.fromScale(-0.04, 0.9) }
					)
					fall:Play()
					fall.Completed:Connect(function()
						drop:Destroy()
					end)
					task.wait(0.18)
				end
			end
		end
	end)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return sky, meadow, isNightValue
end

function Hud.start(callbacks: Callbacks)
	local _, _, isNightValue = buildLivingBackdrop()
	local _, canvas = UI.screen("Hud")

	-- Settlement skyline on the 640x360 canvas: renders every bought building across the landscape.
	local skyline = UI.frame({
		Name = "Skyline",
		Size = UI.px(620, 60),
		Position = UI.px(UI.DesignWidth / 2, 294),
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

	-- Pixel trees along the meadow horizon
	for _, treeX in { 32, 92, 524, 586 } do
		local tree = UI.frame({
			Name = "Tree_" .. treeX,
			Size = UI.px(20, 24),
			Position = UI.px(treeX, 16),
			Parent = skyline,
		})
		tree.BackgroundTransparency = 1
		PixelArt.drawTree(tree)
	end

	-- Starting campfire so the settlement feels alive from 0 coins
	local campfire = UI.frame({
		Name = "Campfire",
		Size = UI.px(28, 20),
		Position = UI.px(150, 28),
		Parent = skyline,
	})
	campfire.BackgroundTransparency = 1
	PixelArt.drawCampfire(campfire)
	task.spawn(function()
		while campfire.Parent ~= nil do
			UI.pop(campfire, 1.06, 0.5)
			task.wait(0.7)
		end
	end)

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

	local frenzyLabel = UI.label({
		Name = "FrenzyLabel",
		Size = UI.px(260, 18),
		Position = UI.px(UI.DesignWidth / 2, 72),
		AnchorPoint = Vector2.new(0.5, 0),
		Text = "",
		TextColor = Palette.GoldLight,
		TextSize = 12,
		Parent = canvas,
	})
	frenzyLabel.Visible = false

	if callbacks.OnToggleTown ~= nil then
		local townButton = UI.button({
			Name = "TownButton",
			Size = UI.px(88, 30),
			Position = UI.px(UI.DesignWidth - 16, 18),
			AnchorPoint = Vector2.new(1, 0),
			Color = Palette.MossDark,
			TextColor = Palette.Cream,
			TextSize = 13,
			Text = Strings.get("Settlement.Button"),
			Parent = canvas,
		}, callbacks.OnToggleTown)
		UI.shade(townButton, Palette.Cream, Palette.ParchmentDark)
	end

	if callbacks.OnSettlementState ~= nil then
		callbacks.OnSettlementState(function(snap: any)
			if snap.Frenzy ~= nil then
				local key = if snap.Frenzy.Kind == "Harvest" then "Settlement.FrenzyHarvest" else "Settlement.FrenzyClick"
				frenzyLabel.Text = Strings.format(key, {
					mult = snap.Frenzy.Multiplier,
					sec = snap.Frenzy.RemainingSeconds,
				})
				frenzyLabel.Visible = true
			else
				frenzyLabel.Visible = false
			end
		end)
	end

	-- Centerpiece Gather chest + combo badge
	local clickRemote = Remotes.get(Remotes.Names.Click)
	local clickPos = UI.px(UI.DesignWidth / 2, 206)
	local currencyTargetPos = UI.px(UI.DesignWidth / 2 - 90, 34)
	local currentClickValue = Config.Economy.ClickValue

	local comboBadge = UI.label({
		Name = "ComboBadge",
		Size = UI.px(140, 18),
		Position = clickPos - UI.px(0, 44),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = "",
		TextColor = Palette.GoldLight,
		TextSize = 13,
		Parent = canvas,
	})
	comboBadge.Visible = false

	local lastClickClock = 0
	local localComboStreak = 0

	local clickButton = UI.button({
		Name = "ClickButton",
		Size = UI.px(196, 56),
		Position = clickPos,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Clay,
		TextColor = Palette.Cream,
		TextSize = 17,
		Text = "",
		Parent = canvas,
	}, function()
		local now = os.clock()
		if now - lastClickClock <= Config.Economy.ClickComboWindowSeconds then
			localComboStreak += 1
		else
			localComboStreak = 0
		end
		lastClickClock = now

		local comboMult = math.min(
			Config.Economy.ClickComboMaxMultiplier,
			1 + localComboStreak * Config.Economy.ClickComboStep
		)
		if comboMult > 1 then
			comboBadge.Visible = true
			comboBadge.Text = Strings.format("Hud.ComboBadge", { mult = string.format("%.1f", comboMult) })
			UI.pop(comboBadge, 1.12, 0.12)
		else
			comboBadge.Visible = false
		end

		clickRemote:FireServer()
		SoundFx.click()
		local outer = canvas:FindFirstChild("ClickButton")
		if outer and outer:IsA("GuiObject") then
			UI.pop(outer, 1.12, 0.14)
		end
		UI.ripple(canvas, clickPos, Palette.Gold)
		UI.burst(canvas, clickPos, Palette.GoldLight, 8)
		UI.flyCoin(canvas, clickPos, currencyTargetPos, Palette.Gold)
		UI.flyCoin(canvas, clickPos, currencyTargetPos, Palette.GoldLight)
		local displayGain = math.max(1, math.floor(currentClickValue * comboMult + 0.5))
		UI.floatText(
			canvas,
			Strings.format("Packs.ClickPower", { amount = Format.number(displayGain) }),
			clickPos - UI.px(math.random(-24, 24), 32),
			Palette.GoldLight
		)
	end)
	UI.shade(clickButton, Palette.ClayLight, Palette.Clay)

	local clickLabel = UI.label({
		Name = "GatherLabel",
		Size = UI.px(136, 52),
		Position = UI.px(50, 0),
		Text = Strings.format("Hud.ClickButton", { amount = Format.number(currentClickValue) }),
		TextColor = Palette.Cream,
		TextSize = 17,
		Parent = clickButton,
	})
	clickLabel.ZIndex = 3

	local chestIcon = UI.frame({
		Name = "ChestIcon",
		Size = UI.px(32, 28),
		Position = UI.px(12, 12),
		Parent = clickButton,
	})
	chestIcon.BackgroundTransparency = 1
	PixelArt.drawChest(chestIcon, 2)

	task.spawn(function()
		while comboBadge.Parent ~= nil do
			if comboBadge.Visible and os.clock() - lastClickClock > Config.Economy.ClickComboWindowSeconds then
				comboBadge.Visible = false
				localComboStreak = 0
			end
			task.wait(0.15)
		end
	end)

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

	local MAX_EXTRA_VILLAGERS = 10
	local extraVillagers: { Frame } = {}
	for i = 1, MAX_EXTRA_VILLAGERS do
		local v = UI.frame({
			Name = "Villager_" .. i,
			Size = UI.px(12, 10),
			Position = UI.px(60 + ((i * 53) % 520), 274 + (i % 3) * 4),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Parent = canvas,
		})
		v.BackgroundTransparency = 1
		v.ZIndex = 11
		v.Visible = false
		PixelArt.drawVillager(v)
		local patrol = TweenService:Create(
			v,
			TweenInfo.new(4 + (i % 4), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = v.Position + UI.px(if i % 2 == 0 then 36 else -36, 0) }
		)
		patrol:Play()
		table.insert(extraVillagers, v)
	end

	local houseLightNodes: { Frame } = {}
	local desiredExtraVillagers = 0
	local lastCurrency = -1
	local wasPackAffordable = false
	local gossipTier = "Low"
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
		clickLabel.Text = Strings.format("Hud.ClickButton", { amount = Format.number(currentClickValue) })

		local canBuyPack = data.Currency >= Config.Packs.PackCost
		packButton.BackgroundColor3 = if canBuyPack then Palette.Gold else Palette.Stone
		packButton.TextColor3 = if canBuyPack then Palette.Ink else Palette.Cream
		if canBuyPack and not wasPackAffordable then
			local packOuter = canvas:FindFirstChild("OpenPackButton")
			if packOuter and packOuter:IsA("GuiObject") then
				UI.pop(packOuter, 1.12, 0.2)
			end
		end
		wasPackAffordable = canBuyPack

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
				if building.Id ~= "Guard" then
					local winLight = UI.frame({
						Name = "NightLight",
						Size = UI.px(4, 4),
						Position = UI.px(6, 14),
						Color = Palette.FlameCore,
						Parent = node,
					})
					winLight.ZIndex = 6
					winLight.Visible = isNightValue.Value
					table.insert(houseLightNodes, winLight)
				end
				UI.pop(node, 1.35, 0.22)
				table.insert(nodes, node)
			end
			for idx, node in nodes do
				node.Visible = idx <= owned
			end
		end
		frogSlot.Visible = data.Collection.Frog == true
		local totalBuildings = 0
		for _, count in data.Buildings do
			totalBuildings += count
		end
		if totalBuildings >= 9 then
			gossipTier = "High"
		elseif totalBuildings >= 3 then
			gossipTier = "Mid"
		else
			gossipTier = "Low"
		end

		desiredExtraVillagers = math.min(MAX_EXTRA_VILLAGERS, math.floor(totalBuildings / 2))
		for idx, v in extraVillagers do
			v.Visible = (not isNightValue.Value) and (idx <= desiredExtraVillagers)
		end
	end)

	local function applyDayNightState(isNight: boolean)
		for _, light in houseLightNodes do
			light.Visible = isNight
		end
		villagerBtn.Visible = not isNight
		for idx, v in extraVillagers do
			v.Visible = (not isNight) and (idx <= desiredExtraVillagers)
		end
	end
	isNightValue.Changed:Connect(applyDayNightState)

	-- Villager NPC sharing dynamic town gossip & reviews based on settlement growth
	local villagerBtn = Instance.new("TextButton")
	villagerBtn.Name = "TownVillager"
	villagerBtn.Size = UI.px(12, 10)
	villagerBtn.Position = UI.px(240, 276)
	villagerBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	villagerBtn.BackgroundTransparency = 1
	villagerBtn.Text = ""
	villagerBtn.ZIndex = 12
	villagerBtn.Parent = canvas
	PixelArt.drawVillager(villagerBtn)

	local gossipBubble = UI.label({
		Name = "GossipBubble",
		Size = UI.px(200, 18),
		Position = UI.px(6, -12),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = Strings.get("Hud.GossipLow1"),
		TextColor = Palette.Ember,
		TextSize = 10,
		Parent = villagerBtn,
	})
	gossipBubble.ZIndex = 13

	local gossipIndex = 1
	local function refreshGossip()
		gossipIndex = (gossipIndex % 3) + 1
		gossipBubble.Text = Strings.get(`Hud.Gossip{gossipTier}{gossipIndex}`)
		gossipBubble.TextColor3 = if gossipTier == "High"
			then Palette.GoldLight
			elseif gossipTier == "Mid" then Palette.Cream
			else Palette.Ember
		UI.pop(villagerBtn, 1.15, 0.14)
	end
	villagerBtn.Activated:Connect(refreshGossip)
	task.spawn(function()
		while villagerBtn.Parent ~= nil do
			task.wait(8)
			refreshGossip()
		end
	end)

	-- Chimney / campfire smoke puffs rising gently from the settlement
	task.spawn(function()
		while skyline.Parent ~= nil do
			local puff = UI.frame({
				Name = "SmokePuff",
				Size = UI.px(5, 5),
				Position = UI.px(158 + math.random(-3, 3), 24),
				Color = Palette.Cream,
				Parent = skyline,
			})
			puff.BackgroundTransparency = 0.45
			local rise = TweenService:Create(
				puff,
				TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Position = puff.Position - UI.px(math.random(-6, 6), 28), BackgroundTransparency = 1 }
			)
			rise:Play()
			rise.Completed:Connect(function()
				puff:Destroy()
			end)
			task.wait(0.85)
		end
	end)

	-- Random world events: clickable birds, wandering merchant, tornadoes, and unknown force raids
	local claimWorldEvent = Remotes.get(Remotes.Names.ClaimWorldEvent)
	local activeEventNodes: { [string]: GuiObject } = {}

	Remotes.get(Remotes.Names.WorldEventSpawned).OnClientEvent:Connect(function(payload: {
		Id: string,
		Kind: string,
		Duration: number,
		ClicksRequired: number?,
		GuardBlocked: boolean?,
	})
		local id = payload.Id
		local kind = payload.Kind
		local duration = payload.Duration
		local clicksLeft = payload.ClicksRequired or 1
		local guardBlocked = payload.GuardBlocked == true

		local fromLeft = math.random() < 0.5
		local flipX = not fromLeft
		local startX = if fromLeft then -48 else UI.DesignWidth + 48
		local endX = if fromLeft then UI.DesignWidth + 48 else -48
		local yPos = if kind == "Bird"
			then math.random(84, 142)
			elseif kind == "Tornado" then 248
			else 296

		local eventBtn = Instance.new("TextButton")
		eventBtn.Name = "WorldEvent_" .. id
		eventBtn.Size = if kind == "Bird"
			then UI.px(32, 22)
			elseif kind == "Merchant" then UI.px(84, 34)
			elseif kind == "Tornado" then UI.px(72, 72)
			else UI.px(32, 34)
		eventBtn.Position = UI.px(startX, yPos)
		eventBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		eventBtn.BackgroundTransparency = 1
		eventBtn.Text = ""
		eventBtn.ZIndex = 16
		eventBtn.Parent = canvas
		activeEventNodes[id] = eventBtn

		if kind == "Bird" then
			local wingUp = UI.frame({ Name = "WingUp", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			wingUp.BackgroundTransparency = 1
			PixelArt.drawBird(wingUp, 1, flipX)

			local wingDown = UI.frame({ Name = "WingDown", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			wingDown.BackgroundTransparency = 1
			wingDown.Visible = false
			PixelArt.drawBird(wingDown, 2, flipX)

			task.spawn(function()
				local up = true
				while eventBtn.Parent ~= nil do
					up = not up
					wingUp.Visible = up
					wingDown.Visible = not up
					task.wait(0.16)
				end
			end)
		elseif kind == "Merchant" then
			local merchantX = if flipX then 56 else 0
			local carriageX = if flipX then 0 else 30

			local step1 = UI.frame({ Name = "Step1", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			step1.BackgroundTransparency = 1
			local m1 = UI.frame({ Name = "M1", Size = UI.px(28, 26), Position = UI.px(merchantX, 0), Parent = step1 })
			m1.BackgroundTransparency = 1
			PixelArt.drawMerchant(m1, 1, flipX)
			local carriage1 = UI.frame({ Name = "Carriage1", Size = UI.px(52, 20), Position = UI.px(carriageX, 8), Parent = step1 })
			carriage1.BackgroundTransparency = 1
			PixelArt.drawCarriage(carriage1, 1, flipX)

			local step2 = UI.frame({ Name = "Step2", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			step2.BackgroundTransparency = 1
			step2.Visible = false
			local m2 = UI.frame({ Name = "M2", Size = UI.px(28, 26), Position = UI.px(merchantX, 0), Parent = step2 })
			m2.BackgroundTransparency = 1
			PixelArt.drawMerchant(m2, 2, flipX)
			local carriage2 = UI.frame({ Name = "Carriage2", Size = UI.px(52, 20), Position = UI.px(carriageX, 8), Parent = step2 })
			carriage2.BackgroundTransparency = 1
			PixelArt.drawCarriage(carriage2, 2, flipX)

			task.spawn(function()
				local first = true
				while eventBtn.Parent ~= nil do
					first = not first
					step1.Visible = first
					step2.Visible = not first
					task.wait(0.2)
				end
			end)

			UI.label({
				Name = "Tag",
				Size = UI.px(80, 14),
				Position = UI.px(42, -10),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Text = Strings.get("Hud.MerchantTag"),
				TextColor = Palette.GoldLight,
				TextSize = 10,
				Parent = eventBtn,
			})
		elseif kind == "Tornado" then
			local swirl1 = UI.frame({ Name = "Swirl1", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			swirl1.BackgroundTransparency = 1
			PixelArt.drawTornado(swirl1, 1)

			local swirl2 = UI.frame({ Name = "Swirl2", Size = UDim2.fromScale(1, 1), Parent = eventBtn })
			swirl2.BackgroundTransparency = 1
			swirl2.Visible = false
			PixelArt.drawTornado(swirl2, 2)

			task.spawn(function()
				local first = true
				while eventBtn.Parent ~= nil do
					first = not first
					swirl1.Visible = first
					swirl2.Visible = not first
					eventBtn.Rotation = if first then -3 else 3
					task.wait(0.09)
				end
			end)
		else
			PixelArt.drawRaider(eventBtn)
		end

		local warnLabel: TextLabel? = nil
		if kind == "Tornado" or kind == "Raid" then
			local text = if kind == "Tornado"
				then Strings.format("Hud.TornadoWarning", { left = clicksLeft })
				elseif guardBlocked then Strings.get("Hud.RaidGuarded")
				else Strings.format("Hud.RaidWarning", { left = clicksLeft })
			warnLabel = UI.label({
				Name = "WarnTag",
				Size = UI.px(220, 16),
				Position = UI.px(if kind == "Tornado" then 36 else 16, -14),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Text = text,
				TextColor = if guardBlocked then Palette.GoldLight else Palette.Ember,
				TextSize = 11,
				Parent = eventBtn,
			})
		end

		local moveTween = TweenService:Create(
			eventBtn,
			TweenInfo.new(duration, Enum.EasingStyle.Linear),
			{ Position = UI.px(endX, yPos) }
		)
		moveTween:Play()
		moveTween.Completed:Connect(function()
			if activeEventNodes[id] == eventBtn then
				activeEventNodes[id] = nil
				eventBtn:Destroy()
			end
		end)

		eventBtn.Activated:Connect(function()
			if guardBlocked then
				return
			end
			claimWorldEvent:FireServer(id)
			SoundFx.click()
			clicksLeft -= 1
			UI.pop(eventBtn, 1.2, 0.12)
			if clicksLeft > 0 and warnLabel ~= nil then
				warnLabel.Text = if kind == "Tornado"
					then Strings.format("Hud.TornadoWarning", { left = clicksLeft })
					else Strings.format("Hud.RaidWarning", { left = clicksLeft })
			elseif clicksLeft <= 0 then
				activeEventNodes[id] = nil
				eventBtn:Destroy()
			end
		end)
	end)

	Remotes.get(Remotes.Names.WorldEventClaimed).OnClientEvent:Connect(function(payload: {
		Id: string,
		Kind: string,
		Amount: number,
		DestroyedBuildingId: string?,
	})
		local node = activeEventNodes[payload.Id]
		local origin = if node ~= nil then node.Position else clickPos - UI.px(0, 40)
		if node ~= nil then
			activeEventNodes[payload.Id] = nil
			node:Destroy()
		end

		if payload.DestroyedBuildingId ~= nil then
			local bName = Strings.get("Shop.Building." .. payload.DestroyedBuildingId)
			local key = if payload.Kind == "Tornado" then "Hud.TornadoHit" else "Hud.RaidHit"
			UI.burst(canvas, origin, Palette.Ember, 12)
			UI.floatText(canvas, Strings.format(key, { building = bName }), origin, Palette.Ember)
			return
		end

		if payload.Amount > 0 then
			SoundFx.buy()
			UI.burst(canvas, origin, Palette.GoldLight, 14)
			for _ = 1, 4 do
				UI.flyCoin(canvas, origin, currencyTargetPos, Palette.Gold)
			end
			local msg = if payload.Kind == "Tornado"
				then Strings.format("Hud.TornadoBlocked", { amount = Format.number(payload.Amount) })
				elseif payload.Kind == "Raid" then Strings.format("Hud.RaidRepelled", { amount = Format.number(payload.Amount) })
				else Strings.format("Hud.EventReward", { amount = Format.number(payload.Amount) })
			UI.floatText(canvas, msg, origin, Palette.GoldLight)
		end
	end)
end

return Hud
