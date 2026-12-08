--!nonstrict
-- Remotes (§6.4): the only client/server channels. Keeping the names in one
-- module means the server handler and the client controller cannot drift.
--
-- The runtime instances live in `ReplicatedStorage.Remotes`, a sibling of the
-- Rojo-managed `Shared` folder, so nothing the server creates at runtime sits
-- inside a folder Rojo owns.
--
-- P1 remotes only. `RequestEquipFood` (P2) and the purchase/unlock/prompt
-- remotes (P3) are added by those tasks, with their validation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local FOLDER_NAME = "Remotes"

Remotes.Names = {
	-- Client → server
	RequestThrow = "RequestThrow",
	-- Server → thrower
	ThrowRejected = "ThrowRejected",
	-- Server → all clients
	ThrowStarted = "ThrowStarted",
	ThrowResolved = "ThrowResolved",
}

-- The P1 set, in creation order.
Remotes.P1 = {
	Remotes.Names.RequestThrow,
	Remotes.Names.ThrowRejected,
	Remotes.Names.ThrowStarted,
	Remotes.Names.ThrowResolved,
}

local function serverFolder(): Folder
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if folder and folder:IsA("Folder") then
		return folder
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = ReplicatedStorage
	return created
end

-- Server only. Safe to call more than once; creates the P1 set if missing.
-- The server bootstrap owns when this runs (P1-T3), before any client needs it.
function Remotes.createServerRemotes()
	assert(RunService:IsServer(), "Remotes.createServerRemotes is server-only")
	local folder = serverFolder()
	for _, name in ipairs(Remotes.P1) do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
end

function Remotes.getServerRemote(name: string): RemoteEvent
	assert(RunService:IsServer(), "Remotes.getServerRemote is server-only")
	assert(Remotes.Names[name] ~= nil, string.format("Unknown remote %q", tostring(name)))
	local folder = serverFolder()
	local remote = folder:FindFirstChild(name)
	if not remote then
		local created = Instance.new("RemoteEvent")
		created.Name = name
		created.Parent = folder
		remote = created
	end
	assert(remote:IsA("RemoteEvent"), string.format("Remote %q is not a RemoteEvent", name))
	return remote
end

-- Any context. Yields until the server has created the remote.
function Remotes.getClientRemote(name: string): RemoteEvent
	assert(Remotes.Names[name] ~= nil, string.format("Unknown remote %q", tostring(name)))
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
	local remote = folder:WaitForChild(name)
	assert(remote:IsA("RemoteEvent"), string.format("Remote %q is not a RemoteEvent", name))
	return remote
end

return Remotes
