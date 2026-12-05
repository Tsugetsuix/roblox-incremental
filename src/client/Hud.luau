--!strict
-- The main HUD: currency at the top, the click button and the build-Hut button at the bottom.
-- It only shows what the server sends over StateChanged and fires intents; it decides nothing.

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

local function findBuilding(id: string): Types.Building
	for _, building in Config.Buildings do
		if building.Id == id then
			return building
		end
	end
	error(`Hud: no building "{id}" in Config.Buildings`)
end

function Hud.start()
	local hut = findBuilding(HUT_ID)
	local _, canvas = UI.screen("Hud")

	-- Currency, top centre (kept clear of the Roblox top bar).
	local _, currencyPanel = UI.panel({
		Name = "Currency",
		Size = UI.px(180, 30),
		Position = UI.px(UI.DesignWidth / 2, 24),
		AnchorPoint = Vector2.new(0.5, 0),
		Parent = canvas,
	})
	UI.shade(currencyPanel, Palette.Cream, Palette.ParchmentDark)
	UI.frame({
		Name = "Coin",
		Size = UI.px(14, 14),
		Position = UI.px(10, 6),
		Color = Palette.Gold,
		Parent = currencyPanel,
	})
	local currencyText = UI.label({
		Name = "Amount",
		Size = UDim2.new(1, -34, 1, 0),
		Position = UI.px(30, 0),
		Text = `0 {Strings.get("Common.Currency")}`,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = currencyPanel,
	})

	-- Click button, bottom centre-left.
	local clickRemote = Remotes.get(Remotes.Names.Click)
	local clickButton = UI.button({
		Name = "ClickButton",
		Size = UI.px(130, 44),
		Position = UI.px(UI.DesignWidth / 2 - 8, UI.DesignHeight - 20),
		AnchorPoint = Vector2.new(1, 1),
		Color = Palette.Moss,
		TextColor = Palette.Cream,
		TextSize = 18,
		Text = Strings.get("Hud.ClickButton"),
		Parent = canvas,
	}, function()
		clickRemote:FireServer()
	end)
	UI.shade(clickButton, Palette.Cream, Palette.ParchmentDark)

	-- Build-Hut button, bottom centre-right: name, cost and how many you own.
	local buyRemote = Remotes.get(Remotes.Names.BuyBuilding)
	local hutButton = UI.button({
		Name = "BuyHutButton",
		Size = UI.px(160, 44),
		Position = UI.px(UI.DesignWidth / 2 + 8, UI.DesignHeight - 20),
		AnchorPoint = Vector2.new(0, 1),
		Color = Palette.Clay,
		TextColor = Palette.Cream,
		TextSize = 14,
		Text = "",
		Parent = canvas,
	}, function()
		buyRemote:FireServer(HUT_ID)
	end)
	UI.shade(hutButton, Palette.Cream, Palette.ParchmentDark)

	local function render(data: Types.PlayerData)
		currencyText.Text = `{Format.number(data.Currency)} {Strings.get("Common.Currency")}`

		local owned = data.Buildings[HUT_ID] or 0
		local cost = Costs.building(hut, owned)
		hutButton.Text = table.concat({
			Strings.get("Hud.BuildHut"),
			Strings.format("Common.CostLabel", { cost = Format.number(cost) }),
			Strings.format("Hud.Owned", { count = owned }),
		}, "\n")
		-- Grey it out when the player can't afford it. The server still checks for itself.
		hutButton.BackgroundColor3 = if data.Currency >= cost then Palette.Clay else Palette.Stone
	end

	Remotes.get(Remotes.Names.StateChanged).OnClientEvent:Connect(render)
end

return Hud
