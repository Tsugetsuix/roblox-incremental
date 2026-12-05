--!strict
-- Pure Frame-based pixel illustrations using Palette colours only (no images or asset IDs).
-- Uses horizontal run-length merging per row so detailed sprites stay lightweight.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palette = require(ReplicatedStorage.Shared.Palette)
local UI = require(script.Parent.UI)

local PixelArt = {}

local CHAR_PALETTE: { [string]: Color3 } = {
	k = Palette.Ink,
	b = Palette.Bark,
	w = Palette.WoodLight,
	c = Palette.Clay,
	C = Palette.ClayLight,
	p = Palette.Parchment,
	d = Palette.ParchmentDark,
	r = Palette.Cream,
	g = Palette.Gold,
	G = Palette.GoldLight,
	D = Palette.GoldDark,
	m = Palette.Moss,
	M = Palette.MossDark,
	l = Palette.Leaf,
	L = Palette.LeafDark,
	u = Palette.Water,
	U = Palette.SkyHorizon,
	s = Palette.Stone,
	S = Palette.StoneLight,
	e = Palette.Ember,
	f = Palette.Flame,
	F = Palette.FlameCore,
	i = Palette.Iron,
	I = Palette.IronLight,
	P = Palette.Rarity.Epic,
}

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

-- Renders a string-grid sprite, merging adjacent identical pixels horizontally for performance.
local function drawGrid(
	parent: Instance,
	rows: { string },
	pixelSize: number,
	offsetX: number?,
	offsetY: number?,
	flipX: boolean?
)
	local ox = offsetX or 0
	local oy = offsetY or 0
	for yIndex, row in rows do
		local len = #row
		local x = 1
		while x <= len do
			local ch = string.sub(row, x, x)
			local runEnd = x
			while runEnd < len and string.sub(row, runEnd + 1, runEnd + 1) == ch do
				runEnd += 1
			end
			local color = CHAR_PALETTE[ch]
			if color ~= nil then
				local drawX = if flipX then (len - runEnd) * pixelSize else (x - 1) * pixelSize
				px(
					parent,
					ox + drawX,
					oy + (yIndex - 1) * pixelSize,
					(runEnd - x + 1) * pixelSize,
					pixelSize,
					color
				)
			end
			x = runEnd + 1
		end
	end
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
	px(fill, 2, 2, math.max(2, math.floor(size / 4)), math.max(2, math.floor(size / 4)), Palette.GoldLight, fill.ZIndex + 1)
	return outer
end

