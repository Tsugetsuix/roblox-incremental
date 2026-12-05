--!strict
-- Shared client-side cache of the latest PlayerData snapshot from StateChanged.
-- Screens subscribe here so they stay in sync without duplicating RemoteEvent listeners.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)

local StateClient = {}

local current: Types.PlayerData? = nil
local listeners: { (data: Types.PlayerData) -> () } = {}

function StateClient.get(): Types.PlayerData?
	return current
end

function StateClient.onChange(callback: (data: Types.PlayerData) -> ())
	table.insert(listeners, callback)
	if current ~= nil then
		callback(current)
	end
end

function StateClient.start()
	Remotes.get(Remotes.Names.StateChanged).OnClientEvent:Connect(function(data: Types.PlayerData)
		current = data
		for _, listener in listeners do
			listener(data)
		end
	end)
end

return StateClient
