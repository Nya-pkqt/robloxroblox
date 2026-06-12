-- Gère la carte du jeu.
-- La carte est désormais construite à la main dans Studio (MapNaruto, MapPirates, Terrain) :
-- ce service ne crée plus le décor, il calcule seulement où faire apparaître
-- les ennemis (posés sur le terrain grâce à des raycasts) et le point d'apparition des joueurs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Worlds = require(ReplicatedStorage.Shared.Worlds)

local MapService = {}

-- Renvoie la hauteur du sol (terrain uniquement) à cette position, ou nil si eau / vide
local function hauteurDuSol(x: number, z: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }

	local resultat = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -250, 0), params)
	if resultat and resultat.Material ~= Enum.Material.Water then
		return resultat.Position.Y
	end
	return nil
end

-- Place le point d'apparition des joueurs sur la place du village (si elle existe)
local function placerSpawn()
	for _, d in workspace:GetDescendants() do
		if d:IsA("SpawnLocation") then
			return -- il y en a déjà un
		end
	end

	local plaza = workspace:FindFirstChild("MapNaruto") and workspace.MapNaruto:FindFirstChild("PlazaSpawn")
	local position = plaza and plaza.Position + Vector3.new(0, 1, 0) or Vector3.new(0, 5, 0)

	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = position
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Parent = workspace
end

function MapService.construire()
	placerSpawn()

	-- Les emplacements des ennemis : des rangées autour du centre de chaque monde,
	-- posées sur le terrain. Les points dans l'eau ou dans le vide sont ignorés.
	local points = {}
	for _, mondeId in Worlds.Ordre do
		local monde = Worlds.Infos[mondeId]

		for i, ennemi in monde.Ennemis do
			local z = monde.Centre.Z + (i - 2) * 50
			for j = 1, ennemi.Nombre do
				local x = monde.Centre.X - 60 + (j - 1) * (120 / math.max(ennemi.Nombre - 1, 1))
				local sol = hauteurDuSol(x, z)
				if sol then
					table.insert(points, {
						Monde = mondeId,
						Ennemi = ennemi,
						Position = Vector3.new(x, sol + 0.1, z),
					})
				else
					warn("Pas de sol pour " .. ennemi.Nom .. " en (" .. x .. ", " .. z .. ") : point ignoré")
				end
			end
		end
	end

	return points
end

return MapService
