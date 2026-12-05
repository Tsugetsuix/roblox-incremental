--!strict
-- Client bootstrap. Keep this file small: it only starts UI and input modules.
-- The client never owns currency, inventory, multipliers or pack rolls: it only shows
-- what the server sends (Remotes StateChanged / PackOpened) and fires intents.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Hud = require(script.Parent.Hud)
local TestShop = require(script.Parent.TestShop) -- TEMPORARY until lane C's shop screen

-- Wait until the server has created the remotes before starting anything.
Remotes.get(Remotes.Names.StateChanged)

-- UI and input modules start below this line (step 1 onwards).
Hud.start()
TestShop.start()
