--!strict
-- Pack opening & 3-beat reveal sequence triggered by Remotes.Names.PackOpened.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local PixelArt = require(script.Parent.PixelArt)
local SoundFx = require(script.Parent.SoundFx)
local UI = require(script.Parent.UI)

local PackReveal = {}

local itemsById: { [string]: Types.Item } = {}
for _, item in Config.Items do
	itemsById[item.Id] = item
end

local function getItemBonusText(item: Types.Item): string
	if item.Category == "Creature" and item.CreatureIncomePerSecond ~= nil then
		return Strings.format("Packs.Bonus.Creature", { rate = Format.number(item.CreatureIncomePerSecond) })
	elseif item.Category == "Building" and item.BuildingId ~= nil then
		return Strings.format("Packs.Bonus.Building", {
			name = Strings.get("Shop.Building." .. item.BuildingId),
		})
	end
	return Strings.get("Packs.Bonus.Upgrade")
end

function PackReveal.start()
	local gui, canvas = UI.screen("PackReveal")
	gui.DisplayOrder = 10
	gui.Enabled = false

	local dim = UI.frame({
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Ink,
		Parent = gui,
	})
	dim.ZIndex = 0
	dim.Active = true
	dim.BackgroundTransparency = 0.35

	local centerPos = UI.px(UI.DesignWidth / 2, UI.DesignHeight / 2)

	-- Sealed pack stage
	local sealedOuter, sealedInner = UI.panel({
		Name = "SealedPack",
		Size = UI.px(120, 156),
		Position = centerPos,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(sealedInner, Palette.Cream, Palette.ParchmentDark)

	local seal = UI.frame({
		Name = "WaxSeal",
		Size = UI.px(32, 32),
		Position = UI.px(42, 54),
		Color = Palette.Ember,
		Parent = sealedInner,
	})
	UI.frame({
		Size = UI.px(16, 16),
		Position = UI.px(8, 8),
		Color = Palette.Gold,
		Parent = seal,
	})
	UI.label({
		Name = "SealedTitle",
		Size = UI.px(110, 22),
		Position = UI.px(3, 18),
		Text = Strings.get("Packs.SealedTitle"),
		TextSize = 13,
		Parent = sealedInner,
	})
	local openingLabel = UI.label({
		Name = "OpeningText",
		Size = UI.px(110, 20),
		Position = UI.px(3, 108),
		Text = Strings.format("Packs.TapToOpen", { taps = 3 }),
		TextColor = Palette.Bark,
		TextSize = 11,
		Parent = sealedInner,
	})

	-- Transparent TextButton overlay so tapping anywhere on the sealed pack advances the reveal.
	local tapPackBtn = Instance.new("TextButton")
	tapPackBtn.Name = "TapPackButton"
	tapPackBtn.Size = UDim2.fromScale(1, 1)
	tapPackBtn.BackgroundTransparency = 1
	tapPackBtn.Text = ""
	tapPackBtn.ZIndex = 10
	tapPackBtn.Parent = sealedInner

	-- Revealed card stage
	local cardOuter, cardInner = UI.panel({
		Name = "RevealedCard",
		Size = UI.px(196, 234),
		Position = centerPos,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(cardInner, Palette.Cream, Palette.ParchmentDark)

	local rarityBanner = UI.frame({
		Name = "RarityBanner",
		Size = UI.px(192, 26),
		Color = Palette.Rarity.Common,
		Parent = cardInner,
	})
	local rarityLabel = UI.label({
		Name = "RarityText",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor = Palette.Cream,
		TextSize = 13,
		Parent = rarityBanner,
	})

	local statusBadge = UI.frame({
		Name = "StatusBadge",
		Size = UI.px(132, 22),
		Position = UI.px(30, 34),
		Color = Palette.Gold,
		Parent = cardInner,
	})
	local statusLabel = UI.label({
		Name = "StatusText",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor = Palette.Ink,
		TextSize = 12,
		Parent = statusBadge,
	})

	local artFrame = UI.frame({
		Name = "ArtFrame",
		Size = UI.px(64, 64),
		Position = UI.px(64, 64),
		Color = Palette.ParchmentDark,
		Parent = cardInner,
	})
	local artContent = UI.frame({
		Name = "ArtContent",
		Size = UI.px(32, 32),
		Position = UI.px(16, 16),
		Parent = artFrame,
	})
	artContent.BackgroundTransparency = 1

	local nameLabel = UI.label({
		Name = "ItemName",
		Size = UI.px(180, 22),
		Position = UI.px(6, 134),
		Text = "",
		TextSize = 15,
		Parent = cardInner,
	})

	local categoryPill = UI.frame({
		Name = "CategoryPill",
		Size = UI.px(88, 18),
		Position = UI.px(52, 158),
		Color = Palette.Category.Creature,
		Parent = cardInner,
	})
	local categoryLabel = UI.label({
		Name = "CategoryText",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor = Palette.Cream,
		TextSize = 10,
		Parent = categoryPill,
	})

	local bonusLabel = UI.label({
		Name = "BonusText",
		Size = UI.px(180, 18),
		Position = UI.px(6, 178),
		Text = "",
		TextColor = Palette.Bark,
		TextSize = 11,
		Parent = cardInner,
	})

	local activeSequenceId = 0
	local tapsRemaining = 0
	local revealCallback: (() -> ())? = nil
	local isRevealing = false
	local pendingResults: { Types.PackResult } = {}
	local startReveal: (result: Types.PackResult) -> ()

	UI.button({
		Name = "ClaimButton",
		Size = UI.px(120, 28),
		Position = UI.px(36, 198),
		Color = Palette.Moss,
		TextColor = Palette.Cream,
		TextSize = 13,
		Text = Strings.get("Packs.Claim"),
		Parent = cardInner,
	}, function()
		if #pendingResults > 0 then
			local nextResult = table.remove(pendingResults, 1) :: Types.PackResult
			startReveal(nextResult)
		else
			isRevealing = false
			gui.Enabled = false
		end
	end)

	tapPackBtn.Activated:Connect(function()
		if tapsRemaining <= 0 or revealCallback == nil then
			return
		end
		tapsRemaining -= 1
		local step = 3 - tapsRemaining
		SoundFx.packTick(step * 2)
		UI.pop(sealedOuter, 1.06 + step * 0.04, 0.12)
		sealedOuter.Rotation = if step % 2 == 0 then -8 - step * 2 else 8 + step * 2
		if tapsRemaining > 0 then
			openingLabel.Text = Strings.format("Packs.TapToOpen", { taps = tapsRemaining })
		else
			local cb = revealCallback
			revealCallback = nil
			if cb ~= nil then
				cb()
			end
		end
	end)

	startReveal = function(result: Types.PackResult)
		local item = itemsById[result.ItemId]
		if item == nil then
			isRevealing = false
			gui.Enabled = false
			return
		end

		isRevealing = true
		activeSequenceId += 1
		local seqId = activeSequenceId
		local rarityColor = Palette.Rarity[item.Rarity] or Palette.Rarity.Common

		gui.Enabled = true
		sealedOuter.Visible = true
		sealedOuter.BackgroundColor3 = Palette.Ink
		cardOuter.Visible = false
		sealedOuter.Position = centerPos - UI.px(0, 30)
		sealedOuter.Rotation = 0
		tapsRemaining = 3
		openingLabel.Text = Strings.format("Packs.TapToOpen", { taps = tapsRemaining })

		local dropTween = TweenService:Create(
			sealedOuter,
			TweenInfo.new(0.2, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
			{ Position = centerPos }
		)
		dropTween:Play()

		revealCallback = function()
			if activeSequenceId ~= seqId then
				return
			end
			sealedOuter.Rotation = 0
			sealedOuter.BackgroundColor3 = rarityColor

			-- Beat 2: confetti burst + reveal card
			SoundFx.packReveal(item.Rarity)
			UI.burst(canvas, centerPos, rarityColor, 18)
			sealedOuter.Visible = false

			for _, child in artContent:GetChildren() do
				child:Destroy()
			end
			PixelArt.drawItem(artContent, item.Id)

			rarityBanner.BackgroundColor3 = rarityColor
			rarityLabel.Text = Strings.get("Packs.Rarity." .. item.Rarity)
			nameLabel.Text = Strings.get("Packs.Item." .. item.Id)
			categoryPill.BackgroundColor3 = Palette.Category[item.Category] or Palette.Clay
			categoryLabel.Text = Strings.get("Packs.Category." .. item.Category)
			bonusLabel.Text = getItemBonusText(item)

			-- Beat 3: New vs Duplicate celebration
			if result.Duplicate then
				statusBadge.BackgroundColor3 = Palette.Stone
				statusLabel.TextColor3 = Palette.Cream
				statusLabel.Text = Strings.format("Packs.DuplicateCoins", {
					amount = Format.number(result.CurrencyAwarded),
				})
				UI.burst(canvas, centerPos - UI.px(0, 40), Palette.Gold, 10)
			else
				statusBadge.BackgroundColor3 = Palette.Gold
				statusLabel.TextColor3 = Palette.Ink
				statusLabel.Text = Strings.get("Packs.NewDiscovery")
			end

			cardOuter.Visible = true
			UI.pop(cardOuter, 1.12, 0.2)
		end
	end

	Remotes.get(Remotes.Names.PackOpened).OnClientEvent:Connect(function(result: Types.PackResult)
		if itemsById[result.ItemId] == nil then
			return
		end
		if isRevealing then
			table.insert(pendingResults, result)
			return
		end
		startReveal(result)
	end)
end

return PackReveal
