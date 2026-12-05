--!strict
-- Owner: lane D. The win screen and the prestige button.
--
-- * A small badge, top left, shows the player's prestige count and multiplier once they have one,
--   and a "Prestige!" button while the collection is complete.
-- * When the collection becomes complete (the win), a modal opens once: it explains prestige and
--   has a two-click Prestige button (the first click asks "Sure?"), so nobody resets by accident.
--
-- The client only shows and asks: the server checks the win and does the reset (server/Prestige.luau).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local Palette = require(ReplicatedStorage.Shared.Palette)
local PrestigeRules = require(ReplicatedStorage.Shared.PrestigeRules)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)
local StateClient = require(script.Parent.StateClient)
local UI = require(script.Parent.UI)

local Prestige = {}

-- Seconds the "Sure?" state of the Prestige button lasts before it goes back.
local CONFIRM_SECONDS = 3

local function multiplierText(value: number): string
	-- 1.5 -> "1.5", 2 -> "2"
	return if value == math.floor(value) then Format.number(value) else string.format("%.1f", value)
end

function Prestige.start()
	local gui, canvas = UI.screen("Prestige")
	-- Above the other screens (the win is the ending), but under the pack reveal (10): the last pack
	-- completes the collection while its reveal is still showing, so the win waits until Claim.
	gui.DisplayOrder = 9

	-- Badge, top left (the currency panel sits top centre).
	local badgeOuter, badge = UI.panel({
		Name = "PrestigeBadge",
		Size = UI.px(132, 36),
		Position = UI.px(8, 8),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(badge, Palette.Parchment, Palette.ParchmentDark)
	badgeOuter.Visible = false
	local badgeCount = UI.label({
		Name = "Count",
		Size = UI.px(124, 16),
		Position = UI.px(4, 2),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = badge,
	})
	local badgeMultiplier = UI.label({
		Name = "Multiplier",
		Size = UI.px(124, 14),
		Position = UI.px(4, 17),
		TextColor = Palette.MossDark,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = badge,
	})

	-- Win modal.
	local dim = UI.frame({
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		Color = Palette.Ink,
		Parent = canvas,
	})
	dim.BackgroundTransparency = 0.45
	dim.Visible = false

	local modalOuter, modal = UI.panel({
		Name = "WinModal",
		Size = UI.px(340, 176),
		Position = UI.px(UI.DesignWidth / 2, UI.DesignHeight / 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Color = Palette.Parchment,
		Parent = canvas,
	})
	UI.shade(modal, Palette.Parchment, Palette.ParchmentDark)
	modalOuter.Visible = false

	local header = UI.frame({
		Name = "Header",
		Size = UI.px(336, 32),
		Color = Palette.Gold,
		Parent = modal,
	})
	UI.label({
		Name = "Title",
		Size = UDim2.fromScale(1, 1),
		Text = Strings.get("Prestige.WinTitle"),
		TextSize = 18,
		Parent = header,
	})
	local body = UI.label({
		Name = "Body",
		Size = UI.px(312, 44),
		Position = UI.px(12, 40),
		TextSize = 12,
		Parent = modal,
	})
	body.TextWrapped = true
	local resets = UI.label({
		Name = "Resets",
		Size = UI.px(312, 28),
		Position = UI.px(12, 86),
		Text = Strings.get("Prestige.WinResets"),
		TextColor = Palette.Bark,
		TextSize = 10,
		Parent = modal,
	})
	resets.TextWrapped = true

	local prestigeRemote = Remotes.get(Remotes.Names.Prestige)
	local confirming = false
	local confirmToken = 0
	local prestigeButton: TextButton

	local function setConfirming(on: boolean)
		confirming = on
		prestigeButton.Text = Strings.get(if on then "Prestige.ConfirmButton" else "Prestige.PrestigeButton")
		prestigeButton.BackgroundColor3 = if on then Palette.Ember else Palette.Moss
	end

	local function setOpen(open: boolean)
		dim.Visible = open
		modalOuter.Visible = open
		setConfirming(false)
		if open then
			UI.pop(modalOuter, 1.04, 0.16)
		end
	end

	prestigeButton = UI.button({
		Name = "PrestigeButton",
		Size = UI.px(150, 36),
		Position = UI.px(12, 126),
		Color = Palette.Moss,
		TextColor = Palette.Cream,
		TextSize = 14,
		Text = Strings.get("Prestige.PrestigeButton"),
		Parent = modal,
	}, function()
		if not confirming then
			setConfirming(true)
			confirmToken += 1
			local token = confirmToken
			task.delay(CONFIRM_SECONDS, function()
				if confirming and token == confirmToken then
					setConfirming(false)
				end
			end)
			return
		end
		setConfirming(false)
		prestigeRemote:FireServer()
	end)

	UI.button({
		Name = "LaterButton",
		Size = UI.px(150, 36),
		Position = UI.px(174, 126),
		Color = Palette.Stone,
		TextColor = Palette.Cream,
		TextSize = 14,
		Text = Strings.get("Prestige.LaterButton"),
		Parent = modal,
	}, function()
		setOpen(false)
	end)

	-- Reopens the win modal after "Later". Only shown while the collection is complete.
	local openButton = UI.button({
		Name = "OpenPrestigeButton",
		Size = UI.px(132, 26),
		Position = UI.px(8, 48),
		Color = Palette.Gold,
		TextSize = 12,
		Text = Strings.get("Prestige.OpenButton"),
		Parent = canvas,
	}, function()
		setOpen(true)
	end)
	local openButtonOuter = openButton.Parent :: Frame
	openButtonOuter.Visible = false

	local wasComplete: boolean? = nil -- nil until the first snapshot arrives
	local lastPrestigeCount: number? = nil

	StateClient.onChange(function(data: Types.PlayerData)
		local complete = PrestigeRules.isCollectionComplete(data)

		badgeOuter.Visible = data.PrestigeCount > 0 or complete
		badgeCount.Text = Strings.format("Prestige.BadgeCount", { count = data.PrestigeCount })
		badgeMultiplier.Text =
			Strings.format("Prestige.BadgeMultiplier", { multiplier = multiplierText(data.PrestigeMultiplier) })
		openButtonOuter.Visible = complete
		body.Text = Strings.format("Prestige.WinBody", {
			next = multiplierText(PrestigeRules.nextMultiplier(data)),
		})

		-- The win: open the modal when the collection becomes complete (also right after joining).
		if complete and wasComplete ~= true then
			setOpen(true)
		elseif not complete and modalOuter.Visible then
			setOpen(false)
		end
		wasComplete = complete

		-- Just prestiged: celebrate on the badge.
		if lastPrestigeCount ~= nil and data.PrestigeCount > lastPrestigeCount then
			local origin = UI.px(8 + 66, 8 + 18)
			UI.burst(canvas, origin, Palette.Gold, 12)
			UI.floatText(
				canvas,
				Strings.format("Prestige.Done", { multiplier = multiplierText(data.PrestigeMultiplier) }),
				UI.px(8 + 66, 60)
			)
			UI.pop(badgeOuter, 1.15, 0.2)
		end
		lastPrestigeCount = data.PrestigeCount
	end)
end

return Prestige
