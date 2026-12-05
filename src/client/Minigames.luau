--!strict
-- Town Activities modal: Garden Plot (3x3), Trade Board, and Milestones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local PixelArt = require(script.Parent.PixelArt)
local SoundFx = require(script.Parent.SoundFx)
local StateClient = require(script.Parent.StateClient)
local UI = require(script.Parent.UI)

local Minigames = {}

export type SettlementSnapshot = {
	Frenzy: { Kind: string, Multiplier: number, RemainingSeconds: number }?,
	Garden: { [string]: { CropId: string, RemainingSeconds: number } },
	CropCosts: { [string]: number }?,
	TradeStock: { [string]: number },
	TradePrices: { [string]: number },
	TradeTrends: { [string]: number },
	Milestones: { [string]: { Progress: number, Unlocked: boolean } },
	IncomeMultiplier: number,
}

function Minigames.start(): {
	SetOpen: (open: boolean) -> (),
	IsOpen: () -> boolean,
	OnState: (cb: (SettlementSnapshot) -> ()) -> (),
}
	local gui, canvas = UI.screen("TownActivities")
	gui.Enabled = false

	local dim = UI.frame({
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Ink,
		Parent = gui,
	})
	dim.ZIndex = 0
	dim.BackgroundTransparency = 0.45

	local modalOuter, modal = UI.panel({
		Name = "TownModal",
		Size = UI.px(460, 272),
		Position = UI.px(UI.DesignWidth / 2, UI.DesignHeight / 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(modal, Palette.Parchment, Palette.ParchmentDark)

	local header = UI.frame({
		Name = "Header",
		Size = UI.px(456, 30),
		Color = Palette.MossDark,
		Parent = modal,
	})
	UI.label({
		Name = "Title",
		Size = UI.px(240, 30),
		Position = UI.px(12, 0),
		Text = Strings.get("Settlement.Title"),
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

	local gardenPage = UI.frame({
		Name = "GardenPage",
		Size = UI.px(436, 196),
		Position = UI.px(10, 64),
		Parent = modal,
	})
	gardenPage.BackgroundTransparency = 1

	local tradePage = UI.frame({
		Name = "TradePage",
		Size = UI.px(436, 196),
		Position = UI.px(10, 64),
		Parent = modal,
	})
	tradePage.BackgroundTransparency = 1
	tradePage.Visible = false

	local milestonesPage = UI.frame({
		Name = "MilestonesPage",
		Size = UI.px(436, 196),
		Position = UI.px(10, 64),
		Parent = modal,
	})
	milestonesPage.BackgroundTransparency = 1
	milestonesPage.Visible = false

	local tabButtons: { [string]: TextButton } = {}
	local function selectTab(name: "Garden" | "Trade" | "Milestones")
		gardenPage.Visible = name == "Garden"
		tradePage.Visible = name == "Trade"
		milestonesPage.Visible = name == "Milestones"
		tabButtons.Garden.BackgroundColor3 = if name == "Garden" then Palette.Moss else Palette.Stone
		tabButtons.Trade.BackgroundColor3 = if name == "Trade" then Palette.Clay else Palette.Stone
		tabButtons.Milestones.BackgroundColor3 = if name == "Milestones" then Palette.Water else Palette.Stone
	end

	tabButtons.Garden = UI.button({
		Name = "GardenTab",
		Size = UI.px(104, 24),
		Position = UI.px(10, 35),
		Color = Palette.Moss,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Settlement.TabGarden"),
		Parent = modal,
	}, function()
		selectTab("Garden")
	end)
	tabButtons.Trade = UI.button({
		Name = "TradeTab",
		Size = UI.px(104, 24),
		Position = UI.px(120, 35),
		Color = Palette.Stone,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Settlement.TabTrade"),
		Parent = modal,
	}, function()
		selectTab("Trade")
	end)
	tabButtons.Milestones = UI.button({
		Name = "MilestonesTab",
		Size = UI.px(104, 24),
		Position = UI.px(230, 35),
		Color = Palette.Stone,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Settlement.TabMilestones"),
		Parent = modal,
	}, function()
		selectTab("Milestones")
	end)

	-- Garden page: crop selector + 3x3 plot grid
	local selectedCropId = Config.Settlement.Garden.Crops[1].Id
	local cropButtons: { [string]: TextButton } = {}
	for idx, crop in Config.Settlement.Garden.Crops do
		local btn = UI.button({
			Name = "Crop_" .. crop.Id,
			Size = UI.px(140, 28),
			Position = UI.px((idx - 1) * 146, 0),
			Color = if idx == 1 then Palette.Moss else Palette.Stone,
			TextColor = Palette.Cream,
			TextSize = 10,
			Text = Strings.format("Settlement.CropInfo", {
				name = Strings.get("Settlement.Crop." .. crop.Id),
				cost = crop.Cost,
				bonus = math.floor(crop.IncomeBonus * 100),
			}),
			Parent = gardenPage,
		}, function()
			selectedCropId = crop.Id
			for id, other in cropButtons do
				other.BackgroundColor3 = if id == selectedCropId then Palette.Moss else Palette.Stone
			end
		end)
		btn.TextWrapped = true
		cropButtons[crop.Id] = btn
	end

	local gardenLockedLabel = UI.label({
		Name = "GardenLocked",
		Size = UI.px(436, 150),
		Position = UI.px(0, 38),
		Text = Strings.get("Settlement.GardenLocked"),
		TextColor = Palette.Bark,
		TextSize = 13,
		Parent = gardenPage,
	})
	gardenLockedLabel.Visible = false

	local gardenGridOuter, gardenGrid = UI.panel({
		Name = "GardenGrid",
		Size = UI.px(436, 158),
		Position = UI.px(0, 36),
		Color = Palette.Moss,
		Parent = gardenPage,
	})
	UI.shade(gardenGrid, Palette.Moss, Palette.MossDark)

	local cropGrowSeconds: { [string]: number } = {}
	for _, crop in Config.Settlement.Garden.Crops do
		cropGrowSeconds[crop.Id] = crop.GrowSeconds
	end

	local latestSnap: SettlementSnapshot? = nil
	local gardenAction = Remotes.get(Remotes.Names.GardenAction)
	local plotButtons: { [number]: TextButton } = {}
	local plotCropLayers: { [number]: Frame } = {}
	local plotStatusLabels: { [number]: TextLabel } = {}
	local plotLastStage: { [number]: number } = {}

	for slot = 1, Config.Settlement.Garden.GridSize do
		local col = (slot - 1) % 3
		local row = math.floor((slot - 1) / 3)
		local btn = UI.button({
			Name = "Plot_" .. slot,
			Size = UI.px(136, 44),
			Position = UI.px(8 + col * 142, 6 + row * 49),
			Color = Palette.Bark,
			TextColor = Palette.Cream,
			TextSize = 11,
			Text = "",
			Parent = gardenGrid,
		}, function()
			local plot = if latestSnap ~= nil then latestSnap.Garden[tostring(slot)] else nil
			if plot == nil then
				gardenAction:FireServer({ Action = "Plant", Slot = slot, CropId = selectedCropId })
				SoundFx.click()
			elseif plot.RemainingSeconds <= 0 then
				gardenAction:FireServer({ Action = "Harvest", Slot = slot })
				SoundFx.buy()
			end
		end)

		local soilHolder = UI.frame({
			Name = "Soil",
			Size = UI.px(36, 27),
			Position = UI.px(8, 6),
			Parent = btn,
		})
		soilHolder.BackgroundTransparency = 1
		PixelArt.drawSoilPlot(soilHolder)

		local cropLayer = UI.frame({
			Name = "Crop",
			Size = UI.px(36, 27),
			Position = UI.px(8, 4),
			Parent = btn,
		})
		cropLayer.BackgroundTransparency = 1
		cropLayer.ZIndex = 4

		local statusLabel = UI.label({
			Name = "Status",
			Size = UI.px(78, 36),
			Position = UI.px(48, 2),
			Text = "",
			TextColor = Palette.Cream,
			TextSize = 11,
			Parent = btn,
		})
		statusLabel.TextWrapped = true
		statusLabel.ZIndex = 5

		plotButtons[slot] = btn
		plotCropLayers[slot] = cropLayer
		plotStatusLabels[slot] = statusLabel
		plotLastStage[slot] = 0
	end

	-- Trade page
	local tradeLockedLabel = UI.label({
		Name = "TradeLocked",
		Size = UI.px(436, 180),
		Text = Strings.get("Settlement.TradeLocked"),
		TextColor = Palette.Bark,
		TextSize = 13,
		Parent = tradePage,
	})
	tradeLockedLabel.Visible = false

	local tradeList = UI.frame({
		Name = "TradeList",
		Size = UI.px(436, 196),
		Parent = tradePage,
	})
	tradeList.BackgroundTransparency = 1
	UI.label({
		Name = "TradeTimer",
		Size = UI.px(436, 16),
		Position = UI.px(0, 178),
		Text = Strings.format("Settlement.TradeTimer", { sec = Config.Settlement.Trade.TickSeconds }),
		TextColor = Palette.Bark,
		TextSize = 10,
		Parent = tradeList,
	})

	local tradeAction = Remotes.get(Remotes.Names.TradeAction)
	local tradeRenderers: { (SettlementSnapshot) -> () } = {}
	for idx, good in Config.Settlement.Trade.Goods do
		local _, rowCard = UI.panel({
			Name = "Good_" .. good.Id,
			Size = UI.px(436, 52),
			Position = UI.px(0, (idx - 1) * 58),
			Color = Palette.Cream,
			Parent = tradeList,
		})
		local nameLabel = UI.label({
			Name = "Name",
			Size = UI.px(130, 22),
			Position = UI.px(10, 4),
			Text = Strings.get("Settlement.Good." .. good.Id),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = rowCard,
		})
		local ownedLabel = UI.label({
			Name = "Owned",
			Size = UI.px(130, 16),
			Position = UI.px(10, 26),
			Text = "",
			TextColor = Palette.Bark,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = rowCard,
		})
		local buyBtn = UI.button({
			Name = "Buy",
			Size = UI.px(94, 34),
			Position = UI.px(228, 7),
			Color = Palette.Moss,
			TextColor = Palette.Cream,
			TextSize = 11,
			Text = "",
			Parent = rowCard,
		}, function()
			tradeAction:FireServer({ Action = "Buy", GoodId = good.Id })
		end)
		local sellBtn = UI.button({
			Name = "Sell",
			Size = UI.px(94, 34),
			Position = UI.px(330, 7),
			Color = Palette.Clay,
			TextColor = Palette.Cream,
			TextSize = 11,
			Text = "",
			Parent = rowCard,
		}, function()
			tradeAction:FireServer({ Action = "Sell", GoodId = good.Id })
		end)

		table.insert(tradeRenderers, function(snap: SettlementSnapshot)
			local price = snap.TradePrices[good.Id] or good.BasePrice
			local trend = snap.TradeTrends[good.Id] or 0
			local arrow = if trend > 0 then " ▲" elseif trend < 0 then " ▼" else ""
			local owned = snap.TradeStock[good.Id] or 0
			nameLabel.Text = Strings.get("Settlement.Good." .. good.Id) .. arrow
			ownedLabel.Text = Strings.format("Settlement.TradeOwned", {
				owned = owned,
				max = Config.Settlement.Trade.MaxStockPerGood,
			})
			buyBtn.Text = Strings.format("Settlement.TradeBuy", { price = Format.number(price) })
			sellBtn.Text = Strings.format("Settlement.TradeSell", { price = Format.number(price) })
			sellBtn.BackgroundColor3 = if owned > 0 then Palette.Clay else Palette.Stone
		end)
	end

	-- Milestones page
	local milestoneRenderers: { (SettlementSnapshot) -> () } = {}
	for idx, def in Config.Settlement.Milestones.List do
		local _, card = UI.panel({
			Name = "Milestone_" .. def.Id,
			Size = UI.px(436, 28),
			Position = UI.px(0, (idx - 1) * 32),
			Color = Palette.Cream,
			Parent = milestonesPage,
		})
		local titleLabel = UI.label({
			Name = "Title",
			Size = UI.px(240, 24),
			Position = UI.px(8, 0),
			Text = Strings.get("Settlement.Milestone." .. def.Id),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		local statusLabel = UI.label({
			Name = "Status",
			Size = UI.px(160, 24),
			Position = UI.px(266, 0),
			Text = "",
			TextColor = Palette.Bark,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = card,
		})
		table.insert(milestoneRenderers, function(snap: SettlementSnapshot)
			local m = snap.Milestones[def.Id]
			local progress = if m ~= nil then math.min(def.TargetCount, m.Progress) else 0
			local unlocked = m ~= nil and m.Unlocked
			card.BackgroundColor3 = if unlocked then Palette.GoldLight else Palette.Cream
			titleLabel.TextColor3 = Palette.Ink
			statusLabel.Text = if unlocked
				then `{Strings.get("Settlement.MilestoneDone")} ({Strings.format("Settlement.MilestoneReward", {
					bonus = math.floor(Config.Settlement.Milestones.BonusPerMilestone * 100),
				})})`
				else `{progress}/{def.TargetCount}`
		end)
	end

	local listeners: { (SettlementSnapshot) -> () } = {}
	Remotes.get(Remotes.Names.SettlementState).OnClientEvent:Connect(function(snap: SettlementSnapshot)
		latestSnap = snap
		if snap.CropCosts ~= nil then
			for _, crop in Config.Settlement.Garden.Crops do
				local btn = cropButtons[crop.Id]
				if btn ~= nil then
					local nextCost = snap.CropCosts[crop.Id] or crop.Cost
					btn.Text = Strings.format("Settlement.CropInfo", {
						name = Strings.get("Settlement.Crop." .. crop.Id),
						cost = Format.number(nextCost),
						bonus = math.floor(crop.IncomeBonus * 100),
					})
				end
			end
		end
		for slot = 1, Config.Settlement.Garden.GridSize do
			local btn = plotButtons[slot]
			local cropLayer = plotCropLayers[slot]
			local statusLabel = plotStatusLabels[slot]
			local plot = snap.Garden[tostring(slot)]

			if plot == nil then
				if plotLastStage[slot] ~= 0 then
					for _, child in cropLayer:GetChildren() do
						child:Destroy()
					end
					plotLastStage[slot] = 0
				end
				statusLabel.Text = ""
				btn.BackgroundColor3 = Palette.Bark
			else
				local total = cropGrowSeconds[plot.CropId] or 20
				local progress = math.clamp(1 - (plot.RemainingSeconds / total), 0, 1)
				local stage = if plot.RemainingSeconds <= 0
					then 4
					elseif progress >= 0.6 then 3
					elseif progress >= 0.25 then 2
					else 1

				if plotLastStage[slot] ~= stage then
					plotLastStage[slot] = stage
					for _, child in cropLayer:GetChildren() do
						child:Destroy()
					end
					PixelArt.drawCropStage(cropLayer, plot.CropId, stage)
					UI.pop(cropLayer, 1.22, 0.16)
				end

				if plot.RemainingSeconds <= 0 then
					statusLabel.Text = Strings.get("Settlement.GardenReady")
					btn.BackgroundColor3 = Palette.GoldDark
				else
					statusLabel.Text = Strings.format("Settlement.GardenGrowing", {
						sec = plot.RemainingSeconds,
					})
					btn.BackgroundColor3 = Palette.MossDark
				end
			end
		end
		for _, render in tradeRenderers do
			render(snap)
		end
		for _, render in milestoneRenderers do
			render(snap)
		end
		for _, cb in listeners do
			cb(snap)
		end
	end)

	StateClient.onChange(function(data: Types.PlayerData)
		local gardenUnlocked = (data.Buildings[Config.Settlement.Garden.UnlockBuildingId] or 0) > 0
		gardenGridOuter.Visible = gardenUnlocked
		gardenLockedLabel.Visible = not gardenUnlocked

		local tradeUnlocked = (data.Buildings[Config.Settlement.Trade.UnlockBuildingId] or 0) > 0
		tradeList.Visible = tradeUnlocked
		tradeLockedLabel.Visible = not tradeUnlocked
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
		OnState = function(cb: (SettlementSnapshot) -> ())
			table.insert(listeners, cb)
		end,
	}
end

return Minigames
