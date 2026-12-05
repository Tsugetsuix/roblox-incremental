--!strict
-- Server bootstrap. Keep this file small: it only starts systems.
-- Each system lives in its own module in this folder and is started from here.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Clicker/idle game: players do not spawn a 3D character.
Players.CharacterAutoLoads = false

-- Requiring Config runs its startup checks; a broken config stops the server here.
require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Buildings = require(script.Parent.Buildings)
local Click = require(script.Parent.Click)
local Income = require(script.Parent.Income)
local Minigames = require(script.Parent.Minigames)
local Packs = require(script.Parent.Packs)
local PlayerState = require(script.Parent.PlayerState)
local Prestige = require(script.Parent.Prestige)
local SettlementEffects = require(script.Parent.SettlementEffects)
local StateSync = require(script.Parent.StateSync)
local Upgrades = require(script.Parent.Upgrades)
local WorldEvents = require(script.Parent.WorldEvents)

Remotes.createAll()

local function onPlayerAdded(player: Player)
	local data = PlayerState.load(player)
	if data == nil then
		player:Kick("Your data could not be loaded. Please rejoin.")
		return
	end

	StateSync.send(player)
	-- Resend shortly after join in case the client UI connected after PlayerAdded fired.
	task.delay(1, StateSync.send, player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(PlayerState.release)

-- Players who joined before this script ran (can happen in Studio).
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

-- Systems start below this line (step 1 onwards).
Click.start()
Buildings.start()
Upgrades.start()
Income.start()
Packs.start()
Prestige.start()
SettlementEffects.start()
WorldEvents.start()
Minigames.start()
