--!strict
-- The one fixed colour palette. Pixel-styled, warm settlement tones (Hearth and Hamlet as the tonal reference).
-- UI and plot Parts use ONLY these colours. Add a colour here rather than writing Color3 values elsewhere.

local rgb = Color3.fromRGB

local Palette = {
	-- Base UI
	Ink = rgb(43, 33, 28), -- outlines, darkest text
	Bark = rgb(94, 64, 46), -- panel borders, wood
	WoodLight = rgb(146, 102, 70), -- warm timber highlights
	Clay = rgb(156, 98, 66), -- buttons, roofs
	ClayLight = rgb(194, 126, 88), -- roof/button highlights
	Parchment = rgb(240, 222, 182), -- panel backgrounds
	ParchmentDark = rgb(214, 189, 140), -- panel shading, gradients
	Cream = rgb(252, 244, 222), -- light text, highlights

	-- Sky & Nature
	SkyTop = rgb(72, 152, 208),
	SkyHorizon = rgb(168, 218, 240),
	Moss = rgb(104, 160, 72), -- confirm, grass
	MossDark = rgb(66, 108, 48),
	Leaf = rgb(88, 148, 64),
	LeafDark = rgb(52, 94, 42),
	Water = rgb(84, 134, 160), -- info
	Stone = rgb(128, 124, 118), -- disabled, rock
	StoneLight = rgb(172, 168, 160),

	-- Feedback & Accents
	Gold = rgb(242, 192, 58), -- currency
	GoldLight = rgb(255, 228, 118),
	GoldDark = rgb(186, 134, 32),
	Ember = rgb(212, 84, 58), -- warnings, cannot afford
	Flame = rgb(244, 142, 48),
	FlameCore = rgb(255, 224, 102),
	Iron = rgb(110, 116, 128),
	IronLight = rgb(164, 172, 186),

	-- Rarity frames (keys match Config Rarity Ids)
	Rarity = {
		Common = rgb(164, 156, 140),
		Rare = rgb(84, 134, 160),
		Epic = rgb(150, 92, 168),
	},

	-- Card frame per item category (keys match Types.Category)
	Category = {
		Building = rgb(156, 98, 66),
		Creature = rgb(104, 140, 72),
		Upgrade = rgb(232, 182, 64),
	},
}

return table.freeze(Palette)
