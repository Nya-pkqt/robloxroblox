-- Gère les unités équipées : elles flottent autour du joueur
-- et attaquent automatiquement l'ennemi vivant le plus proche.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CharacterBuilder = require(script.Parent.CharacterBuilder)
local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local DpsService = require(script.Parent.DpsService)
local EnemyService = require(script.Parent.EnemyService)
local Models = require(ReplicatedStorage.Shared.Models)
local Rarities = require(ReplicatedStorage.Shared.Rarities)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Units = require(ReplicatedStorage.Shared.Units)

local UnitService = {}

local actives = {} -- [joueur] = liste de { Def, Modele, Tete, ProchaineAttaque }
local dossier = nil

local function nettoyer(joueur: Player)
	local liste = actives[joueur]
	if liste then
		for _, unite in liste do
			unite.Modele:Destroy()
		end
	end
	actives[joueur] = nil
end

local function creerModele(joueur: Player, unitId: string)
	local def = Units.Catalogue[unitId]
	local couleurRarete = Rarities.Infos[def.Rarete].Couleur

	-- Version miniature du personnage (environ moitié de la taille d'un joueur)
	local apparence = {}
	if def.Apparence then
		for cle, valeur in def.Apparence do
			apparence[cle] = valeur
		end
	end
	apparence.Echelle = (apparence.Echelle or 1) * 0.55
	-- Si un modèle R6 existe pour cette unité, on l'utilise (règle de la Direction Artistique).
	-- Une variante Shiny sans modèle propre réutilise celui de son unité de base.
	local dossierModeles = ReplicatedStorage:FindFirstChild("Modeles")
	if dossierModeles then
		apparence.Modele = dossierModeles:FindFirstChild(unitId)
			or (def.Base and dossierModeles:FindFirstChild(def.Base))
	end
	apparence.Mesh = Models.Catalogue[unitId]

	local modele = CharacterBuilder.construire(apparence, false)
	modele.Name = def.Nom

	-- Halo doré pour les variantes Shiny ✨
	if def.Shiny then
		local halo = Instance.new("Highlight")
		halo.FillColor = Color3.fromRGB(255, 215, 80)
		halo.FillTransparency = 0.75
		halo.OutlineColor = Color3.fromRGB(255, 230, 120)
		halo.OutlineTransparency = 0.2
		halo.Parent = modele
	end

	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	local positionDepart = racine and racine.Position + Vector3.new(0, 1, 0) or Vector3.new(0, 5, 0)
	modele:PivotTo(CFrame.new(positionDepart))

	local tete = modele:FindFirstChild("Tete")

	-- Le nom de l'unité, coloré selon sa rareté
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(130, 26)
	gui.StudsOffset = Vector3.new(0, 1.6, 0)
	gui.MaxDistance = 120
	gui.Parent = tete

	local nom = Instance.new("TextLabel")
	nom.Size = UDim2.fromScale(1, 1)
	nom.BackgroundTransparency = 1
	nom.Text = def.Nom
	nom.Font = Enum.Font.FredokaOne
	nom.TextScaled = true
	nom.TextColor3 = couleurRarete
	nom.TextStrokeTransparency = 0.2
	nom.Parent = gui

	modele.Parent = dossier
	return { Def = def, Modele = modele, Tete = tete, CouleurRarete = couleurRarete, ProchaineAttaque = 0 }
end

-- (Re)crée les modèles des unités équipées du joueur
function UnitService.rafraichir(joueur: Player)
	local profil = DataService.profil(joueur)
	if not profil then
		return
	end

	nettoyer(joueur)
	local liste = {}
	for _, uuid in profil.Equipees do
		for _, entree in profil.Unites do
			if entree.Uuid == uuid then
				table.insert(liste, creerModele(joueur, entree.UnitId))
				break
			end
		end
	end
	actives[joueur] = liste
end

local function tirerProjectile(depuis: Vector3, vers: Vector3, couleur: Color3)
	local projectile = Instance.new("Part")
	projectile.Shape = Enum.PartType.Ball
	projectile.Size = Vector3.new(0.9, 0.9, 0.9)
	projectile.Material = Enum.Material.Neon
	projectile.Color = couleur
	projectile.Anchored = true
	projectile.CanCollide = false
	projectile.Position = depuis
	projectile.Parent = dossier

	-- Traînée lumineuse derrière le projectile
	local attache1 = Instance.new("Attachment")
	attache1.Position = Vector3.new(0, 0.35, 0)
	attache1.Parent = projectile
	local attache2 = Instance.new("Attachment")
	attache2.Position = Vector3.new(0, -0.35, 0)
	attache2.Parent = projectile

	local trainee = Instance.new("Trail")
	trainee.Attachment0 = attache1
	trainee.Attachment1 = attache2
	trainee.Color = ColorSequence.new(couleur)
	trainee.Transparency = NumberSequence.new(0.2, 1)
	trainee.Lifetime = 0.18
	trainee.FaceCamera = true
	trainee.Parent = projectile

	TweenService:Create(projectile, TweenInfo.new(0.15), { Position = vers }):Play()
	Debris:AddItem(projectile, 0.35)

	-- Petite explosion colorée à l'impact
	task.delay(0.15, function()
		local impact = Instance.new("Part")
		impact.Shape = Enum.PartType.Ball
		impact.Size = Vector3.new(0.6, 0.6, 0.6)
		impact.Material = Enum.Material.Neon
		impact.Color = couleur
		impact.Transparency = 0.2
		impact.Anchored = true
		impact.CanCollide = false
		impact.Position = vers
		impact.Parent = dossier

		TweenService:Create(impact, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(3.5, 3.5, 3.5),
			Transparency = 1,
		}):Play()
		Debris:AddItem(impact, 0.3)
	end)
