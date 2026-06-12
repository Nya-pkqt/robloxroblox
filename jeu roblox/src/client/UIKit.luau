-- Petites fonctions pour construire l'interface plus facilement
local UIKit = {}

function UIKit.coin(parent: Instance, rayon: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, rayon or 10)
	c.Parent = parent
end

function UIKit.bouton(parent: Instance, texte: string, couleur: Color3, taille: UDim2, position: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = texte
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = couleur
	b.Size = taille
	b.Position = position
	UIKit.coin(b)
	b.Parent = parent
	return b
end

-- Crée une fenêtre centrée avec un titre et un bouton pour fermer.
-- Renvoie la fenêtre et la zone de contenu.
function UIKit.fenetre(ecran: ScreenGui, titre: string, taille: UDim2): (Frame, Frame)
	local cadre = Instance.new("Frame")
	cadre.AnchorPoint = Vector2.new(0.5, 0.5)
	cadre.Position = UDim2.fromScale(0.5, 0.5)
	cadre.Size = taille
	cadre.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	cadre.Visible = false
	UIKit.coin(cadre, 14)

	local labelTitre = Instance.new("TextLabel")
	labelTitre.Size = UDim2.new(1, -60, 0, 44)
	labelTitre.Position = UDim2.fromOffset(16, 0)
	labelTitre.BackgroundTransparency = 1
	labelTitre.Text = titre
	labelTitre.Font = Enum.Font.FredokaOne
	labelTitre.TextScaled = true
	labelTitre.TextColor3 = Color3.new(1, 1, 1)
	labelTitre.TextXAlignment = Enum.TextXAlignment.Left
	labelTitre.Parent = cadre

	local fermer =
		UIKit.bouton(cadre, "X", Color3.fromRGB(220, 70, 70), UDim2.fromOffset(36, 36), UDim2.new(1, -44, 0, 4))
	fermer.MouseButton1Click:Connect(function()
		cadre.Visible = false
	end)

	local contenu = Instance.new("Frame")
	contenu.Size = UDim2.new(1, -24, 1, -60)
	contenu.Position = UDim2.fromOffset(12, 50)
	contenu.BackgroundTransparency = 1
	contenu.Parent = cadre

	cadre.Parent = ecran
	return cadre, contenu
end

return UIKit
