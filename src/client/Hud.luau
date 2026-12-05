--!strict
-- Step 1 HUD: cozy settlement backdrop, currency bar, manual gather card, and Hut shop card.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Costs = require(ReplicatedStorage.Shared.Costs)
local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local UI = require(script.Parent.UI)

local HUT_ID = "Hut"

local Hud = {}

local function findBuilding(buildingId: string): Types.Building?
	for _, building in Config.Buildings do
		if building.Id == buildingId then
			return building
		end
	end
	return nil
end

local function computeIncomePerSecond(data: Types.PlayerData): number
	local total = 0
	for _, building in Config.Buildings do
		local owned = data.Buildings[building.Id] or 0
		if owned > 0 then
			total += building.IncomePerSecond * owned
		end
	end
	return total * data.PrestigeMultiplier
end

local function buildBackdrop(screen: ScreenGui)
	local sky = Instance.new("Frame")
	sky.Name = "Backdrop"
	sky.Size = UDim2.fromScale(1, 1)
	sky.BackgroundColor3 = Palette.Water
	sky.BorderSizePixel = 0
	sky.ZIndex = 0
	sky.Parent = screen
	UI.gradient(sky, Palette.Water, Palette.Parchment)

	local hills = Instance.new("Frame")
	hills.Name = "Hills"
	hills.Size = UDim2.fromScale(1, 0.28)
	hills.Position = UDim2.fromScale(0, 0.72)
	hills.BackgroundColor3 = Palette.MossDark
	hills.BorderSizePixel = 0
	hills.ZIndex = 0
	hills.Parent = sky

	local meadow = Instance.new("Frame")
	meadow.Name = "Meadow"
	meadow.Size = UDim2.fromScale(1, 0.18)
	meadow.Position = UDim2.fromScale(0, 0.82)
	meadow.BackgroundColor3 = Palette.Moss
	meadow.BorderSizePixel = 0
	meadow.ZIndex = 0
	meadow.Parent = sky
end

local function addCardHeader(card: Frame, title: string): Frame
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 30)
	header.BackgroundColor3 = Palette.Bark
	header.BorderSizePixel = 0
	header.ZIndex = 2
	header.Parent = card
	UI.corner(header, 4)

	UI.label(header, title, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(10, 0), 14, Palette.Cream)
	return header
end

local function addHutIcon(parent: Instance, position: UDim2)
	local icon = Instance.new("Frame")
	icon.Name = "HutIcon"
	icon.Size = UDim2.fromOffset(36, 36)
	icon.Position = position
	icon.BackgroundColor3 = Palette.ParchmentDark
	icon.BorderSizePixel = 0
	icon.ZIndex = 3
	icon.Parent = parent
	UI.corner(icon, 4)
	UI.stroke(icon, Palette.Bark, 1)

	local roof = Instance.new("Frame")
	roof.Size = UDim2.fromOffset(24, 10)
	roof.Position = UDim2.fromOffset(6, 7)
	roof.BackgroundColor3 = Palette.Clay
	roof.BorderSizePixel = 0
	roof.ZIndex = 4
	roof.Parent = icon
	UI.stroke(roof, Palette.Ink, 1)

	local walls = Instance.new("Frame")
	walls.Size = UDim2.fromOffset(18, 12)
	walls.Position = UDim2.fromOffset(9, 17)
	walls.BackgroundColor3 = Palette.Bark
	walls.BorderSizePixel = 0
	walls.ZIndex = 4
	walls.Parent = icon
	UI.stroke(walls, Palette.Ink, 1)
end

