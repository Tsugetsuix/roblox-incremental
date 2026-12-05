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
	w = Palette.WoodLight,
	c = Palette.ClayLight,
	y = Palette.GoldLight,
	d = Palette.GoldDark,
	l = Palette.Leaf,
	k = Palette.LeafDark,
	f = Palette.Flame,
	F = Palette.FlameCore,
	i = Palette.Iron,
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
	Hut = {
		".....KK.....",
		"....KccK....",
		"...KccccK...",
		"..KccccccK..",
		".KCCCCCCCCK.",
		".KKKKKKKKKK.",
		"..KPPPPPPK..",
		"..KPKKPPPK..",
		"..KPKKPBBK..",
		"..KPPPPBBK..",
		"..KPPPPBBK..",
		".KKKKKKKKKK.",
	},
	Farm = {
		".......KKKK.",
		"......KccccK",
		"......KCCCCK",
		"......KPPBBK",
		"......KPBBBK",
		".KYKKYKPBBBK",
		"KYYYYYYKBBBK",
		"KdYYYYdKKKK.",
		".KGGGGGGGGK.",
		"KggggggggggK",
		"KggggggggggK",
		".KKKKKKKKKK.",
	},
	Workshop = {
		".........KK.",
		"........KWWK",
		"..KKKKKKKKWK",
		".KWWWWWWWWWK",
		".KSSSSSSSSSK",
		".KKKKKKKKKKK",
		"..KBBBBBBBK.",
		"..KBFffBBUK.",
		"..KBfRfBBUK.",
		"..KBRRRBBBK.",
		"..KBBBBBBBK.",
		".KKKKKKKKKKK",
	},
	Tavern = {
		"....KKK.....",
		"...KcccK....",
		"..KcccccKKKK",
		".KCCCCCCCCCC",
		".KKKKKKKKKKK",
		"..KPPPPPPPK.",
		"..KPyKPKyPK.",
		"..KPyKPKyPK.",
		"..KPPPBBPPK.",
		"..KPPPBBPPK.",
		"..KPPPBBPPK.",
		".KKKKKKKKKKK",
	},
	Market = {
		"..KKKKKKKK..",
		".KRRRRWWWWK.",
		".KRRRRWWWWK.",
		"KRRRRRKWWWWK",
		"KKKKKKKKKKKK",
		".KBBBBBBBBK.",
		".KBYYYYYYBK.",
		".KBCCRRCCBK.",
		".KBPPPPPPBK.",
		".KBBBBBBBBK.",
		".KBBBBBBBBK.",
		"KKKKKKKKKKKK",
	},
	Mill = {
		".KK......KK.",
		"..KK.KK.KK..",
		"...KKccKK...",
		"....KCCK....",
		"..KKKWWKKK..",
		".KK.KWWK.KK.",
		"KK..KWWK..KK",
		"....KWWK....",
		"...KWWWWK...",
		"...KWWBBK...",
		"...KWWBBK...",
		"..KKKKKKKK..",
	},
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
local function drawSprite(parent: Instance, rows: { string }, pixelSize: number?)
	local size = pixelSize or SPRITE_PIXEL
	local function place(rect: Rect)
		px(parent, rect.x * size, rect.y * size, rect.w * size, rect.h * size, SPRITE_COLOURS[rect.char])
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

local CHEST_SPRITE: { string } = {
	"..KKKKKKKKKKKK..",
	".KBBBBBBBBBBBBK.",
	"KBwwwwwwwwwwwwBK",
	"KBwYYYYYYYYYYwBK",
	"KBwYWWWWWWWWYwBK",
	"KKKKKKKKKKKKKKKK",
	"KBBBYyyyyyyyYBBK",
	"KBBBYKKKKKKYBBBK",
	"KBBBYKYYYYKYBBBK",
	"KBBBYKYddYKYBBBK",
	"KBBBYKKKKKKYBBBK",
	"KBBBBddddddBBBBK",
	"KBBBBBBBBBBBBBBK",
	".KKKKKKKKKKKKKK.",
}

local CAMPFIRE_SPRITE: { string } = {
	".....KK.........",
	"....KFFK...KK...",
	"...KFffFK.KFFK..",
	"...KfRRfK.KffK..",
	"..KfRFFRfKfRRK..",
	"..KfRFFRfKfRRK..",
	".KKRRRRRRRKKK...",
	"KBBBBwwBBBBBwK..",
	".KKKKBBBBKKKK...",
	"..KBBBBBBBBK....",
}

local TREE_SPRITE: { string } = {
	"...KKKK...",
	"..KllllK..",
	".KllWWllK.",
	"KllllllllK",
	"KlKllllKlK",
	"KkkkkkkkkK",
	".KkkkkkkK.",
	"..KKKKKK..",
	"....KBK...",
	"....KBK...",
	"....KBK...",
	"...KKKKK..",
}

local CLOUD_SPRITE: { string } = {
	"....KKKKKK......",
	"..KKWWWWWWKK....",
	".KWWWWWWWWWWKK..",
	"KWWWWWWWWWWWWWK.",
	"KWWWWWWWWWWWWWWK",
	".KPPPPPPPPPPPPK.",
	"..KKKKKKKKKKKK..",
}

