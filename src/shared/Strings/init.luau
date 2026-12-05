--!strict
-- All player-facing English text, in one place, ready to move into a LocalizationTable later.
--
-- Each feature keeps its strings in its own file in this folder (Common, Shop, Packs, ...),
-- so people don't edit the same file. Keys must be unique across all files: this module
-- combines them and errors on a duplicate key at startup.
--
-- Usage: Strings.get("Common.Currency")  or  Strings.format("Common.CostLabel", { cost = "1.2K" })

local Strings = {}

local all: { [string]: string } = {}

for _, child in script:GetChildren() do
	if child:IsA("ModuleScript") then
		local entries = (require :: any)(child) :: { [string]: string }
		for key, text in entries do
			local fullKey = `{child.Name}.{key}`
			assert(all[fullKey] == nil, `Strings: duplicate key "{fullKey}"`)
			all[fullKey] = text
		end
	end
end

function Strings.get(key: string): string
	local text = all[key]
	if text == nil then
		warn(`Strings: missing key "{key}"`)
		return key
	end
	return text
end

-- Replaces {name} placeholders with values from `args`.
function Strings.format(key: string, args: { [string]: string | number }): string
	local text = Strings.get(key)
	return (
		text:gsub("{(%w+)}", function(name: string)
			local value = args[name]
			return if value ~= nil then tostring(value) else "{" .. name .. "}"
		end)
	)
end

return Strings