end

local function boucle()
	local maintenant = os.clock()
	for joueur, liste in actives do
		local personnage = joueur.Character
		local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
		if not racine then
			continue
		end

		for i, unite in liste do
			-- Position flottante autour du joueur
			local angle = (i - 1) / math.max(#liste, 1) * math.pi * 2
			local decalage =
				Vector3.new(math.cos(angle) * 4.5, -1.2 + math.sin(maintenant * 2 + i) * 0.4, math.sin(angle) * 4.5)
			local actuel = unite.Modele:GetPivot().Position
			local nouveau = actuel:Lerp(racine.Position + decalage, 0.15)

			-- L'unité regarde dans la même direction que le joueur
			local regard = racine.CFrame.LookVector
			local plat = Vector3.new(regard.X, 0, regard.Z)
			if plat.Magnitude > 0.01 then
				unite.Modele:PivotTo(CFrame.lookAt(nouveau, nouveau + plat.Unit))
			else
				unite.Modele:PivotTo(CFrame.new(nouveau))
			end

			-- Attaque automatique
			if maintenant >= unite.ProchaineAttaque then
				local ennemi = EnemyService.plusProche(nouveau, unite.Def.Portee)
				if ennemi then
					unite.ProchaineAttaque = maintenant + unite.Def.Vitesse
					tirerProjectile(unite.Tete.Position, ennemi.PositionCentre, unite.CouleurRarete)
					EnemyService.infligerDegats(ennemi, unite.Def.Degats, joueur)
					DpsService.enregistrer(joueur, unite.Def.Degats)
				end
			end
		end
	end
end

local function surNouveauJoueur(joueur: Player)
	joueur.CharacterAdded:Connect(function()
		-- On attend que le profil soit chargé avant de faire apparaître les unités
		task.spawn(function()
			local debut = os.clock()
			while not DataService.profil(joueur) and os.clock() - debut < 10 do
				task.wait(0.2)
			end
			UnitService.rafraichir(joueur)
		end)
	end)
end

function UnitService.init()
	dossier = Instance.new("Folder")
	dossier.Name = "Unites"
	dossier.Parent = workspace

	Players.PlayerAdded:Connect(surNouveauJoueur)
	Players.PlayerRemoving:Connect(nettoyer)
	for _, joueur in Players:GetPlayers() do
		surNouveauJoueur(joueur)
		if joueur.Character then
			task.spawn(function()
				local debut = os.clock()
				while not DataService.profil(joueur) and os.clock() - debut < 10 do
					task.wait(0.2)
				end
				UnitService.rafraichir(joueur)
			end)
		end
	end

	-- Le client demande à équiper / déséquiper une unité
	Remotes.getFunction("Equiper").OnServerInvoke = function(joueur, uuid)
		local profil = DataService.profil(joueur)
		if not profil or typeof(uuid) ~= "string" then
			return { Erreur = "Profil non chargé" }
		end

		local index = table.find(profil.Equipees, uuid)
		if index then
			-- Déjà équipée : on la retire
			table.remove(profil.Equipees, index)
		else
			-- Vérifier que le joueur possède bien cette unité
			local possedee = false
			for _, entree in profil.Unites do
				if entree.Uuid == uuid then
					possedee = true
					break
				end
			end
			if not possedee then
				return { Erreur = "Unité introuvable" }
			end
			if #profil.Equipees >= Config.MaxUnitesEquipees then
				return { Erreur = "Maximum " .. Config.MaxUnitesEquipees .. " unités équipées !" }
			end
			table.insert(profil.Equipees, uuid)
		end

		UnitService.rafraichir(joueur)
		DataService.notifier(joueur)
		return { Ok = true }
	end

	RunService.Heartbeat:Connect(boucle)
end

return UnitService
