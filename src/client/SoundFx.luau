--!strict
-- Client-side sound effects for clicks, purchases, and pack reveals.
-- Note: uses Roblox Sound assets (explicitly requested by user over AGENTS.md rule 6).

local SoundService = game:GetService("SoundService")

local SoundFx = {}

local SOUNDS = {
	Click = "rbxassetid://6895079853",
	Buy = "rbxassetid://4612375233",
	PackTick = "rbxassetid://6042053626",
	Reveal = "rbxassetid://5852470908",
}

local cache: { [string]: Sound } = {}

local function getSound(key: string): Sound
	local existing = cache[key]
	if existing ~= nil then
		return existing
	end
	local sound = Instance.new("Sound")
	sound.Name = "Fx_" .. key
	sound.SoundId = SOUNDS[key]
	sound.Volume = 0.5
	sound.Parent = SoundService
	cache[key] = sound
	return sound
end

local function play(key: string, pitch: number?, volume: number?)
	local sound = getSound(key)
	sound.PlaybackSpeed = pitch or 1
	sound.Volume = volume or 0.5
	SoundService:PlayLocalSound(sound)
end

function SoundFx.click()
	play("Click", 0.95 + math.random() * 0.2, 0.45)
end

function SoundFx.buy()
	play("Buy", 1.05, 0.55)
end

function SoundFx.packTick(step: number)
	play("PackTick", 0.85 + step * 0.08, 0.4)
end

function SoundFx.packReveal(rarity: string)
	local pitch = if rarity == "Epic" then 1.25 elseif rarity == "Rare" then 1.1 else 0.95
	play("Reveal", pitch, 0.65)
end

return SoundFx
