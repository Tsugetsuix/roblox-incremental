--!strict
-- Collection Almanac modal: shows all Config.Items, silhouettes for missing entries, and completion banner.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local Pager = require(script.Parent.Pager)
local PixelArt = require(script.Parent.PixelArt)
local StateClient = require(script.Parent.StateClient)
local UI = require(script.Parent.UI)

local Collection = {}

local CARDS_PER_PAGE = 3 -- one row of 3 cards fits the almanac

local function bonusText(item: Types.Item): string
	if item.Category == "Creature" and item.CreatureIncomePerSecond ~= nil then
		return Strings.format("Packs.Bonus.Creature", { rate = Format.number(item.CreatureIncomePerSecond) })
	elseif item.Category == "Building" and item.BuildingId ~= nil then
		return Strings.format("Packs.Bonus.Building", {
			name = Strings.get("Shop.Building." .. item.BuildingId),
		})
	end
	return Strings.get("Packs.Bonus.Upgrade")
end

function Collection.start(): { SetOpen: (open: boolean) -> (), IsOpen: () -> boolean }
	local gui, canvas = UI.screen("Collection")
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
		Name = "CollectionModal",
		Size = UI.px(460, 248),
		Position = UI.px(UI.DesignWidth / 2, UI.DesignHeight / 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(modal, Palette.Parchment, Palette.ParchmentDark)

	local header = UI.frame({
		Name = "Header",
		Size = UI.px(456, 30),
		Color = Palette.Water,
		Parent = modal,
	})
	UI.label({
		Name = "Title",
		Size = UI.px(230, 30),
		Position = UI.px(12, 0),
		Text = Strings.get("Collection.Title"),
		TextColor = Palette.Cream,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	local progressLabel = UI.label({
		Name = "Progress",
		Size = UI.px(160, 30),
		Position = UI.px(254, 0),
		Text = Strings.format("Collection.Progress", { owned = 0, total = Config.CollectionSize }),
		TextColor = Palette.Cream,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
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

	-- Progress bar
	local barBg = UI.frame({
		Name = "ProgressBarBg",
		Size = UI.px(436, 10),
		Position = UI.px(10, 38),
		Color = Palette.ParchmentDark,
		Parent = modal,
	})
	local barFill = UI.frame({
		Name = "ProgressBarFill",
		Size = UI.px(0, 10),
		Color = Palette.Moss,
		Parent = barBg,
	})

	-- The banner shares its row with the page controls on the right.
	local completeBanner = UI.label({
		Name = "CompleteBanner",
		Size = UI.px(436 - Pager.Width - 8, 18),
		Position = UI.px(10, 52),
		Text = Strings.get("Collection.CompleteBanner"),
		TextColor = Palette.MossDark,
		TextSize = 13,
		Parent = modal,
	})
	completeBanner.Visible = false

	local grid = UI.frame({
		Name = "Grid",
		Size = UI.px(436, 166),
		Position = UI.px(10, 72),
		Parent = modal,
	})
	grid.BackgroundTransparency = 1

	local renderers: { (data: Types.PlayerData) -> () } = {}

	local pager = Pager.new({
		Parent = modal,
		Position = UI.px(446, 50),
		AnchorPoint = Vector2.new(1, 0),
		PerPage = CARDS_PER_PAGE,
		Total = #Config.Items,
	})

	for index, item in Config.Items do
		local slot = Pager.slot(index, CARDS_PER_PAGE)
		local col = slot % 3
		local row = math.floor(slot / 3)
		local cardOuter, cardInner = UI.panel({
			Name = "Item" .. item.Id,
			Size = UI.px(140, 158),
			Position = UI.px(col * 148, row * 164),
			Color = Palette.Cream,
			Parent = grid,
		})
		pager.add(cardOuter, index)

		local ribbon = UI.frame({
			Name = "RarityRibbon",
			Size = UI.px(136, 20),
			Color = Palette.Stone,
			Parent = cardInner,
		})
		local rarityText = UI.label({
			Name = "RarityText",
			Size = UDim2.fromScale(1, 1),
			Text = Strings.get("Packs.Rarity." .. item.Rarity),
			TextColor = Palette.Cream,
			TextSize = 11,
			Parent = ribbon,
		})

		local artBox = UI.frame({
			Name = "ArtBox",
			Size = UI.px(48, 48),
			Position = UI.px(44, 28),
			Color = Palette.ParchmentDark,
			Parent = cardInner,
		})
		local artHolder = UI.frame({
			Name = "Art",
			Size = UI.px(32, 32),
			Position = UI.px(8, 8),
			Parent = artBox,
		})
		artHolder.BackgroundTransparency = 1
		PixelArt.drawItem(artHolder, item.Id)

		local unknownMark = UI.label({
			Name = "UnknownMark",
			Size = UDim2.fromScale(1, 1),
			Text = Strings.get("Collection.Unknown"),
			TextColor = Palette.Cream,
			TextSize = 20,
			Parent = artBox,
		})

		local nameLabel = UI.label({
			Name = "ItemName",
			Size = UI.px(128, 20),
			Position = UI.px(4, 84),
			Text = Strings.get("Collection.Unknown"),
			TextSize = 13,
			Parent = cardInner,
		})

		local detailLabel = UI.label({
			Name = "Detail",
			Size = UI.px(128, 32),
			Position = UI.px(4, 108),
			Text = Strings.get("Collection.UnknownHint"),
			TextColor = Palette.Bark,
			TextSize = 10,
			Parent = cardInner,
		})
		detailLabel.TextWrapped = true

		table.insert(renderers, function(data: Types.PlayerData)
			local owned = data.Collection[item.Id] == true
			if owned then
				cardOuter.BackgroundColor3 = Palette.Rarity[item.Rarity] or Palette.Ink
				ribbon.BackgroundColor3 = Palette.Rarity[item.Rarity] or Palette.Stone
				rarityText.Text = Strings.get("Packs.Rarity." .. item.Rarity)
				artBox.BackgroundColor3 = Palette.ParchmentDark
				artHolder.Visible = true
				unknownMark.Visible = false
				nameLabel.Text = Strings.get("Packs.Item." .. item.Id)
				detailLabel.Text = bonusText(item)
			else
				cardOuter.BackgroundColor3 = Palette.Ink
				ribbon.BackgroundColor3 = Palette.Stone
				rarityText.Text = Strings.get("Packs.Rarity." .. item.Rarity)
				artBox.BackgroundColor3 = Palette.Stone
				artHolder.Visible = false
				unknownMark.Visible = true
				nameLabel.Text = Strings.get("Collection.Unknown")
				detailLabel.Text = Strings.get("Collection.UnknownHint")
			end
		end)
	end

	StateClient.onChange(function(data: Types.PlayerData)
		local ownedCount = 0
		for _, item in Config.Items do
			if data.Collection[item.Id] then
				ownedCount += 1
			end
		end

		local ratio = if Config.CollectionSize > 0 then ownedCount / Config.CollectionSize else 0
		barFill.Size = UI.px(math.floor(436 * ratio), 10)
		progressLabel.Text = Strings.format("Collection.Progress", {
			owned = ownedCount,
			total = Config.CollectionSize,
		})
		completeBanner.Visible = Config.CollectionSize > 0 and ownedCount >= Config.CollectionSize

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

return Collection
