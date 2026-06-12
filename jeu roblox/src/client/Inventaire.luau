-- L'inventaire : la liste des unités possédées,
-- avec un clic pour équiper / déséquiper.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Rarities = require(ReplicatedStorage.Shared.Rarities)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UIKit = require(script.Parent.UIKit)
local Units = require(ReplicatedStorage.Shared.Units)

local Inventaire = {}

local cadre = nil
local compteur = nil
local scroll = nil
local profilActuel = nil

-- Index de chaque rareté pour pouvoir trier (Secret en premier)
local rangRarete = {}
for i, nom in Rarities.Ordre do
	rangRarete[nom] = i
end

local function surClicUnite(uuid: string)
	local reponse = Remotes.getFunction("Equiper"):InvokeServer(uuid)
	if reponse and reponse.Erreur then
		compteur.Text = "❌ " .. reponse.Erreur
		compteur.TextColor3 = Color3.fromRGB(255, 90, 90)
		task.delay(2, function()
			compteur.TextColor3 = Color3.new(1, 1, 1)
			if profilActuel then
				Inventaire.maj(profilActuel)
			end
		end)
	end
end

function Inventaire.maj(profil)
	profilActuel = profil

	compteur.Text = "Équipées : " .. #profil.Equipees .. " / " .. Config.MaxUnitesEquipees
	compteur.TextColor3 = Color3.new(1, 1, 1)

	-- On efface les anciennes cartes
	for _, enfant in scroll:GetChildren() do
		if enfant:IsA("TextButton") then
			enfant:Destroy()
		end
	end

	-- Tri : les plus rares d'abord, puis les plus fortes
	local liste = table.clone(profil.Unites)
	table.sort(liste, function(a, b)
		local defA, defB = Units.Catalogue[a.UnitId], Units.Catalogue[b.UnitId]
		if rangRarete[defA.Rarete] ~= rangRarete[defB.Rarete] then
			return rangRarete[defA.Rarete] > rangRarete[defB.Rarete]
		end
		return defA.Degats > defB.Degats
	end)

	for _, entree in liste do
		local def = Units.Catalogue[entree.UnitId]
		local rarete = Rarities.Infos[def.Rarete]
		local equipee = table.find(profil.Equipees, entree.Uuid) ~= nil

		local carte = Instance.new("TextButton")
		carte.BackgroundColor3 = rarete.Couleur
		carte.Text = (equipee and "✓ " or "")
			.. def.Nom
			.. "\n"
			.. rarete.Nom
			.. " ⚔️ "
			.. Format.abreger(def.Degats)
		carte.Font = Enum.Font.FredokaOne
		carte.TextScaled = true
		carte.TextColor3 = Color3.new(1, 1, 1)
		carte.TextStrokeTransparency = 0.5
		UIKit.coin(carte)

		if equipee then
			local contour = Instance.new("UIStroke")
			contour.Color = Color3.new(1, 1, 1)
			contour.Thickness = 3
			contour.Parent = carte
		end

		carte.MouseButton1Click:Connect(function()
			surClicUnite(entree.Uuid)
		end)
		carte.Parent = scroll
	end
end

function Inventaire.init(ecran: ScreenGui)
	local contenu
	cadre, contenu = UIKit.fenetre(ecran, "🎒 Mes unités", UDim2.fromOffset(580, 440))

	compteur = Instance.new("TextLabel")
	compteur.Size = UDim2.new(1, 0, 0, 28)
	compteur.BackgroundTransparency = 1
	compteur.Text = "Équipées : 0 / " .. Config.MaxUnitesEquipees
	compteur.Font = Enum.Font.FredokaOne
	compteur.TextScaled = true
	compteur.TextColor3 = Color3.new(1, 1, 1)
	compteur.TextXAlignment = Enum.TextXAlignment.Left
	compteur.Parent = contenu

	scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -36)
	scroll.Position = UDim2.fromOffset(0, 34)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 6
	scroll.Parent = contenu

	local grille = Instance.new("UIGridLayout")
	grille.CellSize = UDim2.fromOffset(170, 80)
	grille.CellPadding = UDim2.fromOffset(10, 10)
	grille.Parent = scroll
end

function Inventaire.basculer()
	cadre.Visible = not cadre.Visible
end

return Inventaire
