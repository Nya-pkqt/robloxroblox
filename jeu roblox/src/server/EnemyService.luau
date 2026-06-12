-- Gère les ennemis : apparition, barre de vie, dégâts (avec textes flottants),
-- mort animée (fondu + nuage de fumée), récompense et réapparition en fondu.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CharacterBuilder = require(script.Parent.CharacterBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local Format = require(ReplicatedStorage.Shared.Format)
local Models = require(ReplicatedStorage.Shared.Models)

local EnemyService = {}

local ennemis = {} -- liste des états de chaque ennemi
local dossierEffets = nil
local rng = Random.new()

local function majBarre(etat)
	local ratio = math.clamp(etat.PV / etat.Def.PV, 0, 1)
	etat.Barre.Size = UDim2.fromScale(ratio, 1)
	etat.LabelPV.Text = Format.abreger(etat.PV) .. " PV"
end

-- Texte qui monte en flottant puis disparaît (dégâts, argent gagné...)
local function texteFlottant(position, texte, couleur, largeur)
	local support = Instance.new("Part")
	support.Size = Vector3.new(0.2, 0.2, 0.2)
	support.Transparency = 1
	support.Anchored = true
	support.CanCollide = false
	support.Position = position
	support.Parent = dossierEffets

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(largeur or 110, 36)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 160
	gui.Parent = support

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = texte
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = couleur
	label.TextStrokeTransparency = 0.2
	label.Parent = gui

	TweenService:Create(support, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = position + Vector3.new(rng:NextNumber(-1.5, 1.5), 4.5, 0),
	}):Play()
	TweenService:Create(label, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	Debris:AddItem(support, 0.85)
end

-- Petit nuage de fumée quand un ennemi meurt
local function poufDeFumee(position)
	for _ = 1, 4 do
		local boule = Instance.new("Part")
		boule.Shape = Enum.PartType.Ball
		boule.Size = Vector3.new(1.5, 1.5, 1.5)
		boule.Color = Color3.fromRGB(200, 200, 205)
		boule.Transparency = 0.3
		boule.Anchored = true
		boule.CanCollide = false
		boule.Position = position
			+ Vector3.new(rng:NextNumber(-1.5, 1.5), rng:NextNumber(-1, 1.5), rng:NextNumber(-1.5, 1.5))
		boule.Parent = dossierEffets

		TweenService:Create(boule, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(4.5, 4.5, 4.5),
			Transparency = 1,
			Position = boule.Position + Vector3.new(0, 1.5, 0),
		}):Play()
		Debris:AddItem(boule, 0.5)
	end
end

local function creerEnnemi(point, dossier)
	local def = point.Ennemi

	-- Apparence + éventuel modèle R6 associé à cet ennemi
	local apparence = {}
	if def.Apparence then
		for cle, valeur in def.Apparence do
			apparence[cle] = valeur
		end
	end
	local dossierModeles = ReplicatedStorage:FindFirstChild("Modeles")
	apparence.Modele = dossierModeles and dossierModeles:FindFirstChild(def.Id)
	apparence.Mesh = Models.Catalogue[def.Id]

	-- Le personnage de l'ennemi, construit selon son apparence
	local modele, hauteur = CharacterBuilder.construire(apparence, true)
	modele.Name = def.Nom
	modele:PivotTo(CFrame.new(point.Position))
	modele.Parent = dossier

	local tete = modele:FindFirstChild("Tete")
	local echelle = (def.Apparence and def.Apparence.Echelle) or 1

	-- Barre de vie au-dessus de la tête
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(150, 50)
	gui.StudsOffset = Vector3.new(0, 1.5 * echelle + 1, 0)
	gui.MaxDistance = 200
	gui.Parent = tete

	local nom = Instance.new("TextLabel")
	nom.Size = UDim2.fromScale(1, 0.5)
	nom.BackgroundTransparency = 1
	nom.Text = def.Nom
	nom.Font = Enum.Font.FredokaOne
	nom.TextScaled = true
	nom.TextColor3 = Color3.new(1, 1, 1)
	nom.TextStrokeTransparency = 0.3
	nom.Parent = gui

	local fond = Instance.new("Frame")
	fond.Position = UDim2.fromScale(0, 0.55)
	fond.Size = UDim2.fromScale(1, 0.35)
	fond.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	fond.BorderSizePixel = 0
	fond.Parent = gui

	local barre = Instance.new("Frame")
	barre.Size = UDim2.fromScale(1, 1)
	barre.BackgroundColor3 = Color3.fromRGB(90, 220, 90)
	barre.BorderSizePixel = 0
	barre.Parent = fond

	local labelPV = Instance.new("TextLabel")
	labelPV.Size = UDim2.fromScale(1, 1)
	labelPV.BackgroundTransparency = 1
	labelPV.Font = Enum.Font.FredokaOne
	labelPV.TextScaled = true
	labelPV.TextColor3 = Color3.new(1, 1, 1)
	labelPV.Parent = fond

	-- On retient chaque morceau du corps pour les animations de mort/réapparition
	local morceaux = {}
	for _, p in modele:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(morceaux, { Part = p, Transparence = p.Transparency, Collision = p.CanCollide })
		end
	end

	local etat = {
		Def = def,
		PV = def.PV,
		Vivant = true,
		PositionCentre = point.Position + Vector3.new(0, hauteur * 0.55, 0),
		Morceaux = morceaux,
		Gui = gui,
		Barre = barre,
		LabelPV = labelPV,
	}
	majBarre(etat)
	table.insert(ennemis, etat)
