--!strict
-- Packs: opening a pack, duplicate conversion (through Grant) and the pity counter.
--
-- OpenPack follows the remote handler pattern in Click.luau: rate limit, check the data is loaded,
-- validate the payload, pay through the PackSource, grant through Grant, then tell the client
-- (PackOpened with a Types.PackResult for the reveal, then a StateSync snapshot).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Grant = require(script.Parent.Grant)
local Income = require(script.Parent.Income)
local PackSource = require(script.Parent.PackSource)
local PlayerState = require(script.Parent.PlayerState)
local RateLimit = require(script.Parent.RateLimit)
local StateSync = require(script.Parent.StateSync)
local Roll = require(script.Roll)

local Packs = {}

local limiter = RateLimit.new(Config.RateLimits.PacksPerSecond)
local rng = Random.new()

-- The only v1 source: a pack bought with soft currency.
local earnedSource: PackSource.Source = {
	Id = Config.Packs.EarnedSourceId,
	canAcquire = function(player: Player): (boolean, string?)
		local data = PlayerState.get(player)
		if data == nil then
			return false, "NotLoaded"
		end
		if data.Currency < Config.Packs.PackCost then
			return false, "CannotAfford"
		end
		return true, nil
	end,
	acquire = function(player: Player): boolean
		return Grant.spend(player, Config.Packs.PackCost)
	end,
}

local function onOpenPack(player: Player, packSourceId: unknown)
	if not limiter:allow(player) then
		return
	end
	local data = PlayerState.get(player)
	if data == nil then
		return
	end

	-- Validate the payload: must be the Id of a registered pack source.
	if typeof(packSourceId) ~= "string" then
		return
	end
	local source = PackSource.get(packSourceId)
	if source == nil or not source.canAcquire(player) then
		return
	end
	if not source.acquire(player) then
		return
	end

	-- Pay out income up to now at the old rate: a new creature (or upgrade) from this pack can raise
	-- the rate, and it must not earn for time before the player owned it.
	Income.settle(player)

	local item = Roll.pick(data, rng)
	local grant = Grant.apply(player, { Kind = "Item", ItemId = item.Id }, "Pack")

	-- Mercy rule: a duplicate counts up; anything new resets the count to 0.
	if grant.Duplicate then
		data.PityCounter += 1
	else
		data.PityCounter = 0
	end

	local result: Types.PackResult = {
		ItemId = item.Id,
		Duplicate = grant.Duplicate == true,
		CurrencyAwarded = grant.CurrencyAwarded or 0,
	}
	Remotes.get(Remotes.Names.PackOpened):FireClient(player, result)
	StateSync.send(player)
end

function Packs.start()
	PackSource.register(earnedSource)
	Remotes.get(Remotes.Names.OpenPack).OnServerEvent:Connect(onOpenPack)
end

return Packs
