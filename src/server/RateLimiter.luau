--!strict
-- Token-bucket rate limiter per player. Used to rate-limit Click and OpenPack remotes separately.

local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type RateLimiter = typeof(setmetatable(
	{} :: {
		_rate: number,
		_tokens: { [Player]: number },
		_lastTime: { [Player]: number },
	},
	RateLimiter
))

function RateLimiter.new(maxPerSecond: number): RateLimiter
	assert(maxPerSecond > 0, "RateLimiter: maxPerSecond must be positive")
	return setmetatable({
		_rate = maxPerSecond,
		_tokens = {},
		_lastTime = {},
	}, RateLimiter)
end

function RateLimiter.allow(self: RateLimiter, player: Player): boolean
	local now = os.clock()
	local last = self._lastTime[player]
	local tokens = if last ~= nil
		then math.min(self._rate, (self._tokens[player] or self._rate) + (now - last) * self._rate)
		else self._rate

	self._lastTime[player] = now
	if tokens < 1 then
		self._tokens[player] = tokens
		return false
	end

	self._tokens[player] = tokens - 1
	return true
end

function RateLimiter.clear(self: RateLimiter, player: Player)
	self._tokens[player] = nil
	self._lastTime[player] = nil
end

return RateLimiter