-- 12x12 building grids (drawn at 2px/pixel = 24x24).
local BUILDING_GRIDS: { [string]: { string } } = {
	Hut = {
		".....kk.....",
		"....kCCk....",
		"...kCCCCk...",
		"..kCCCCCCk..",
		".kcccccccck.",
		".kkkkkkkkkk.",
		"..kppppppk..",
		"..kpkkpppk..",
		"..kpkkpbbk..",
		"..kppppbbk..",
		"..kppppbbk..",
		".kkkkkkkkkk.",
	},
	Farm = {
		".......kkkk.",
		"......kCCCCk",
		"......kcccck",
		"......kppbbk",
		"......kpbbbk",
		".kGkkGkpbbbk",
		"kGGGGGGkbbbk",
		"kDGGGGDkkkk.",
		".kmmmmmmmmk.",
		"kMMMMMMMMMMk",
		"kMMMMMMMMMMk",
		".kkkkkkkkkk.",
	},
	Workshop = {
		".........kk.",
		"........kSSk",
		"..kkkkkkkksk",
		".kSSSSSSSSsk",
		".ksssssssssk",
		".kkkkkkkkkkk",
		"..kbbbbbbbk.",
		"..kbFffbbuk.",
		"..kbfefbbuk.",
		"..kbeeebbbk.",
		"..kbbbbbbbk.",
		".kkkkkkkkkkk",
	},
	Tavern = {
		"....kkk.....",
		"...kCCCk....",
		"..kCCCCCkkkk",
		".kcccccccccc",
		".kkkkkkkkkkk",
		"..kpppppppk.",
		"..kpGGpGGpk.",
		"..kpGGpGGpk.",
		"..kpppbbppk.",
		"..kpppbbppk.",
		"..kpppbbppk.",
		".kkkkkkkkkkk",
	},
	Market = {
		"..kkkkkkkk..",
		".keeeerrrrk.",
		".keeeerrrrk.",
		"keeeeekrrrrk",
		"kkkkkkkkkkkk",
		".kbbbbbbbbk.",
		".kbGGGGGGbk.",
		".kbcceeccbk.",
		".kbppppppbk.",
		".kbbbbbbbbk.",
		".kbbbbbbbbk.",
		"kkkkkkkkkkkk",
	},
	Guard = {
		"....kkkk....",
		"...kIIIIk...",
		"...kIiiIk...",
		"..kIIppIIk..",
		"..kkpkpkpk..",
		"..kIIIIIIk..",
		".kIukIIkuIk.",
		".kIukGGkuIk.",
		"..kIuuuuIk..",
		"...kbbbbk...",
		"...kk..kk...",
		"..kkk..kkk..",
	},
	Mill = {
		".kk......kk.",
		"..kk.kk.kk..",
		"...kkCCkk...",
		"....kcck....",
		"..kkkrrkkk..",
		".kk.krrk.kk.",
		"kk..krrk..kk",
		"....krrk....",
		"...krrrrk...",
		"...krrbbk...",
		"...krrbbk...",
		"..kkkkkkkk..",
	},
	Smithy = {
		".......kkk..",
		"......kSSSk.",
		"..kkkkksssk.",
		".kSSSSSSSSk.",
		".kssssssssk.",
		".kkkkkkkkkk.",
		"..kssIIssk..",
		"..ksIiiIsk..",
		"..ksfFFfsk..",
		"..kseeeskk..",
		"..kssssssk..",
		".kkkkkkkkkk.",
	},
	Granary = {
		"....kkkk....",
		"...kGGGGk...",
		"..kGGGGGGk..",
		".kDDDDDDDDk.",
		".kkkkkkkkkk.",
		"..kppddppk..",
		"..kppddppk..",
		"..kppddppk..",
		"..kppbbppk..",
		"..kppbbppk..",
		"..kppbbppk..",
		".kkkkkkkkkk.",
	},
	Lighthouse = {
		"....kkkk....",
		"...kFFFFk...",
		"...kFrrFk...",
		"....krrk....",
		"...keeeek...",
		"...krrrrk...",
		"...keeeek...",
		"...krrrrk...",
		"..keeeeeeek.",
		"..krrrrrrrk.",
		"..krrbbbrrk.",
		".kkkkkkkkkk.",
	},
}