function Hud.start()
	local hutConfig = assert(findBuilding(HUT_ID), `Hud: missing "{HUT_ID}" in Config.Buildings`)
	local screen, root = UI.createScreen("SettlementHud")
	buildBackdrop(screen)

	-- Top currency bar (centered, compact)
	local topBar = UI.panel(root, UDim2.fromOffset(496, 44), UDim2.fromOffset(320, 20), Vector2.new(0.5, 0), 6)

	local titleBadge = Instance.new("Frame")
	titleBadge.Size = UDim2.fromOffset(116, 28)
	titleBadge.Position = UDim2.fromOffset(8, 8)
	titleBadge.BackgroundColor3 = Palette.Bark
	titleBadge.BorderSizePixel = 0
	titleBadge.ZIndex = 3
	titleBadge.Parent = topBar
	UI.corner(titleBadge, 4)
	UI.label(
		titleBadge,
		Strings.get("Hud.Title"),
		UDim2.fromScale(1, 1),
		UDim2.fromOffset(0, 0),
		14,
		Palette.Cream,
		Enum.TextXAlignment.Center
	)

	-- Coin badge
	local coinDot = Instance.new("Frame")
	coinDot.Size = UDim2.fromOffset(18, 18)
	coinDot.Position = UDim2.fromOffset(140, 13)
	coinDot.BackgroundColor3 = Palette.Gold
	coinDot.BorderSizePixel = 0
	coinDot.ZIndex = 3
	coinDot.Parent = topBar
	UI.corner(coinDot, 9)
	UI.stroke(coinDot, Palette.Ink, 2)

	local currencyLabel = UI.label(
		topBar,
		`0 {Strings.get("Common.Currency")}`,
		UDim2.fromOffset(220, 44),
		UDim2.fromOffset(166, 0),
		17,
		Palette.Ink
	)

	local ratePill = Instance.new("Frame")
	ratePill.Size = UDim2.fromOffset(92, 26)
	ratePill.Position = UDim2.fromOffset(394, 9)
	ratePill.BackgroundColor3 = Palette.Moss
	ratePill.BorderSizePixel = 0
	ratePill.ZIndex = 3
	ratePill.Parent = topBar
	UI.corner(ratePill, 4)
	UI.stroke(ratePill, Palette.MossDark, 1)

	local rateLabel = UI.label(
		ratePill,
		Strings.format("Hud.PerSecond", { rate = "0" }),
		UDim2.fromScale(1, 1),
		UDim2.fromOffset(0, 0),
		12,
		Palette.Cream,
		Enum.TextXAlignment.Center
	)

	-- Center-left card: manual gather
	local gatherCard = UI.panel(root, UDim2.fromOffset(224, 178), UDim2.fromOffset(72, 100), Vector2.new(0, 0), 6)
	addCardHeader(gatherCard, Strings.get("Hud.GatherHeading"))

	-- Decorative coin emblem
	local emblem = Instance.new("Frame")
	emblem.Size = UDim2.fromOffset(36, 36)
	emblem.Position = UDim2.fromOffset(94, 46)
	emblem.BackgroundColor3 = Palette.Gold
	emblem.BorderSizePixel = 0
	emblem.ZIndex = 3
	emblem.Parent = gatherCard
	UI.corner(emblem, 18)
	UI.stroke(emblem, Palette.Ink, 2)

	UI.label(
		gatherCard,
		Strings.get("Hud.GatherSubtitle"),
		UDim2.fromOffset(200, 20),
		UDim2.fromOffset(12, 90),
		12,
		Palette.Bark,
		Enum.TextXAlignment.Center,
		false
	)

	local clickText = Strings.format("Hud.ClickButton", { amount = Format.number(Config.Economy.ClickValue) })
	local clickButton =
		UI.button(gatherCard, clickText, UDim2.fromOffset(192, 42), UDim2.fromOffset(16, 120), 15, Palette.Clay)

	-- Center-right card: Hut shop
	local shopCard = UI.panel(root, UDim2.fromOffset(256, 178), UDim2.fromOffset(312, 100), Vector2.new(0, 0), 6)
	addCardHeader(shopCard, Strings.get("Shop.Heading"))

	local hutRow = Instance.new("Frame")
	hutRow.Size = UDim2.fromOffset(232, 124)
	hutRow.Position = UDim2.fromOffset(12, 42)
	hutRow.BackgroundColor3 = Palette.Cream
	hutRow.BorderSizePixel = 0
	hutRow.ZIndex = 2
	hutRow.Parent = shopCard
	UI.corner(hutRow, 5)
	UI.stroke(hutRow, Palette.ParchmentDark, 1)

	addHutIcon(hutRow, UDim2.fromOffset(10, 12))

	UI.label(
		hutRow,
		Strings.get(`Shop.Building.{HUT_ID}`),
		UDim2.fromOffset(110, 22),
		UDim2.fromOffset(54, 10),
		16,
		Palette.Ink
	)
	UI.label(
		hutRow,
		Strings.format("Shop.IncomeEach", { rate = Format.number(hutConfig.IncomePerSecond) }),
		UDim2.fromOffset(120, 18),
		UDim2.fromOffset(54, 32),
		12,
		Palette.Bark,
		Enum.TextXAlignment.Left,
		false
	)

	local ownedBadge = Instance.new("Frame")
	ownedBadge.Size = UDim2.fromOffset(48, 22)
	ownedBadge.Position = UDim2.fromOffset(174, 12)
	ownedBadge.BackgroundColor3 = Palette.ParchmentDark
	ownedBadge.BorderSizePixel = 0
	ownedBadge.ZIndex = 3
	ownedBadge.Parent = hutRow
	UI.corner(ownedBadge, 4)

	local ownedLabel = UI.label(
		ownedBadge,
		Strings.format("Shop.OwnedBadge", { owned = 0 }),
		UDim2.fromScale(1, 1),
		UDim2.fromOffset(0, 0),
		12,
		Palette.Ink,
		Enum.TextXAlignment.Center
	)

	local buyHutButton = UI.button(
		hutRow,
		Strings.format("Shop.BuyButton", { cost = Format.number(hutConfig.BaseCost) }),
		UDim2.fromOffset(212, 40),
		UDim2.fromOffset(10, 72),
		14,
		Palette.Stone
	)

	local clickRemote = Remotes.get(Remotes.Names.Click)
	local buyRemote = Remotes.get(Remotes.Names.BuyBuilding)
	local stateRemote = Remotes.get(Remotes.Names.StateChanged)

	clickButton.Activated:Connect(function()
		clickRemote:FireServer()
	end)

	buyHutButton.Activated:Connect(function()
		buyRemote:FireServer(HUT_ID)
	end)

	local function render(data: Types.PlayerData)
		local currencyName = Strings.get("Common.Currency")
		currencyLabel.Text = `{Format.number(data.Currency)} {currencyName}`

		local rate = computeIncomePerSecond(data)
		rateLabel.Text = Strings.format("Hud.PerSecond", { rate = Format.number(rate) })

		local owned = data.Buildings[HUT_ID] or 0
		local cost = Costs.building(hutConfig, owned)
		local canAfford = data.Currency >= cost

		ownedLabel.Text = Strings.format("Shop.OwnedBadge", { owned = owned })
		buyHutButton.Text = Strings.format("Shop.BuyButton", { cost = Format.number(cost) })
		buyHutButton.BackgroundColor3 = if canAfford then Palette.Moss else Palette.Stone
	end

	stateRemote.OnClientEvent:Connect(render)
end

return Hud
