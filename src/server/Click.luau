--!strict
-- The manual click: a secondary accelerator next to building income.
--
-- This is the pattern every remote handler follows:
--   1. Rate-limit (if the remote has a limit).
--   2. Check the player's data is loaded.
--   3. Validate the payload (the client is never trusted).
--   4. Change data only through Grant.apply / Grant.spend.
--   5. StateSync.send so the client's HUD updates.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Grant = require(script.Parent.Grant)
local PlayerState = require(script.Parent.PlayerState)
local RateLimit = require(script.Parent.RateLimit)
local StateSync = require(script.Parent.StateSync)
local UpgradesEffects = require(script.Parent.UpgradesEffects)

local Click = {}

local limiter = RateLimit.new(Config.RateLimits.ClicksPerSecond)

local function onClick(player: Player)
	-- Over the limit: drop the click silently (an autoclicker gets no reward, no error spam).
	if not limiter:allow(player) then
		return
	end
	local data = PlayerState.get(player)
	if data == nil then
		return
	end
	-- Click has no payload, so there is nothing else to validate.

	local amount = Config.Economy.ClickValue * UpgradesEffects.clickMultiplier(data) * data.PrestigeMultiplier
	Grant.apply(player, { Kind = "Currency", Amount = amount }, "Click")
	StateSync.send(player)
end

function Click.start()
	Remotes.get(Remotes.Names.Click).OnServerEvent:Connect(onClick)
end

return Click
