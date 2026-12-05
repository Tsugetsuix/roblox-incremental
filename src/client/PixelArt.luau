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

-- ===== Sprites =====
-- Icons drawn as character grids: easy to read and edit here, and drawn with as few Frames as possible.
-- Items are 16x16 grids at 2 design pixels per pixel (a 32x32 icon); buildings are 12x12 at 2 (24x24).

-- One character per pixel. "." is empty; every other character is a Palette colour.
local SPRITE_COLOURS: { [string]: Color3 } = {
	K = Palette.Ink,
	B = Palette.Bark,
	C = Palette.Clay,
	P = Palette.Parchment,
	D = Palette.ParchmentDark,
	W = Palette.Cream,
	G = Palette.Moss,
	g = Palette.MossDark,
	U = Palette.Water,
	S = Palette.Stone,
	Y = Palette.Gold,
	R = Palette.Ember,
	L = Palette.Rarity.Common,
	E = Palette.Rarity.Epic,
}

local ITEM_GRID = 16
local BUILDING_GRID = 12
local SPRITE_PIXEL = 2 -- design pixels per sprite pixel

-- Collectable items (Config.Items Ids).
local ITEM_SPRITES: { [string]: { string } } = {
	Frog = {
		"................",
		"................",
		"...KKKK..KKKK...",
		"..KWWWKKKKWWWK..",
		"..KWKWGGGGWKWK..",
		"..KGGGGGGGGGGK..",
		".KGGGGGGGGGGGGK.",
		".KGgGGGGGGGGgGK.",
		".KGGKKKKKKKKGGK.",
		".KGGGGGGGGGGGGK.",
		"KGGPPPPPPPPPPGGK",
		"KGgPPPPPPPPPPgGK",
		"KgGGPPPPPPPPGGgK",
		".KgGGGGGGGGGGgK.",
		"KgggKKKKKKKKgggK",
		"KKKK........KKKK",
	},
	FieldMouse = {
		"................",
		".KKK........KKK.",
		"KSCSK......KSCSK",
		"KSCCSK....KSCCSK",
		"KSCCSKKKKKKSCCSK",
		".KSSSSSSSSSSSSK.",
		"..KSSSSSSSSSSK..",
		"..KSKWSSSSWKSK..",
		"..KSKKSSSSKKSK..",
		"KKKLSSSSSSSSLKKK",
		"...KLSSCCSSLK...",
		"....KLLLLLLK....",
		"...KSKLLLLKSK...",
		"..KSSLLLLLLSSK..",
		"..KSSLLLLLLSSK..",
		"...KKKKKKKKKK...",
	},
	Sparrow = {
		"................",
		"................",
		"................",
		".........KKKK...",
		"........KBBBBK..",
		".......KBBBKBBK.",
		".......KBBBBBBKY",
		"......KWWWBBBK..",
		"...KKKBCCWWWK...",
		"..KCBCBCBPPPK...",
		".KCBCBCBPPPPK...",
		"KCCBCBBPPPPK....",
		"KKK.KKKKKKK.....",
		"......K..K......",
		".....KK.KK......",
		"................",
	},
	GardenSnail = {
		"................",
		"................",
		"............K..K",
		"...KKKKK.....KK.",
		"..KCCCCCK...KK..",
		".KCYYYYCCK..KDK.",
		"KCYCCCCYCK.KDDK.",
		"KCYCYYCYCK.KDKDK",
		"KCYCYCCYCK.KDDDK",
		"KCYCCYYCCK.KDDK.",
		"KCCYYYYCKKKDDDK.",
		".KCCCCCKDDDDDDK.",
		"KDDKKKKDDDDDDDK.",
		"KDDDDDDDDDDDDK..",
		".KKKKKKKKKKKKK..",
		"................",
	},
	Hedgehog = {
		"................",
		"................",
		"...K.K.K.K......",
		"..KBKBKBKBK.....",
		".KBBBBBBBBBK....",
		"KBBKBBKBBKBBK...",
		"KBBBBBBBBBBDDK..",
		"KBKBBKBBKBDDDDK.",
		"KBBBBBBBBDDKDDDK",
		"KBBKBBKBBDDDDDDK",
		".KBBBBBBBDDDDDKK",
		".KBBBBBBBBDDDK..",
		"..KKKKKKKKKKK...",
		"...KDK...KDK....",
		"................",
		"................",
	},
	BarnCat = {
		"................",
		".K............K.",
		"KCK..........KCK",
		"KCDK........KDCK",
		"KCDCKKKKKKKKCDCK",
		"KCCCCCCCCCCCCCCK",
		".KCCCCCCCCCCCCK.",
		".KCGKCCCCCCKGCK.",
		".KCGKCCCCCCKGCK.",
		".KCCCCPRRPCCCCK.",
		"..KCCPPPPPPCCK..",
		"...KKPPPPPPKK...",
		"..KCCCCCCCCCCK..",
		".KCCPPPPPPPPCCK.",
		".KCCPPPPPPPPCCK.",
		"..KKKKKKKKKKKK..",
	},
	RedFox = {
		"................",
		"..........K..K..",
		".........KRKKRK.",
		".........KRRRRK.",
		"........KRRKRRRK",
		"........KRRRRWWK",
		"........KRRWWWKK",
		".KKK...KRRRWWK..",
		"KRRRK.KRRRRWK...",
		"KRRRRKRRRRRWK...",
		"KWRRRKRRRRRRK...",
		"KWWRRKRRRRRRK...",
		".KWWRRKRRRRRK...",
		"..KKKKKRKKRK....",
		"......KK.KK.....",
		"................",
	},
	BarnOwl = {
		"..KK........KK..",
		".KCCKKKKKKKKCCK.",
		".KCWWWWWWWWWWCK.",
		"KCWWWWWWWWWWWWCK",
		"KCWKKWWWWWWKKWCK",
		"KCWKYWWWWWWYKWCK",
		"KCWWWWWKKWWWWWCK",
		"KCCWWWWKKWWWWCCK",
		"KCCCWWWYYWWWCCCK",
		"KCPCCWWWWWWCCPCK",
		"KCPPCCPPPPCCPPCK",
		"KCCPPPPPPPPPPCCK",
		".KCCPPPPPPPPCCK.",
		".KCCCPPPPPPCCCK.",
		"..KKKKKKKKKKKK..",
		"...KYK....KYK...",
	},
	GoldenStag = {
		"..........K.K...",
		".........KBKBK..",
		"..........KBK.K.",
		"...........KBKBK",
		"...........KKBK.",
		"..........KYYK..",
		"..........KYKYK.",
		"..........KYYYYK",
		".KKKKKKKKKYYYKKK",
		"KYYYYYYYYYYYYK..",
		"KYYYYYYYYYYYK...",
		"KYWWWWWWWYYYK...",
		".KYKKKKKKKYK....",
		".KYK....KYK.....",
		".KBK....KBK.....",
		".KK.....KK......",
	},
	MillBlueprint = {
		"................",
		".KKKKKKKKKKKKK..",
		".KUUUUUUUUUUUKK.",
		".KUWUUUUUUUWUUKK",
		".KUUWUUUUUWUUUUK",
		".KUUUWUUUWUUUUUK",
		".KUUUUWWWUUUUUUK",
		".KUUUWWUWWUUUUUK",
		".KUUWUWUWUWUUUUK",
		".KUWUUWUWUUWUUUK",
		".KUUUUWUWUUUUUUK",
		".KUUUUWUWUUUUUUK",
		".KUUUWWWWWUUUUUK",
		".KUUUUUUUUUUUUUK",
		".KKKKKKKKKKKKKKK",
		"................",
	},
	SmithyBlueprint = {
		"................",
		".KKKKKKKKKKKKK..",
		".KUUUUUUUUUUUKK.",
		".KUUUUUUUUUUUUKK",
		".KUUUUUUUUUUUUUK",
		".KUWWWWWWWWUUUUK",
		".KUWUUUUUUWWUUUK",
		".KUWWWWWWWWUUUUK",
		".KUUUWUUWUUUUUUK",
		".KUUUWUUWUUUUUUK",
		".KUUWWWWWWUUUUUK",
		".KUUWUUUUWUUUUUK",
		".KUUWWWWWWUUUUUK",
		".KUUUUUUUUUUUUUK",
		".KKKKKKKKKKKKKKK",
		"................",
	},
	GranaryBlueprint = {
		"................",
		".KKKKKKKKKKKKK..",
		".KUUUUUUUUUUUKK.",
		".KUUUUWWWWUUUUKK",
		".KUUUWUUUUWUUUUK",
		".KUUWUUUUUUWUUUK",
		".KUUWWWWWWWWUUUK",
		".KUUWUUUUUUWUUUK",
		".KUUWUWWWWUWUUUK",
		".KUUWUWUUWUWUUUK",
		".KUUWUWUUWUWUUUK",
		".KUUWUWUUWUWUUUK",
		".KUUWWWWWWWWUUUK",
		".KUUUUUUUUUUUUUK",
		".KKKKKKKKKKKKKKK",
		"................",
	},
	LighthouseBlueprint = {
		"................",
		".KKKKKKKKKKKKK..",
		".KUUUUUUUUUUUKK.",
		".KUWUUUWWUUUWUKK",
		".KUUWUWUUWUWUUUK",
		".KUUUUWWWWUUUUUK",
		".KUUUUWUUWUUUUUK",
		".KUUUUWWWWUUUUUK",
		".KUUUWUUUUWUUUUK",
		".KUUUWWWWWWUUUUK",
		".KUUUWUUUUWUUUUK",
		".KUUWUUUUUUWUUUK",
		".KUWWWWWWWWWWUUK",
		".KUUUUUUUUUUUUUK",
		".KKKKKKKKKKKKKKK",
		"................",
	},
	GoldenRake = {
		"................",
		"............KK..",
		"...........KBK..",
		"..........KBK...",
		".........KBK....",
		"........KBK.....",
		".......KBK......",
		"......KBK.......",
		".....KBK........",
		"..KKKYKK........",
		".KYYYYYYK.......",
		"KYYKYYKYYK......",
		"KYK.KYK.KYK.....",
		"KYK.KYK.KYK.....",
		".K...K...K......",
		"................",
	},
	EnchantedGloves = {
		".E..............",
		"EWE.............",
		".E..KK.KK.KK....",
		"...KCCKCCKCCK...",
		"...KCCKCCKCCKK..",
		"...KCCKCCKCCKCK.",
		"...KCCKCCKCCKCK.",
		".KKKCCCCCCCCCCK.",
		"KCCKCCCCCCCCCCK.",
		"KCCCKCCCCCCCCCK.",
		".KCCCCCCCCCCCK..",
		"..KCCCCCCCCCCK..",
		"...KCCCCCCCCK...",
		"...KEEEEEEEEK.E.",
		"...KEWEEWEEEKEWE",
		"...KKKKKKKKKK.E.",
	},
	GoldenPlough = {
		"................",
		"..KK............",
		".KBBK...........",
		"..KBBK..........",
		"...KBBK.........",
		"....KBBK........",
		".....KBBKKKKK...",
		"......KBBBBBBK..",
		".......KBBBBBBK.",
		"........KKYYYYK.",
		"........KYYWYYK.",
		".......KYYWYYK..",
		"......KYYYYYK...",
		".....KYYYYKK....",
		"......KKKK......",
		"................",
	},
	HarvestMoon = {
		"......KKKK......",
		"....KKYYYYKK....",
		"...KYYYYYYWYK...",
		"..KYYCYYYYYWYK..",
		"..KYCCYYYYYYYK..",
		".KYYYYYYYCYYYYK.",
		".KYYYYYYCCYYYYK.",
		".KYYCYYYYYYYYYK.",
		".KYYYYYYYYYCYYK.",
		"..KYYYYYYYYYYK..",
		"..KYYYYYCYYYYK..",
		"...KYYYYYYYYK...",
		"....KKYYYYKK....",
		"..Y...KKKK...Y..",
		".YgY..Y..Y..YgY.",
		"..g..YgY.YgY.g..",
	},
}

