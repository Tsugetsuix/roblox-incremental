--!strict
-- A per-player rate limiter (token bucket) for remotes.
--
-- Each player has a bucket that holds up to `perSecond` tokens and refills at `perSecond`
-- tokens per second. Each request takes one token; with no token left, the request is dropped.
-- Make one limiter per remote, so the click and pack limits never share a budget.
--
--   local limiter = RateLimit.new(Config.RateLimits.ClicksPerSecond)
--   if not limiter:allow(player) then return end

local Players = game:GetService("Players")

local RateLimit = {}
RateLimit.__index = RateLimit

type Bucket = { Tokens: number, LastRefill: number }

export type Limiter = typeof(setmetatable({} :: { PerSecond: number, Buckets: { [Player]: Bucket } }, RateLimit))

function RateLimit.new(perSecond: number): Limiter
	assert(perSecond > 0, "RateLimit: perSecond must be above 0")
	local self = setmetatable({ PerSecond = perSecond, Buckets = {} }, RateLimit)
	-- Forget players who leave, so the table doesn't grow forever.
	Players.PlayerRemoving:Connect(function(player: Player)
		self.Buckets[player] = nil
	end)
	return self
end

-- Returns true (and uses up one token) if this player may make another request now.
function RateLimit.allow(self: Limiter, player: Player): boolean
	local now = os.clock()
	local bucket = self.Buckets[player]
	if bucket == nil then
		bucket = { Tokens = self.PerSecond, LastRefill = now }
		self.Buckets[player] = bucket
	end

	local refill = (now - bucket.LastRefill) * self.PerSecond
	bucket.Tokens = math.min(self.PerSecond, bucket.Tokens + refill)
	bucket.LastRefill = now

	if bucket.Tokens < 1 then
		return false
	end
	bucket.Tokens -= 1
	return true
end

return RateLimit