local SUN_SPRITE: { string } = {
	".....yy.....",
	"..y..FF..y..",
	"...KyyyyK...",
	"..KyWWWWyK..",
	".KyWWWWWWyK.",
	"yFWWWWWWWWFy",
	"yFWWWWWWWWFy",
	".KyWWWWWWyK.",
	"..KyWWWWyK..",
	"...KyyyyK...",
	"..y..FF..y..",
	".....yy.....",
}

local MOON_SPRITE: { string } = {
	"...KKKKKK...",
	"..KWWWWWWK..",
	".KWWPPPPPPK.",
	"KWWPPKKKK...",
	"KWWPPK......",
	"KWWPPK......",
	".KWWPPKKKK..",
	"..KWWWWWWK..",
	"...KKKKKK...",
}

local VILLAGER_SPRITE: { string } = {
	"...KKKKKK...",
	"..KBBBBBBK..",
	"..KPPPPPPK..",
	"..KPKPPKPK..",
	"..KKGGGGKK..",
	".KDKGGGGKDK.",
	".KDKGGGGKDK.",
	"..KKBBBBKK..",
	"...KK..KK...",
	"...KK..KK...",
}

-- Draws a 32x32 pixel-art collectable item icon inside `parent`.
function PixelArt.drawItem(parent: Instance, itemId: string)
	local sprite = ITEM_SPRITES[itemId]
	if sprite ~= nil then
		drawSprite(parent, sprite)
	else
		px(parent, 6, 6, 20, 20, Palette.Gold)
	end
end

function PixelArt.drawChest(parent: Instance, pixelSize: number?)
	drawSprite(parent, CHEST_SPRITE, pixelSize or 2)
end

function PixelArt.drawCampfire(parent: Instance)
	drawSprite(parent, CAMPFIRE_SPRITE, 2)
end

function PixelArt.drawTree(parent: Instance)
	drawSprite(parent, TREE_SPRITE, 2)
end

function PixelArt.drawCloud(parent: Instance)
	drawSprite(parent, CLOUD_SPRITE, 7)
end

function PixelArt.drawSun(parent: Instance)
	drawSprite(parent, SUN_SPRITE, 6)
end

function PixelArt.drawMoon(parent: Instance)
	drawSprite(parent, MOON_SPRITE, 6)
end

function PixelArt.drawVillager(parent: Instance)
	drawSprite(parent, VILLAGER_SPRITE, 1)
end

-- Garden art (client/Minigames.luau). Soil and crops are 12x9 grids at 3 design px (36x27).
local SOIL_GRID: { string } = {
	"KKKKKKKKKKKK",
	"KBBBBBBBBBBK",
	"KBwwBwwBwwBK",
	"KBBBBBBBBBBK",
	"KBwwBwwBwwBK",
	"KBBBBBBBBBBK",
	"KBwwBwwBwwBK",
	"KBBBBBBBBBBK",
	"KKKKKKKKKKKK",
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
			"..D...D..D..",
			"..K...K..K..",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"..l...l..l..",
			"..Gl..Gl.Gl.",
			"..G...G..G..",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"..l...l..l..",
			".ll..ll.ll..",
			"..G...G..G..",
			"..G...G..G..",
			"..g...g..g..",
			"............",
			"............",
		},
		{
			"..y...y..y..",
			".yyy.yyy.yy.",
			"..Y...Y..Y..",
			"..y...y..y..",
			"..Y...Y..Y..",
			"..d...d..d..",
			"..d...d..d..",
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
			"...G....G...",
			"...K....K...",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"...ll..ll...",
			"...G....G...",
			"...g....g...",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"..lll..lll..",
			".lkkl..lkkl.",
			"...G....G...",
			"...g....g...",
			"............",
			"............",
			"............",
		},
		{
			"..ll....ll..",
			".lWWl..lWWl.",
			".lkklyyllkl.",
			"..ll....ll..",
			"...G....G...",
			"...g....g...",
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
			"....y..y....",
			"....K..K....",
			"............",
		},
		{
			"............",
			"............",
			"............",
			"............",
			"....l..l....",
			"...ll..ll...",
			"....B..B....",
			"............",
			"............",
		},
		{
			"............",
			"............",
			"...llllll...",
			"..llllllll..",
			"..lkkllkkl..",
			"....BBBB....",
			"....BBBB....",
			"............",
			"............",
		},
		{
			"..llllllll..",
			".lyyllllyyl.",
			".lyWlkklyWl.",
			"..llyylyyl..",
			"...lkkkkl...",
			"....BBBB....",
			"....BBBB....",
			"............",
			"............",
		},
	},
}

-- Draws a tilled soil plot background (36x27).
function PixelArt.drawSoilPlot(parent: Instance)
	drawSprite(parent, SOIL_GRID, 3)
end

-- Draws a crop at growth stage 1 (seed) through 4 (full-grown plant).
function PixelArt.drawCropStage(parent: Instance, cropId: string, stage: number)
	local stages = CROP_STAGE_GRIDS[cropId] or CROP_STAGE_GRIDS.Wheat
	drawSprite(parent, stages[math.clamp(stage, 1, #stages)], 3)
end

return PixelArt
