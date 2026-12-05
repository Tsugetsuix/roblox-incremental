--!strict
-- Pure Frame-based pixel illustrations using Palette colours only (no images or asset IDs).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palette = require(ReplicatedStorage.Shared.Palette)
local UI = require(script.Parent.UI)

local PixelArt = {}

local function px(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, zIndex: number?): Frame
	local f = UI.frame({
		Size = UI.px(w, h),
		Position = UI.px(x, y),
		Color = color,
		Parent = parent,
	})
	if zIndex ~= nil then
		f.ZIndex = zIndex
	end
	return f
end

function PixelArt.drawCoin(parent: Instance, size: number, pos: UDim2): Frame
	local outer = UI.frame({
		Name = "Coin",
		Size = UI.px(size, size),
		Position = pos,
		Color = Palette.Ink,
		Parent = parent,
	})
	local fill = px(outer, 2, 2, size - 4, size - 4, Palette.Gold, outer.ZIndex + 1)
	px(fill, 2, 2, math.max(2, math.floor(size / 4)), math.max(2, math.floor(size / 4)), Palette.Cream, fill.ZIndex + 1)
	return outer
end

-- Draws a 24x24 pixel-art building icon inside `parent`.
function PixelArt.drawBuilding(parent: Instance, buildingId: string)
	if buildingId == "Hut" then
		px(parent, 4, 8, 16, 4, Palette.Clay)
		px(parent, 6, 4, 12, 4, Palette.Clay)
		px(parent, 5, 12, 14, 10, Palette.ParchmentDark)
		px(parent, 10, 15, 4, 7, Palette.Bark)
	elseif buildingId == "Farm" then
		px(parent, 2, 16, 20, 6, Palette.MossDark)
		px(parent, 4, 12, 4, 4, Palette.Gold)
		px(parent, 10, 11, 4, 5, Palette.Gold)
		px(parent, 16, 12, 4, 4, Palette.Gold)
		px(parent, 15, 5, 6, 6, Palette.Clay)
	elseif buildingId == "Workshop" then
		px(parent, 3, 10, 18, 12, Palette.Bark)
		px(parent, 2, 7, 20, 4, Palette.Stone)
		px(parent, 15, 3, 4, 5, Palette.Stone)
		px(parent, 7, 14, 10, 8, Palette.Ember)
	elseif buildingId == "Tavern" then
		px(parent, 3, 9, 18, 13, Palette.ParchmentDark)
		px(parent, 2, 6, 20, 4, Palette.Clay)
		px(parent, 6, 13, 4, 4, Palette.Gold)
		px(parent, 14, 13, 4, 4, Palette.Gold)
		px(parent, 10, 16, 4, 6, Palette.Bark)
	elseif buildingId == "Market" then
		px(parent, 3, 11, 18, 11, Palette.Bark)
		px(parent, 2, 6, 6, 5, Palette.Ember)
		px(parent, 8, 6, 8, 5, Palette.Cream)
		px(parent, 16, 6, 6, 5, Palette.Ember)
		px(parent, 6, 15, 12, 4, Palette.Gold)
	elseif buildingId == "Mill" then
		px(parent, 7, 9, 10, 13, Palette.Cream)
		px(parent, 6, 6, 12, 4, Palette.Clay)
		px(parent, 10, 2, 4, 14, Palette.Bark)
		px(parent, 4, 7, 16, 3, Palette.Bark)
	else
		px(parent, 4, 6, 16, 16, Palette.Stone)
	end
end

-- Draws a 32x32 pixel-art collectable item icon inside `parent`.
function PixelArt.drawItem(parent: Instance, itemId: string)
	if itemId == "Frog" then
		px(parent, 7, 12, 18, 12, Palette.Moss)
		px(parent, 5, 19, 5, 6, Palette.MossDark)
		px(parent, 22, 19, 5, 6, Palette.MossDark)
		px(parent, 8, 8, 5, 5, Palette.Cream)
		px(parent, 19, 8, 5, 5, Palette.Cream)
		px(parent, 10, 10, 2, 2, Palette.Ink)
		px(parent, 21, 10, 2, 2, Palette.Ink)
		px(parent, 11, 18, 10, 4, Palette.Parchment)
	elseif itemId == "MillBlueprint" then
		px(parent, 4, 4, 24, 24, Palette.Water)
		px(parent, 6, 6, 20, 20, Palette.Water)
		px(parent, 12, 12, 8, 12, Palette.Cream)
		px(parent, 14, 7, 4, 12, Palette.Parchment)
		px(parent, 9, 11, 14, 4, Palette.Parchment)
	elseif itemId == "GoldenRake" then
		px(parent, 14, 4, 4, 18, Palette.Bark)
		px(parent, 7, 20, 18, 3, Palette.Gold)
		px(parent, 7, 23, 3, 5, Palette.Gold)
		px(parent, 14, 23, 4, 5, Palette.Gold)
		px(parent, 22, 23, 3, 5, Palette.Gold)
	else
		px(parent, 6, 6, 20, 20, Palette.Gold)
	end
end

return PixelArt
