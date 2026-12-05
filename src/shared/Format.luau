--!strict
-- Number formatting with K/M/B/T suffixes. Values never exceed Config.MaxCurrency (1e12 = 1T).

local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T" }
local STEP = 1000 -- one suffix step (a unit, not a balance number)

-- 950 -> "950", 1234 -> "1.2K", 15600 -> "15.6K", 250000 -> "250K", 1e12 -> "1T"
function Format.number(value: number): string
	if value ~= value then
		return "0"
	end

	local sign = if value < 0 then "-" else ""
	local scaled = math.abs(value)
	local tier = 1
	while scaled >= STEP and tier < #SUFFIXES do
		scaled /= STEP
		tier += 1
	end

	local text
	if tier == 1 or scaled >= 100 then
		text = tostring(math.floor(scaled))
	else
		-- One decimal, rounded down so the shown value is never more than the player has.
		text = string.format("%.1f", math.floor(scaled * 10) / 10)
		text = string.gsub(text, "%.0$", "")
	end

	return sign .. text .. SUFFIXES[tier]
end

return Format
