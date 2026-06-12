-- Le menu d'invocation : choisir un monde, voir les chances,
-- et faire des opens x1 ou x10.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Format = require(ReplicatedStorage.Shared.Format)
local Rarities = require(ReplicatedStorage.Shared.Rarities)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UIKit = require(script.Parent.UIKit)
local Units = require(ReplicatedStorage.Shared.Units)
local Worlds = require(ReplicatedStorage.Shared.Worlds)

local MenuOpen = {}

local ecranRef = nil
local cadre = nil
local mondeActuel = "Monde1"
local ongletBoutons = {}
local labelCout = nil
local labelMessage = nil
local enCours = false

local function majAffichage()
	local monde = Worlds.Infos[mondeActuel]
	labelCout.Text = "Coût : " .. Format.abreger(monde.CoutOpen) .. " $ par open"
	for mondeId, bouton in ongletBoutons do
		bouton.BackgroundColor3 = (mondeId == mondeActuel) and Color3.fromRGB(255, 170, 40)
			or Color3.fromRGB(70, 70, 90)
	end
end

local function afficherMessage(texte: string)
	labelMessage.Text = texte
	task.delay(2.5, function()
		if labelMessage.Text == texte then
			labelMessage.Text = ""
		end
	end)
end

-- Affiche les unités obtenues après un open
local function afficherResultats(resultats)
	local fenetre, contenu = UIKit.fenetre(ecranRef, "🎉 Résultats de l'open", UDim2.fromOffset(540, 420))
	fenetre.ZIndex = 5
	fenetre.Visible = true

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -56)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 6
	scroll.Parent = contenu

	local grille = Instance.new("UIGridLayout")
	grille.CellSize = UDim2.fromOffset(160, 70)
	grille.CellPadding = UDim2.fromOffset(8, 8)
	grille.Parent = scroll

	for i, entree in resultats do
		local def = Units.Catalogue[entree.UnitId]
		local rarete = Rarities.Infos[def.Rarete]

		local carte = Instance.new("TextLabel")
		carte.BackgroundColor3 = rarete.Couleur
		carte.Text = def.Nom .. "\n" .. rarete.Nom .. " ⚔️ " .. Format.abreger(def.Degats)
		carte.Font = Enum.Font.FredokaOne
		carte.TextScaled = true
		carte.TextColor3 = Color3.new(1, 1, 1)
		carte.TextStrokeTransparency = 0.5
		UIKit.coin(carte)

		-- Chaque carte surgit avec un petit rebond, l'une après l'autre
		local echelle = Instance.new("UIScale")
		echelle.Scale = 0
		echelle.Parent = carte
		task.delay(0.07 * (i - 1), function()
			TweenService
				:Create(echelle, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				:Play()
		end)

		carte.Parent = scroll
	end

	local ok = UIKit.bouton(
		contenu,
		"OK !",
		Color3.fromRGB(90, 200, 90),
		UDim2.fromOffset(140, 44),
		UDim2.new(0.5, -70, 1, -48)
	)
	ok.MouseButton1Click:Connect(function()
		fenetre:Destroy()
	end)
end

-- La carte de révélation d'une seule unité : son image 3D qui tourne + son nom,
-- affichée 3 secondes puis retirée automatiquement
local function afficherCarteUnite(entree)
	local def = Units.Catalogue[entree.UnitId]
	if not def then
		return
	end
	local rarete = Rarities.Infos[def.Rarete]

	local carte = Instance.new("Frame")
	carte.AnchorPoint = Vector2.new(0.5, 0.5)
	carte.Position = UDim2.fromScale(0.5, 0.45)
	carte.Size = UDim2.fromOffset(280, 360)
	carte.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	carte.ZIndex = 11
	UIKit.coin(carte, 16)

	local contour = Instance.new("UIStroke")
	contour.Color = def.Shiny and Color3.fromRGB(255, 215, 80) or rarete.Couleur
	contour.Thickness = 4
	contour.Parent = carte

	-- L'image 3D du personnage, qui tourne sur lui-même
	local dossierModeles = ReplicatedStorage:FindFirstChild("Modeles")
	local source = dossierModeles
		and (dossierModeles:FindFirstChild(entree.UnitId) or (def.Base and dossierModeles:FindFirstChild(def.Base)))

	if source then
		local vue = Instance.new("ViewportFrame")
		vue.Size = UDim2.new(1, -20, 1, -110)
		vue.Position = UDim2.fromOffset(10, 10)
		vue.BackgroundTransparency = 1
		vue.Ambient = Color3.fromRGB(200, 200, 200)
		vue.LightColor = Color3.fromRGB(255, 255, 255)
		vue.ZIndex = 12
		vue.Parent = carte

		local clone = source:Clone()
		clone.Parent = vue

		local camera = Instance.new("Camera")
		camera.Parent = vue
		vue.CurrentCamera = camera

		local boite, taille = clone:GetBoundingBox()
		local distance = math.max(taille.X, taille.Y, taille.Z) * 1.6
		task.spawn(function()
			local debut = os.clock()
			while carte.Parent do
				-- la caméra tourne autour du personnage (on démarre face à lui)
				local angle = (os.clock() - debut) * 1.4 + math.pi
				camera.CFrame = CFrame.lookAt(
					boite.Position
						+ Vector3.new(math.sin(angle) * distance, taille.Y * 0.15, math.cos(angle) * distance),
					boite.Position
				)
				task.wait()
			end
		end)
	else
		-- Pas de modèle 3D pour cette unité : un grand "?" à la place
		local inconnu = Instance.new("TextLabel")
		inconnu.Size = UDim2.new(1, -20, 1, -110)
		inconnu.Position = UDim2.fromOffset(10, 10)
		inconnu.BackgroundTransparency = 1
		inconnu.Text = "❓"
		inconnu.Font = Enum.Font.FredokaOne
		inconnu.TextScaled = true
		inconnu.TextColor3 = rarete.Couleur
		inconnu.ZIndex = 12
		inconnu.Parent = carte
	end

	-- Le nom du personnage débloqué
	local nom = Instance.new("TextLabel")
	nom.Position = UDim2.new(0, 10, 1, -95)
	nom.Size = UDim2.new(1, -20, 0, 55)
	nom.BackgroundTransparency = 1
	nom.Text = def.Nom
	nom.Font = Enum.Font.FredokaOne
	nom.TextScaled = true
	nom.TextColor3 = Color3.new(1, 1, 1)
	nom.TextStrokeTransparency = 0.5
	nom.ZIndex = 12
	nom.Parent = carte

	-- Sa rareté et ses dégâts
	local labelRarete = Instance.new("TextLabel")
	labelRarete.Position = UDim2.new(0, 10, 1, -40)
	labelRarete.Size = UDim2.new(1, -20, 0, 30)
	labelRarete.BackgroundTransparency = 1
	labelRarete.Text = rarete.Nom .. "  ⚔️ " .. Format.abreger(def.Degats)
	labelRarete.Font = Enum.Font.FredokaOne
	labelRarete.TextScaled = true
	labelRarete.TextColor3 = rarete.Couleur
	labelRarete.ZIndex = 12
	labelRarete.Parent = carte

	carte.Parent = ecranRef

	-- Halo lumineux qui pulse derrière la carte
	local halo = Instance.new("Frame")
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromScale(0.5, 0.45)
	halo.Size = UDim2.fromOffset(320, 400)
	halo.BackgroundColor3 = contour.Color
	halo.BackgroundTransparency = 0.75
	halo.ZIndex = 10
	UIKit.coin(halo, 28)
	halo.Parent = ecranRef

	task.spawn(function()
		while carte.Parent do
			local pulsation = TweenService:Create(
				halo,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true),
				{ Size = UDim2.fromOffset(360, 440), BackgroundTransparency = 0.88 }
			)
			pulsation:Play()
			pulsation.Completed:Wait()
		end
		halo:Destroy()
	end)

	-- Apparition avec un rebond...
	local echelle = Instance.new("UIScale")
	echelle.Scale = 0
	echelle.Parent = carte
	TweenService:Create(echelle, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()

	-- ... et disparition automatique au bout de 3 secondes
	task.delay(3, function()
		if not carte.Parent then
			return
		end
		local sortie = TweenService:Create(
			echelle,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Scale = 0 }
		)
		sortie:Play()
		sortie.Completed:Wait()
		carte:Destroy()
	end)
