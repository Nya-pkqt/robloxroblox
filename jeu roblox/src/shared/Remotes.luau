-- Petit utilitaire pour créer/récupérer les RemoteEvents et RemoteFunctions
-- (la communication entre le serveur et le client)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local function dossier(): Folder
	if RunService:IsServer() then
		local f = ReplicatedStorage:FindFirstChild("Remotes")
		if not f then
			f = Instance.new("Folder")
			f.Name = "Remotes"
			f.Parent = ReplicatedStorage
		end
		return f :: Folder
	end
	return ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Remotes.getEvent(nom: string): RemoteEvent
	local f = dossier()
	if RunService:IsServer() then
		local r = f:FindFirstChild(nom)
		if not r then
			r = Instance.new("RemoteEvent")
			r.Name = nom
			r.Parent = f
		end
		return r :: RemoteEvent
	end
	return f:WaitForChild(nom) :: RemoteEvent
end

function Remotes.getFunction(nom: string): RemoteFunction
	local f = dossier()
	if RunService:IsServer() then
		local r = f:FindFirstChild(nom)
		if not r then
			r = Instance.new("RemoteFunction")
			r.Name = nom
			r.Parent = f
		end
		return r :: RemoteFunction
	end
	return f:WaitForChild(nom) :: RemoteFunction
end

return Remotes