-- 16x16 item grids (drawn at 2px/pixel = 32x32).
local ITEM_GRIDS: { [string]: { string } } = {
	Frog = {
		"................",
		"................",
		"...kkk....kkk...",
		"..krrrk..krrrk..",
		"..krkpk..krkpk..",
		"..kmmmmmmmmmmk..",
		".kmmmmmmmmmmmmk.",
		".kmmppppppppmmk.",
		".kmmppppppppmmk.",
		".kmmmmmmmmmmmmk.",
		"kkMmmmmmmmmmmMkk",
		"kMMkmmmmmmmmkMMk",
		"kMMkmmmmmmmmkMMk",
		".kk..kkkkkk..kk.",
		"................",
		"................",
	},
	MillBlueprint = {
		"..kkkkkkkkkkkk..",
		".kuuuuuuuuuuuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuukrrrrkuuck.",
		".kuuukrrrkucuck.",
		".kuukrrrrrrkuuk.",
		".kuuuukrrkuuuuk.",
		".kuuukrrrrkuuuk.",
		".kuukrrbbruckuk.",
		".kuuuukbbkuuuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuuuuuuuuuuk.",
		"..kkkkkkkkkkkk..",
		"................",
		"................",
		"................",
	},
	SmithyBlueprint = {
		"..kkkkkkkkkkkk..",
		".kuuuuuuuuuuuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuukssskuuuk.",
		".kuuukssssskuck.",
		".kuukIIIIIIIIuk.",
		".kuuuukIIkuuuuk.",
		".kuuukIIIIkuuuk.",
		".kuuksfFFfskuuk.",
		".kuuuukkkkukuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuuuuuuuuuuk.",
		"..kkkkkkkkkkkk..",
		"................",
		"................",
		"................",
	},
	GranaryBlueprint = {
		"..kkkkkkkkkkkk..",
		".kuuuuuuuuuuuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuukGGkuuuuk.",
		".kuuukGGGGkuuuk.",
		".kuukDDDDDDkuuk.",
		".kuukppddppkuuk.",
		".kuukppbbppkuuk.",
		".kuukppbbppkuuk.",
		".kuuuukkkkukuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuuuuuuuuuuk.",
		"..kkkkkkkkkkkk..",
		"................",
		"................",
		"................",
	},
	LighthouseBlueprint = {
		"..kkkkkkkkkkkk..",
		".kuuuuuuuuuuuuk.",
		".kuUUkFFFFkUUuk.",
		".kuuukFrrFkuuuk.",
		".kuuuukrrkuuuuk.",
		".kuuukeeeekuuuk.",
		".kuuukrrrrkuuuk.",
		".kuuukeeeekuuuk.",
		".kuuukrrrrkuuuk.",
		".kuuuukkkkukuuk.",
		".kuUUUuuuuUUUuk.",
		".kuuuuuuuuuuuuk.",
		"..kkkkkkkkkkkk..",
		"................",
		"................",
		"................",
	},
	GoldenRake = {
		".......kk.......",
		"......kwwk......",
		"......kbbk......",
		"......kwwk......",
		"......kbbk......",
		"......kwwk......",
		"......kbbk......",
		"......kwwk......",
		"......kbbk......",
		"..kkkkkkkkkkkk..",
		".kGGGGGGGGGGGGk.",
		".kDkDkDkDkDkDkD.",
		".kDkDkDkDkDkDkD.",
		"..k.k.k.k.k.k...",
		"................",
		"................",
	},
	EnchantedGloves = {
		"................",
		"...kkk....kkk...",
		"..kPPPkkkkPPPk..",
		".kPrrPPPPPPrrPk.",
		".kPPPPPPPPPPPPk.",
		".kPPGGPPPPGGPPk.",
		".kPPPPPPPPPPPPk.",
		"..kPPPPPPPPPPk..",
		"..kPuuuPPuuuPk..",
		"...kPPPk.kPPPk..",
		"...kPPPk.kPPPk..",
		"....kkk...kkk...",
		"................",
		"................",
		"................",
		"................",
	},
	GoldenPlough = {
		"................",
		"...........kkk..",
		"..........kbbk..",
		".........kbbk...",
		"..kkkk..kbbk....",
		".kGGGGkkbbk.....",
		".kDDDDGGbk......",
		"..kkkkGGk.......",
		".....kDDk.......",
		"...kkIIIIkk.....",
		"..kIIIIIIIIk....",
		"...kkkkkkkk.....",
		"................",
		"................",
		"................",
		"................",
	},
	HarvestMoon = {
		"....kkkkkkkk....",
		"..kkGGGGGGGGkk..",
		".kGGGGrrrrGGGGk.",
		".kGGGrrrrrrGGGk.",
		"kGGGrGGGGGGGrGGk",
		"kGGGrGGGGGGGrGGk",
		"kGGGGGGGGGGGGGGk",
		"kGGGDGGGGGGGDGGk",
		"kGGGDDGGGGDDGGGk",
		".kGGGDDDDDDGGGk.",
		".kGGGGDDDDGGGGk.",
		"..kkGGGGGGGGkk..",
		"....kkkkkkkk....",
		"................",
		"................",
		"................",
	},
}

local CHEST_GRID: { string } = {
	"..kkkkkkkkkkkk..",
	".kbbbbbbbbbbbbk.",
	"kbwwwwwwwwwwwwbk",
	"kbwGGGGGGGGGGwbk",
	"kbwGrrrrrrrrGwbk",
	"kkkkkkkkkkkkkkkk",
	"kbbbGGGGGGGGbbbk",
	"kbbbGkkkkkkGbbbk",
	"kbbbGkGGGGkGbbbk",
	"kbbbGkGDDGkGbbbk",
	"kbbbGkkkkkkGbbbk",
	"kbbbbDDDDDDbbbbk",
	"kbbbbbbbbbbbbbbk",
	".kkkkkkkkkkkkkk.",
}

local CAMPFIRE_GRID: { string } = {
	".....kk.........",
	"....kFFk...kk...",
	"...kFffFk.kFFk..",
	"...kfeefk.kffk..",
	"..kfeFFefkfeek..",
	"..kfeFFefkfeek..",
	".kkeeeeeeekkk...",
	"kbbbbwwbbbbbwk..",
	".kkkkbbbbkkkk...",
	"..kbbbbbbbbk....",
}

