--!strict
-- The full list of client <-> server remotes. The server creates them at startup;
-- the client only fires intents. The server never trusts what a client sends.
--
-- Adding or renaming a remote affects several people: do it in its own small pull request.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

local Remotes = {}

-- Client -> server intents first, then server -> client updates.
-- Client payloads are only requests; the server validates everything.
Remotes.Names = table.freeze({
	Click = "Click", -- no payload. Rate-limited (Config.RateLimits.ClicksPerSecond).
	BuyBuilding = "BuyBuilding", -- (buildingId: string)
	BuyUpgrade = "BuyUpgrade", -- (upgradeId: string)
	OpenPack = "OpenPack", -- (packSourceId: string). Rate-limited (Config.RateLimits.PacksPerSecond).
	Prestige = "Prestige", -- no payload. Only allowed once the collection is complete.
	ClaimWorldEvent = "ClaimWorldEvent", -- (eventId: string). Claims an active bird or merchant.
	GardenAction = "GardenAction", -- ({ Action: "Plant" | "Harvest", Slot: number, CropId: string? })
	TradeAction = "TradeAction", -- ({ Action: "Buy" | "Sell", GoodId: string })

	-- Server -> client.
	StateChanged = "StateChanged", -- (snapshot of the player's own data)
	PackOpened = "PackOpened", -- (result: Types.PackResult), for the reveal sequence
	WorldEventSpawned = "WorldEventSpawned", -- ({ Id: string, Kind: "Bird" | "Merchant" | "Tornado" | "Raid", Duration: number, ClicksRequired: number?, GuardBlocked: boolean? })
	WorldEventClaimed = "WorldEventClaimed", -- ({ Id: string, Kind: string, Amount: number, DestroyedBuildingId: string? })
	SettlementState = "SettlementState", -- (snapshot of frenzy, garden, trade, and milestones)
})

-- Server only: create every remote. Called once by the server bootstrap.
function Remotes.createAll()
	assert(RunService:IsServer(), "Remotes.createAll is server-only")
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in Remotes.Names do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

-- Server and client: get a remote by name (waits until the server has created it).
function Remotes.get(name: string): RemoteEvent
	assert(Remotes.Names[name] ~= nil, `Remotes: unknown remote "{name}"`)
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	return folder:WaitForChild(name) :: RemoteEvent
end

return Remotes