end

-- Une seule unité obtenue -> grande carte de révélation ; plusieurs -> la grille
local function reveler(resultats)
	if #resultats == 1 then
		afficherCarteUnite(resultats[1])
	else
		afficherResultats(resultats)
	end
end

-- Cherche la couleur de la meilleure rareté obtenue (et s'il y a un Shiny)
local rangRarete = {}
for i, nomRarete in Rarities.Ordre do
	rangRarete[nomRarete] = i
end

local function couleurDesResultats(resultats)
	local couleur = Rarities.Infos[Rarities.Ordre[1]].Couleur
	local rang = 0
	local shiny = false
	for _, entree in resultats do
		local def = Units.Catalogue[entree.UnitId]
		if def then
			if def.Shiny then
				shiny = true
			end
			local r = rangRarete[def.Rarete] or 1
			if r > rang then
				rang = r
				couleur = Rarities.Infos[def.Rarete].Couleur
			end
		end
	end
	return couleur, shiny
end

-- La grande animation de révélation : l'écran s'assombrit, une orbe colorée
-- pulse de plus en plus vite, flash... et les unités apparaissent !
local animationEnCours = false

local function animationOpen(resultats)
	if animationEnCours then
		reveler(resultats)
		return
	end
	animationEnCours = true

	local couleur, shiny = couleurDesResultats(resultats)
	if shiny then
		couleur = Color3.fromRGB(255, 215, 80) -- doré pour les Shiny ✨
	end

	-- L'écran s'assombrit
	local fond = Instance.new("Frame")
	fond.Size = UDim2.fromScale(1, 1)
	fond.BackgroundColor3 = Color3.new(0, 0, 0)
	fond.BackgroundTransparency = 1
	fond.ZIndex = 10
	fond.Parent = ecranRef
	TweenService:Create(fond, TweenInfo.new(0.25), { BackgroundTransparency = 0.45 }):Play()

	-- L'orbe au centre de l'écran
	local orbe = Instance.new("Frame")
	orbe.AnchorPoint = Vector2.new(0.5, 0.5)
	orbe.Position = UDim2.fromScale(0.5, 0.5)
	orbe.Size = UDim2.fromOffset(0, 0)
	orbe.BackgroundColor3 = couleur
	orbe.ZIndex = 11
	local rond = Instance.new("UICorner")
	rond.CornerRadius = UDim.new(1, 0)
	rond.Parent = orbe
	local lueur = Instance.new("UIStroke")
	lueur.Color = Color3.new(1, 1, 1)
	lueur.Thickness = 4
	lueur.Transparency = 0.4
	lueur.Parent = orbe
	orbe.Parent = ecranRef

	if shiny then
		local texteShiny = Instance.new("TextLabel")
		texteShiny.AnchorPoint = Vector2.new(0.5, 0.5)
		texteShiny.Position = UDim2.new(0.5, 0, 0.5, -120)
		texteShiny.Size = UDim2.fromOffset(300, 50)
		texteShiny.BackgroundTransparency = 1
		texteShiny.Text = "✨ SHINY ! ✨"
		texteShiny.Font = Enum.Font.FredokaOne
		texteShiny.TextScaled = true
		texteShiny.TextColor3 = Color3.fromRGB(255, 230, 120)
		texteShiny.TextStrokeTransparency = 0.2
		texteShiny.ZIndex = 12
		texteShiny.Parent = fond
	end

	local function tween(objet, duree, proprietes)
		local t = TweenService:Create(
			objet,
			TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			proprietes
		)
		t:Play()
		t.Completed:Wait()
	end

	-- L'orbe grossit puis pulse de plus en plus vite (le suspense monte !)
	tween(orbe, 0.3, { Size = UDim2.fromOffset(130, 130) })
	for i, duree in { 0.22, 0.16, 0.1 } do
		tween(orbe, duree, { Size = UDim2.fromOffset(130 + i * 28, 130 + i * 28) })
		tween(orbe, duree, { Size = UDim2.fromOffset(115, 115) })
	end

	-- FLASH !
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.ZIndex = 13
	flash.Parent = ecranRef
	orbe:Destroy()
	TweenService:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	task.delay(0.5, function()
		flash:Destroy()
	end)

	-- Et les unités apparaissent
	reveler(resultats)
	TweenService:Create(fond, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	task.delay(0.45, function()
		fond:Destroy()
	end)

	animationEnCours = false
end

local function ouvrir(nombre: number)
	if enCours then
		return
	end
	enCours = true

	local reponse = Remotes.getFunction("Ouvrir"):InvokeServer(mondeActuel, nombre)
	enCours = false

	if not reponse then
		return
	end
	if reponse.Erreur then
		afficherMessage("❌ " .. reponse.Erreur)
	else
		animationOpen(reponse.Resultats)
	end
end

function MenuOpen.init(ecran: ScreenGui)
	ecranRef = ecran
	local contenu
	cadre, contenu = UIKit.fenetre(ecran, "✨ Invocations", UDim2.fromOffset(480, 440))

	-- Onglets des mondes
	for i, mondeId in Worlds.Ordre do
		local monde = Worlds.Infos[mondeId]
		local bouton = UIKit.bouton(
			contenu,
			monde.Nom,
			Color3.fromRGB(70, 70, 90),
			UDim2.fromOffset(218, 36),
			UDim2.fromOffset((i - 1) * 228, 0)
		)
		bouton.MouseButton1Click:Connect(function()
			mondeActuel = mondeId
			majAffichage()
		end)
		ongletBoutons[mondeId] = bouton
	end

	-- Liste des raretés et de leurs chances
	for i, nomRarete in Rarities.Ordre do
		local rarete = Rarities.Infos[nomRarete]
		local ligne = Instance.new("TextLabel")
		ligne.Size = UDim2.new(1, 0, 0, 24)
		ligne.Position = UDim2.fromOffset(0, 46 + (i - 1) * 26)
		ligne.BackgroundTransparency = 1
		ligne.Text = rarete.Nom .. "  —  " .. rarete.Chance .. " %"
		ligne.Font = Enum.Font.FredokaOne
		ligne.TextScaled = true
		ligne.TextColor3 = rarete.Couleur
		ligne.TextStrokeTransparency = 0.6
		ligne.TextXAlignment = Enum.TextXAlignment.Left
		ligne.Parent = contenu
	end

	labelCout = Instance.new("TextLabel")
	labelCout.Size = UDim2.new(1, 0, 0, 28)
	labelCout.Position = UDim2.fromOffset(0, 232)
	labelCout.BackgroundTransparency = 1
	labelCout.Font = Enum.Font.FredokaOne
	labelCout.TextScaled = true
	labelCout.TextColor3 = Color3.fromRGB(130, 230, 120)
	labelCout.TextXAlignment = Enum.TextXAlignment.Left
	labelCout.Parent = contenu

	labelMessage = Instance.new("TextLabel")
	labelMessage.Size = UDim2.new(1, 0, 0, 26)
	labelMessage.Position = UDim2.fromOffset(0, 264)
	labelMessage.BackgroundTransparency = 1
	labelMessage.Text = ""
	labelMessage.Font = Enum.Font.FredokaOne
	labelMessage.TextScaled = true
	labelMessage.TextColor3 = Color3.fromRGB(255, 90, 90)
	labelMessage.Parent = contenu

	local boutonX1 = UIKit.bouton(
		contenu,
		"Ouvrir x1",
		Color3.fromRGB(90, 200, 90),
		UDim2.new(0.48, 0, 0, 52),
		UDim2.new(0, 0, 1, -56)
	)
	boutonX1.MouseButton1Click:Connect(function()
		ouvrir(1)
	end)

	local boutonX10 = UIKit.bouton(
		contenu,
		"Ouvrir x10",
		Color3.fromRGB(255, 170, 40),
		UDim2.new(0.48, 0, 0, 52),
		UDim2.new(0.52, 0, 1, -56)
	)
	boutonX10.MouseButton1Click:Connect(function()
		ouvrir(10)
	end)

	majAffichage()
end

function MenuOpen.basculer()
	cadre.Visible = not cadre.Visible
	if cadre.Visible then
		majAffichage()
	end
end

-- Affiche la réponse d'un open déclenché par un socle physique :
-- les unités obtenues, ou un petit message d'erreur temporaire
function MenuOpen.afficherReponse(reponse)
	if typeof(reponse) ~= "table" then
		return
	end
	if reponse.Erreur then
		local toast = Instance.new("TextLabel")
		toast.AnchorPoint = Vector2.new(0.5, 1)
		toast.Position = UDim2.new(0.5, 0, 1, -50)
		toast.Size = UDim2.fromOffset(420, 36)
		toast.BackgroundTransparency = 1
		toast.Text = "❌ " .. reponse.Erreur
		toast.Font = Enum.Font.FredokaOne
		toast.TextScaled = true
		toast.TextColor3 = Color3.fromRGB(255, 90, 90)
		toast.TextStrokeTransparency = 0.3
		toast.Parent = ecranRef
		task.delay(2, function()
			toast:Destroy()
		end)
	elseif reponse.Resultats then
		animationOpen(reponse.Resultats)
	end
end

return MenuOpen