local TREE_GRID: { string } = {
	"...kkkk...",
	"..kllllk..",
	".kllrrllk.",
	"kllllllllk",
	"klLllllLlk",
	"kLLLLLLLLk",
	".kLLLLLLk.",
	"..kkkkkk..",
	"....kbk...",
	"....kbk...",
	"....kbk...",
	"...kkkkk..",
}

local CLOUD_GRID: { string } = {
	"....kkkkkk......",
	"..kkrrrrrrkk....",
	".krrrrrrrrrrkk..",
	"krrrrrrrrrrrrrk.",
	"krrrrrrrrrrrrrrk",
	".kppppppppppppk.",
	"..kkkkkkkkkkkk..",
}

local SUN_GRID: { string } = {
	".....GG.....",
	"..G..FF..G..",
	"...kGGGGk...",
	"..kGrrrrGk..",
	".kGrrrrrrGk.",
	"GFrrrrrrrrFG",
	"GFrrrrrrrrFG",
	".kGrrrrrrGk.",
	"..kGrrrrGk..",
	"...kGGGGk...",
	"..G..FF..G..",
	".....GG.....",
}

local MOON_GRID: { string } = {
	"...kkkkkk...",
	"..krrrrrrk..",
	".krrppppppk.",
	"krrppkkkk...",
	"krrppk......",
	"krrppk......",
	".krrppkkkk..",
	"..krrrrrrk..",
	"...kkkkkk...",
}

local VILLAGER_GRID: { string } = {
	"...kkkkkk...",
	"..kbbbbbbk..",
	"..kppppppk..",
	"..kpkppkpk..",
	"..kkmmmmkk..",
	".kdkmmmmkdk.",
	".kdkmmmmkdk.",
	"..kkbbbbkk..",
	"...kk..kk...",
	"...kk..kk...",
}

local BIRD_FRAMES: { { string } } = {
	{
		"....kkk.......",
		"...krrrk..kkk.",
		"....krrk.kGGkk",
		"kk...krrkGGkGk",
		"kGk.kGGGGGGff.",
		".kkGGGGGGGGk..",
		"...kGGGGGGk...",
		"....kkkkkk....",
	},
	{
		"..........kkk.",
		".........kGGkk",
		"kk.......GGkGk",
		"kGk.kkkkkGGff.",
		".kkGGGGGGGGk..",
		"...kGrrrrGk...",
		"....krrrk.....",
		".....kkk......",
	},
}

local MERCHANT_FRAMES: { { string } } = {
	{
		"....kkkkkk....",
		"...kPPPPPPk...",
		"..kPGGGGGGPk..",
		"..kkkkkkkkkk..",
		"...kppppppk...",
		"...kpkppkpk...",
		"..kkcccccckk..",
		".kbkcccccckbk.",
		".kbkccGGcckbk.",
		".kbkcccccckbk.",
		"..kkbbbbbbkk..",
		"...kk....kk...",
		"..kk......kk..",
	},
	{
		"..............",
		"....kkkkkk....",
		"...kPPPPPPk...",
		"..kPGGGGGGPk..",
		"..kkkkkkkkkk..",
		"...kppppppk...",
		"...kpkppkpk...",
		"..kkcccccckk..",
		".kbkcccccckbk.",
		".kbkccGGcckbk.",
		"..kkbbbbbbkk..",
		".....kk.kk....",
		".....kk.kk....",
	},
}

local CARRIAGE_FRAMES: { { string } } = {
	{
		"......................kk..",
		"..kkkkkkkkk..........kbbk.",
		".kCCCCCCCCk.........kbbk..",
		".kCrrrrrrCk..kkkkkk.kbbbk.",
		".kCrrrrrrCk.kbbbbbbkkbbk..",
		".kbbbbbbbbk.kbbbbbbbbbbk..",
		".kbbbbbbbbkkkbbbbbbbbbbk..",
		"..kkbkkbkk...kkbbkkbbkk...",
		"..kGkkGkk.....kk....kk....",
		"...kkkk.......k......k....",
	},
	{
		".....................kk...",
		"..kkkkkkkkk.........kbbk..",
		".kCCCCCCCCk........kbbk...",
		".kCrrrrrrCk..kkkkkkbbbk...",
		".kCrrrrrrCk.kbbbbbbkbbk...",
		".kbbbbbbbbk.kbbbbbbbbbbk..",
		".kbbbbbbbbkkkbbbbbbbbbbk..",
		"..kkbkkbkk...kkbbkkbbkk...",
		"..kDkkDkk....kk......kk...",
		"...kkkk......k........k...",
	},
}

