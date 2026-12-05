--!strict
-- Owner: lane A. Building and upgrade names, and shop text. Keys are "Shop.<Key>".
-- Names are looked up by Id: Strings.get("Shop.Building." .. id), Strings.get("Shop.Upgrade." .. id).
-- PLACEHOLDER wording.

return {
	["Building.Hut"] = "Hut",
	["Building.Farm"] = "Farm",
	["Building.Workshop"] = "Workshop",
	["Building.Tavern"] = "Tavern",
	["Building.Market"] = "Market",
	["Building.Guard"] = "Town Guard",
	["Building.Mill"] = "Mill",
	["Building.Smithy"] = "Smithy",
	["Building.Granary"] = "Granary",
	["Building.Lighthouse"] = "Lighthouse",

	["Upgrade.SharperTools"] = "Sharper Tools",
	["Upgrade.SturdyHuts"] = "Sturdy Huts",
	["Upgrade.RichSoil"] = "Rich Soil",
	["Upgrade.BetterBenches"] = "Better Benches",
	["Upgrade.FinerAle"] = "Finer Ale",
	["Upgrade.BusierStalls"] = "Busier Stalls",
	["Upgrade.TownCharter"] = "Town Charter",
	["Upgrade.GoldenRake"] = "Golden Rake",
	["Upgrade.EnchantedGloves"] = "Enchanted Gloves",
	["Upgrade.GoldenPlough"] = "Golden Plough",
	["Upgrade.HarvestMoon"] = "Harvest Moon",

	-- What an upgrade does, by effect kind.
	["Effect.ClickMultiplier"] = "x{value} per click",
	["Effect.BuildingMultiplier"] = "x{value} {building} income",
	["Effect.IncomeMultiplier"] = "x{value} all income",

	Bought = "Bought",

	-- HUD shop card (client/Hud.luau).
	Heading = "Buildings",
	OwnedBadge = "x{owned}",
	BuyButton = "Buy  -  {cost}",
	IncomeEach = "+{rate}/s each",
}
