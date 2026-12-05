--!strict
-- The one fixed colour palette. Pixel-styled, warm settlement tones (Hearth and Hamlet as the tonal reference).
-- UI and plot Parts use ONLY these colours. Add a colour here rather than writing Color3 values elsewhere.

local rgb = Color3.fromRGB

local Palette = {
	-- Base UI
	Ink = rgb(43, 33, 28), -- outlines, darkest text
	Bark = rgb(94, 64, 46), -- panel borders, wood
	Clay = rgb(156, 98, 66), -- buttons, roofs
	Parchment = rgb(240, 222, 182), -- panel backgrounds
	ParchmentDark = rgb(214, 189, 140), -- panel shading, gradients
	Cream = rgb(252, 244, 222), -- light text, highlights

	-- Nature
	Moss = rgb(104, 140, 72), -- confirm, grass
	MossDark = rgb(66, 96, 48),
	Water = rgb(84, 134, 160), -- info
	Stone = rgb(128, 124, 118), -- disabled, rock

	-- Feedback
	Gold = rgb(232, 182, 64), -- currency
	Ember = rgb(204, 84, 58), -- warnings, cannot afford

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