local TORNADO_FRAMES: { { string } } = {
	{
		".kkkkkkkkkkkkkkkk.",
		"kiiiiiiiiiiiiiiiik",
		"kSSsiiiiiiiiisSSSk",
		".kssssiiiiisssssk.",
		"..kSSssiiissSSSk..",
		"...ksssiiissssk...",
		"....kSSiiisSSk....",
		"....kssiFFissk....",
		".....kSiiFisk.....",
		"....kssiiisssk....",
		".....kSSiSSSk.....",
		"......kssisk......",
		".....kSSiiSSk.....",
		"......kssssk......",
		".......kSSk.......",
		"......kssisk......",
		".......kssk.......",
		"........kk........",
	},
	{
		".kkkkkkkkkkkkkkkk.",
		"kSSiiiiiiiiiiiiSSk",
		"kiiisssssssiiiissk",
		".kiiiiSSSSSiiiisk.",
		"..kssiiiiiissssk..",
		"...kSSssiiSSssk...",
		"....kssiiisssk....",
		"....kSSiFiiSSk....",
		".....ksFFiisk.....",
		"....kSSiiisSSk....",
		".....kssssssk.....",
		"......kSSisk......",
		".....kssiiSSk.....",
		"......kSSssk......",
		".......kssk.......",
		"......kSSisk......",
		".......kSSk.......",
		"........kk........",
	},
}

local RAIDER_GRID: { string } = {
	"....kkkkkk....",
	"..kkPPPPPPkk..",
	".kPPPPPPPPPPk.",
	".kPPekkkkePPk.",
	".kPPkkkkkkPPk.",
	"..kPPPPPPPPk..",
	".kkPPPPPPPPkk.",
	"kPPkPPPPPPkPPk",
	"kPPkPPeePPkPPk",
	".kk.kPPPPk.kk.",
	"....kk..kk....",
	"....kk..kk....",
}

-- Draws a 24x24 pixel-art building icon inside `parent`.
function PixelArt.drawBuilding(parent: Instance, buildingId: string)
	local grid = BUILDING_GRIDS[buildingId]
	if grid ~= nil then
		drawGrid(parent, grid, 2)
	else
		px(parent, 4, 6, 16, 16, Palette.Stone)
	end
end

-- Draws a 32x32 pixel-art collectable item icon inside `parent`.
function PixelArt.drawItem(parent: Instance, itemId: string)
	local grid = ITEM_GRIDS[itemId]
	if grid ~= nil then
		drawGrid(parent, grid, 2)
	else
		px(parent, 6, 6, 20, 20, Palette.Gold)
	end
end

-- Draws a 32x28 pixel-art treasure chest for the Gather centerpiece.
function PixelArt.drawChest(parent: Instance, pixelSize: number?)
	drawGrid(parent, CHEST_GRID, pixelSize or 2)
end

-- Draws a 28x20 pixel-art campfire for the starting settlement.
function PixelArt.drawCampfire(parent: Instance)
	drawGrid(parent, CAMPFIRE_GRID, 2)
end

-- Draws a 20x24 pixel-art tree for the meadow horizon.
function PixelArt.drawTree(parent: Instance)
	drawGrid(parent, TREE_GRID, 2)
end

-- Draws a multi-block pixel-art cloud.
function PixelArt.drawCloud(parent: Instance)
	drawGrid(parent, CLOUD_GRID, 7)
end

-- Draws a pixel-art sun.
function PixelArt.drawSun(parent: Instance)
	drawGrid(parent, SUN_GRID, 6)
end

-- Draws a pixel-art crescent moon.
function PixelArt.drawMoon(parent: Instance)
	drawGrid(parent, MOON_GRID, 6)
end

-- Draws a town villager (12x10 at pixelSize 1, proportional to 24x24 houses).
function PixelArt.drawVillager(parent: Instance)
	drawGrid(parent, VILLAGER_GRID, 1)
end

-- Draws a clickable golden bird (28x16 at pixelSize 2), frame 1 or 2, optional flipX.
function PixelArt.drawBird(parent: Instance, frameIndex: number?, flipX: boolean?)
	local frame = BIRD_FRAMES[if frameIndex == 2 then 2 else 1]
	drawGrid(parent, frame, 2, 0, 0, flipX)