end

-- Réapparition en fondu
local function reapparaitre(etat)
	etat.PV = etat.Def.PV
	etat.Vivant = true
	for _, morceau in etat.Morceaux do
		morceau.Part.CanCollide = morceau.Collision
		morceau.Part.Transparency = 1
		TweenService:Create(morceau.Part, TweenInfo.new(0.3), { Transparency = morceau.Transparence }):Play()
	end
	etat.Gui.Enabled = true
	majBarre(etat)
end

-- Renvoie l'ennemi vivant le plus proche d'une position, dans la portée donnée
function EnemyService.plusProche(position: Vector3, portee: number)
	local meilleur, meilleureDistance = nil, nil
	for _, etat in ennemis do
		if etat.Vivant then
			local distance = (etat.PositionCentre - position).Magnitude
			if distance <= portee and (not meilleureDistance or distance < meilleureDistance) then
				meilleur = etat
				meilleureDistance = distance
			end
		end
	end
	return meilleur
end

function EnemyService.infligerDegats(etat, degats: number, joueur: Player)
	if not etat.Vivant then
		return
	end

	etat.PV -= degats

	-- Le montant des dégâts flotte au-dessus de l'ennemi
	texteFlottant(
		etat.PositionCentre + Vector3.new(rng:NextNumber(-1, 1), 1, 0),
		"-" .. Format.abreger(degats),
		Color3.fromRGB(255, 200, 60)
	)

	if etat.PV <= 0 then
		etat.PV = 0
		etat.Vivant = false
		etat.Gui.Enabled = false

		-- Mort animée : le corps s'efface en fondu dans un nuage de fumée
		for _, morceau in etat.Morceaux do
			morceau.Part.CanCollide = false
			TweenService:Create(morceau.Part, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		end
		poufDeFumee(etat.PositionCentre)

		-- La récompense, en vert et bien visible
		DataService.ajouterArgent(joueur, etat.Def.Recompense)
		texteFlottant(
			etat.PositionCentre + Vector3.new(0, 2.5, 0),
			"+" .. Format.abreger(etat.Def.Recompense) .. " $",
			Color3.fromRGB(120, 230, 110),
			140
		)

		task.delay(Config.DelaiReapparitionEnnemi, reapparaitre, etat)
	end
	majBarre(etat)
end

function EnemyService.init(points)
	local dossier = Instance.new("Folder")
	dossier.Name = "Ennemis"
	dossier.Parent = workspace

	dossierEffets = Instance.new("Folder")
	dossierEffets.Name = "EffetsCombat"
	dossierEffets.Parent = workspace

	for _, point in points do
		creerEnnemi(point, dossier)
	end
end

return EnemyService
