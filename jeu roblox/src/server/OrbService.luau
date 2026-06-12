-- Les socles d'invocation physiques, comme dans Anime Champions Simulator :
-- un piédestal par monde, avec une orbe lumineuse qui flotte au-dessus et le
-- prix affiché. On s'approche et on appuie sur E pour faire un open.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Format = require(ReplicatedStorage.Shared.Format)
local GachaService = require(script.Parent.GachaService)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Worlds = require(ReplicatedStorage.Shared.Worlds)

local OrbService = {}

local DELAI_ENTRE_OPENS = 1.5 -- secondes entre deux opens en restant sur le socle
local derniersOpens = {} -- [joueur] = horodatage du dernier open

local orbes = {} -- liste de { Part, BaseCFrame } pour l'animation de flottement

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

local function creerSocle(mondeId: string, dossier: Folder)
	local monde = Worlds.Infos[mondeId]
	local position = monde.OrbePosition
	if not position then
		return
	end

	local sol = hauteurDuSol(position.X, position.Z) or position.Y
	local couleur = monde.CouleurOrbe or Color3.fromRGB(255, 170, 40)

	-- La base en pierre sur laquelle on marche
	local base = Instance.new("Part")
	base.Name = "Socle" .. mondeId
	base.Shape = Enum.PartType.Cylinder
	base.Size = Vector3.new(1.2, 11, 11)
	base.CFrame = CFrame.new(position.X, sol + 0.6, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	base.Anchored = true
	base.Material = Enum.Material.Slate
	base.Color = Color3.fromRGB(120, 120, 130)
	base.Parent = dossier

	-- L'anneau lumineux autour de la base
	local anneau = Instance.new("Part")
	anneau.Name = "Anneau"
	anneau.Shape = Enum.PartType.Cylinder
	anneau.Size = Vector3.new(0.4, 12.5, 12.5)
	anneau.CFrame = CFrame.new(position.X, sol + 0.3, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	anneau.Anchored = true
	anneau.CanCollide = false
	anneau.Material = Enum.Material.Neon
	anneau.Color = couleur
	anneau.Parent = dossier

	-- L'orbe flottante au-dessus
	local orbe = Instance.new("Part")
	orbe.Name = "Orbe"
	orbe.Shape = Enum.PartType.Ball
	orbe.Size = Vector3.new(3.2, 3.2, 3.2)
	orbe.CFrame = CFrame.new(position.X, sol + 7, position.Z)
	orbe.Anchored = true
	orbe.CanCollide = false
	orbe.Material = Enum.Material.Neon
	orbe.Color = couleur
	orbe.Parent = dossier

	local lumiere = Instance.new("PointLight")
	lumiere.Color = couleur
	lumiere.Range = 24
	lumiere.Brightness = 2
	lumiere.Parent = orbe

	-- Le nom du monde et le prix, au-dessus de l'orbe
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 70)
	gui.StudsOffset = Vector3.new(0, 3.4, 0)
	gui.MaxDistance = 150
	gui.Parent = orbe

	local nom = Instance.new("TextLabel")
	nom.Size = UDim2.fromScale(1, 0.55)
	nom.BackgroundTransparency = 1
	nom.Text = "Open " .. monde.Nom
	nom.Font = Enum.Font.FredokaOne
	nom.TextScaled = true
	nom.TextColor3 = Color3.new(1, 1, 1)
	nom.TextStrokeTransparency = 0.2
	nom.Parent = gui

	local prix = Instance.new("TextLabel")
	prix.Position = UDim2.fromScale(0, 0.55)
	prix.Size = UDim2.fromScale(1, 0.45)
	prix.BackgroundTransparency = 1
	prix.Text = "💰 " .. Format.abreger(monde.CoutOpen) .. " $"
	prix.Font = Enum.Font.FredokaOne
	prix.TextScaled = true
	prix.TextColor3 = Color3.fromRGB(130, 230, 120)
	prix.TextStrokeTransparency = 0.2
	prix.Parent = gui

	table.insert(orbes, { Part = orbe, BaseCFrame = orbe.CFrame })

	-- Onde de choc lumineuse quand un open réussit
	local function effetOuverture()
		local onde = Instance.new("Part")
		onde.Shape = Enum.PartType.Ball
		onde.Size = Vector3.new(1, 1, 1)
		onde.Position = Vector3.new(position.X, sol + 7, position.Z)
		onde.Anchored = true
		onde.CanCollide = false
		onde.Material = Enum.Material.Neon
		onde.Color = couleur
		onde.Transparency = 0.2
		onde.Parent = dossier

		TweenService:Create(onde, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(16, 16, 16),
			Transparency = 1,
		}):Play()
		Debris:AddItem(onde, 0.7)
	end

	-- On s'approche du socle et on appuie sur E pour invoquer
	local invite = Instance.new("ProximityPrompt")
	invite.ActionText = "Open x1"
	invite.ObjectText = monde.Nom .. " — " .. Format.abreger(monde.CoutOpen) .. " $"
	invite.KeyboardKeyCode = Enum.KeyCode.E
	invite.HoldDuration = 0.25 -- on maintient E un petit quart de seconde
	invite.MaxActivationDistance = 14
	invite.RequiresLineOfSight = false
	invite.Parent = orbe

	invite.Triggered:Connect(function(joueur)
		local maintenant = os.clock()
		if maintenant - (derniersOpens[joueur] or 0) < DELAI_ENTRE_OPENS then
			return
		end
		derniersOpens[joueur] = maintenant

		local reponse = GachaService.ouvrir(joueur, mondeId, 1)
		if reponse.Resultats then
			effetOuverture()
		end
		Remotes.getEvent("ResultatsOpen"):FireClient(joueur, reponse)
	end)
end

function OrbService.init()
	local dossier = Instance.new("Folder")
	dossier.Name = "Socles"
	dossier.Parent = workspace

	for _, mondeId in Worlds.Ordre do
		creerSocle(mondeId, dossier)
	end

	Players.PlayerRemoving:Connect(function(joueur)
		derniersOpens[joueur] = nil
	end)

	-- Animation : les orbes flottent et tournent doucement
	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		for _, info in orbes do
			info.Part.CFrame = info.BaseCFrame
				* CFrame.new(0, math.sin(t * 2) * 0.5, 0)
				* CFrame.Angles(0, t % (math.pi * 2), 0)
		end
	end)
end

return OrbService