end

-- Draws a clickable wandering merchant (28x26 at pixelSize 2), frame 1 or 2, optional flipX.
function PixelArt.drawMerchant(parent: Instance, frameIndex: number?, flipX: boolean?)
	local frame = MERCHANT_FRAMES[if frameIndex == 2 then 2 else 1]
	drawGrid(parent, frame, 2, 0, 0, flipX)
end

-- Draws a trotting horse and carriage (52x20 at pixelSize 2), frame 1 or 2, optional flipX.
function PixelArt.drawCarriage(parent: Instance, frameIndex: number?, flipX: boolean?)
	local frame = CARRIAGE_FRAMES[if frameIndex == 2 then 2 else 1]
	drawGrid(parent, frame, 2, 0, 0, flipX)
end

-- Draws a towering, swirling tornado hazard (72x72 at pixelSize 4), frame 1 or 2.
function PixelArt.drawTornado(parent: Instance, frameIndex: number?)
	local frame = TORNADO_FRAMES[if frameIndex == 2 then 2 else 1]
	drawGrid(parent, frame, 4)
end

local SOIL_GRID: { string } = {
	"kkkkkkkkkkkk",
	"kbbbbbbbbbbk",
	"kbwwbwwbwwbk",
	"kbbbbbbbbbbk",
	"kbwwbwwbwwbk",
	"kbbbbbbbbbbk",
	"kbwwbwwbwwbk",
	"kbbbbbbbbbbk",
	"kkkkkkkkkkkk",
}

local CROP_STAGE_GRIDS: { [string]: { { string } } } = {
	Wheat = {
		{
			"............",
			"............",
			"............",
			"............",
			"............",
			"............",
			"..d...d..d..",
			"..k...k..k..",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"..l...l..l..",
			"..ml..ml.ml.",
			"..m...m..m..",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"..l...l..l..",
			".ll..ll.ll..",
			"..m...m..m..",
			"..m...m..m..",
			"..M...M..M..",
			"............",
			"............",
		},
		{
			"..G...G..G..",
			".GGG.GGG.GG.",
			"..g...g..g..",
			"..G...G..G..",
			"..g...g..g..",
			"..D...D..D..",
			"..D...D..D..",
			"............",
			"............",
		},
	},
	Clover = {
		{
			"............",
			"............",
			"............",
			"............",
			"............",
			"............",
			"...m....m...",
			"...k....k...",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"...ll..ll...",
			"...m....m...",
			"...M....M...",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"..lll..lll..",
			".lLLl..lLLl.",
			"...m....m...",
			"...M....M...",
			"............",
			"............",
			"............",
		},
		{
			"..ll....ll..",
			".lrrl..lrrl.",
			".lLLlGGllLl.",
			"..ll....ll..",
			"...m....m...",
			"...M....M...",
			"............",
			"............",
			"............",
		},
	},
	GoldenBerry = {
		{
			"............",
			"............",
			"............",
			"............",
			"............",
			"............",
			"....G..G....",
			"....k..k....",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"....l..l....",
			"...ll..ll...",
			"....b..b....",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"...llllll...",
			"..llllllll..",
			"..lLLllLLl..",
			"....bbbb....",
			"....bbbb....",
			"............",
			"............",
		},
		{
			"..llllllll..",
			".lGGllllGGl.",
			".lGrlLLlGrl.",
			"..llGGlGGl..",
			"...lLLLLl...",
			"....bbbb....",
			"....bbbb....",
			"............",
			"............",
		},
	},
}

-- Draws an unknown force raider (28x24 at pixelSize 2).
function PixelArt.drawRaider(parent: Instance)
	drawGrid(parent, RAIDER_GRID, 2)
end

-- Draws a tilled soil plot background (36x27 at pixelSize 3).
function PixelArt.drawSoilPlot(parent: Instance)
	drawGrid(parent, SOIL_GRID, 3)
end

-- Draws a crop at growth stage 1 (seed) through 4 (full-grown plant).
function PixelArt.drawCropStage(parent: Instance, cropId: string, stage: number)
	local stages = CROP_STAGE_GRIDS[cropId] or CROP_STAGE_GRIDS.Wheat
	local clamped = math.clamp(stage, 1, #stages)
	drawGrid(parent, stages[clamped], 3)
end

return PixelArt
