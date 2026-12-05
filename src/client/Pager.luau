--!strict
-- Pager: shows a long list one page at a time, with "< 1/3 >" controls.
-- Plain Frames and TextButtons (no ScrollingFrame), so it fits the UI rules and the pixel style.
--
-- Usage: lay cards out by their slot on the page, then hand each card to the pager.
--   local pager = Pager.new({ Parent = modal, Position = UI.px(300, 35), PerPage = 6, Total = #list })
--   for index, entry in list do
--       local slot = Pager.slot(index, 6)          -- 0-based position on its page
--       local outer, inner = UI.panel({ Position = ..., ... })  -- placed by `slot`
--       pager.add(outer, index)
--   end
-- With one page or less, the controls stay hidden and every card is shown.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palette = require(ReplicatedStorage.Shared.Palette)
local Strings = require(ReplicatedStorage.Shared.Strings)
local UI = require(script.Parent.UI)

local Pager = {}

-- Size of the "< 1/3 >" control in design pixels.
Pager.Width = 120
Pager.Height = 22
local ARROW_WIDTH = 28

export type PagerProps = {
	Parent: Instance,
	Position: UDim2,
	AnchorPoint: Vector2?,
	PerPage: number,
	Total: number,
}

export type Pager = {
	-- Registers the card for list entry `index` (1-based); it is shown only on its own page.
	add: (card: GuiObject, index: number) -> (),
}

-- 0-based slot of entry `index` (1-based) on its page.
function Pager.slot(index: number, perPage: number): number
	return (index - 1) % perPage
end

function Pager.new(props: PagerProps): Pager
	local pageCount = math.max(1, math.ceil(props.Total / props.PerPage))
	local current = 1
	local cards: { [number]: GuiObject } = {}

	local bar = UI.frame({
		Name = "Pager",
		Size = UI.px(Pager.Width, Pager.Height),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Parent = props.Parent,
	})
	bar.BackgroundTransparency = 1
	bar.Visible = pageCount > 1

	local countLabel = UI.label({
		Name = "Count",
		Size = UI.px(Pager.Width - 2 * ARROW_WIDTH, Pager.Height),
		Position = UI.px(ARROW_WIDTH, 0),
		TextSize = 12,
		Parent = bar,
	})

	local function show()
		for index, card in cards do
			card.Visible = math.ceil(index / props.PerPage) == current
		end
		countLabel.Text = Strings.format("Common.PageCount", { page = current, total = pageCount })
	end

	local function turn(step: number)
		current = math.clamp(current + step, 1, pageCount)
		show()
	end

	UI.button({
		Name = "Previous",
		Size = UI.px(ARROW_WIDTH, Pager.Height),
		Color = Palette.Bark,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Common.PagePrevious"),
		Parent = bar,
	}, function()
		turn(-1)
	end)
	UI.button({
		Name = "Next",
		Size = UI.px(ARROW_WIDTH, Pager.Height),
		Position = UI.px(Pager.Width - ARROW_WIDTH, 0),
		Color = Palette.Bark,
		TextColor = Palette.Cream,
		TextSize = 12,
		Text = Strings.get("Common.PageNext"),
		Parent = bar,
	}, function()
		turn(1)
	end)

	show()

	return {
		add = function(card: GuiObject, index: number)
			cards[index] = card
			card.Visible = math.ceil(index / props.PerPage) == current
		end,
	}
end

return Pager