-- Buildings without a hand-drawn icon below (Config.Buildings Ids).
local BUILDING_SPRITES: { [string]: { string } } = {
	Smithy = {
		"........SS..",
		"........SS..",
		"..CCCCCCSSC.",
		".CCCCCCCCCCC",
		"CCCCCCCCCCCC",
		".SSSSSSSSSS.",
		".SDSSSSSSDS.",
		".SSSRRRRSSS.",
		".SDSRYYRSDS.",
		".SSSRYYRSSS.",
		".SSSRYYRSSS.",
		"BBBBBBBBBBBB",
	},
	Granary = {
		"....CCCC....",
		"...CCCCCC...",
		"..CCCCCCCC..",
		"..PPPPPPPP..",
		"..PDPPPPDP..",
		"..PPPPPPPP..",
		"..PDPPPPDP..",
		"..PPPPPPPP..",
		"..PDBBBBDP..",
		"..PPBYYBPP..",
		"..PPBYYBPP..",
		"BBBBBBBBBBBB",
	},
	Lighthouse = {
		"....YYYY....",
		"...KYWWYK...",
		"....CCCC....",
		"....WWWW....",
		"....RRRR....",
		"...WWWWWW...",
		"...RRRRRR...",
		"...WWWWWW...",
		"..RRRRRRRR..",
		"..WWWBBWWW..",
		"..RRRBBRRR..",
		"SSSSSSSSSSSS",
	},
}

