--!strict
-- Client bootstrap. Keep this file small: it only starts UI and input modules.
-- The client never owns currency, inventory, multipliers or pack rolls: it only shows
-- what the server sends (Remotes StateChanged / PackOpened) and fires intents.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Collection = require(script.Parent.Collection)
local Hud = require(script.Parent.Hud)
local PackReveal = require(script.Parent.PackReveal)
local Prestige = require(script.Parent.Prestige)
local Shop = require(script.Parent.Shop)
local StateClient = require(script.Parent.StateClient)

-- Wait until the server has created the remotes before starting anything.
Remotes.get(Remotes.Names.StateChanged)

-- UI and input modules start below this line (step 1 onwards).
local shop = Shop.start()
local collection = Collection.start()
PackReveal.start()
Prestige.start()

Hud.start({
	OnToggleShop = function()
		local nextOpen = not shop.IsOpen()
		collection.SetOpen(false)
		shop.SetOpen(nextOpen)
	end,
	OnToggleCollection = function()
		local nextOpen = not collection.IsOpen()
		shop.SetOpen(false)
		collection.SetOpen(nextOpen)
	end,
})

StateClient.start()