-- Fail at startup, not mid-game, if a sprite has the wrong size or an unknown colour.
local function checkSprites(sprites: { [string]: { string } }, grid: number)
	for id, rows in sprites do
		assert(#rows == grid, `PixelArt: sprite "{id}" has {#rows} rows, expected {grid}`)
		for y, row in rows do
			assert(#row == grid, `PixelArt: sprite "{id}" row {y} has {#row} pixels, expected {grid}`)
			for x = 1, #row do
				local char = string.sub(row, x, x)
				assert(
					char == "." or SPRITE_COLOURS[char] ~= nil,
					`PixelArt: sprite "{id}" uses unknown colour "{char}"`
				)
			end
		end
	end
end
checkSprites(ITEM_SPRITES, ITEM_GRID)
checkSprites(BUILDING_SPRITES, BUILDING_GRID)

type Rect = { x: number, y: number, w: number, h: number, char: string }

-- Draws a sprite with one Frame per rectangle: each run of one colour in a row, stretched down
-- over the rows below that have exactly the same run.
local function drawSprite(parent: Instance, rows: { string })
	local function place(rect: Rect)
		px(
			parent,
			rect.x * SPRITE_PIXEL,
			rect.y * SPRITE_PIXEL,
			rect.w * SPRITE_PIXEL,
			rect.h * SPRITE_PIXEL,
			SPRITE_COLOURS[rect.char]
		)
	end

	local open: { [string]: Rect } = {}
	for y, row in rows do
		local nextOpen: { [string]: Rect } = {}
		local x = 1
		while x <= #row do
			local char = string.sub(row, x, x)
			local last = x
			while last < #row and string.sub(row, last + 1, last + 1) == char do
				last += 1
			end
			if char ~= "." then
				local key = `{x}:{last}:{char}`
				local above = open[key]
				if above ~= nil then
					-- Same run directly above: stretch that rectangle down one row.
					above.h += 1
					open[key] = nil
					nextOpen[key] = above
				else
					nextOpen[key] = { x = x - 1, y = y - 1, w = last - x + 1, h = 1, char = char }
				end
			end
			x = last + 1
		end
		for _, rect in open do
			place(rect)
		end
		open = nextOpen
	end
	for _, rect in open do
		place(rect)
	end
end

-- Draws a 24x24 pixel-art building icon inside `parent`.
function PixelArt.drawBuilding(parent: Instance, buildingId: string)
	local sprite = BUILDING_SPRITES[buildingId]
	if sprite ~= nil then
		drawSprite(parent, sprite)
	elseif buildingId == "Hut" then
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
	local sprite = ITEM_SPRITES[itemId]
	if sprite ~= nil then
		drawSprite(parent, sprite)
	else
		px(parent, 6, 6, 20, 20, Palette.Gold)
	end
end

return PixelArt
