-- L'affichage permanent à l'écran : argent, DPS + boutons des menus
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Format = require(ReplicatedStorage.Shared.Format)
local UIKit = require(script.Parent.UIKit)

local Hud = {}

function Hud.init(ecran: ScreenGui, surOpen: () -> (), surInventaire: () -> ())
	local joueur = Players.LocalPlayer

	-- Compteur d'argent en haut de l'écran
	local argent = Instance.new("TextLabel")
	argent.AnchorPoint = Vector2.new(0.5, 0)
	argent.Position = UDim2.new(0.5, 0, 0, 10)
	argent.Size = UDim2.fromOffset(220, 46)
	argent.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	argent.Font = Enum.Font.FredokaOne
	argent.TextScaled = true
	argent.TextColor3 = Color3.fromRGB(130, 230, 120)
	UIKit.coin(argent, 12)
	argent.Parent = ecran

	-- Petit "pop" du compteur quand l'argent change
	local echelleArgent = Instance.new("UIScale")
	echelleArgent.Parent = argent

	local function majArgent()
		argent.Text = "💰 " .. Format.abreger(joueur:GetAttribute("Argent") or 0) .. " $"
		echelleArgent.Scale = 1.2
		TweenService:Create(echelleArgent, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
	end
	joueur:GetAttributeChangedSignal("Argent"):Connect(majArgent)
	majArgent()

	-- Compteur de dégâts par seconde, sous l'argent
	local dps = Instance.new("TextLabel")
	dps.AnchorPoint = Vector2.new(0.5, 0)
	dps.Position = UDim2.new(0.5, 0, 0, 62)
	dps.Size = UDim2.fromOffset(180, 34)
	dps.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	dps.Font = Enum.Font.FredokaOne
	dps.TextScaled = true
	dps.TextColor3 = Color3.fromRGB(255, 170, 60)
	UIKit.coin(dps, 10)
	dps.Parent = ecran

	local function majDps()
		dps.Text = "⚔️ DPS : " .. Format.abreger(joueur:GetAttribute("DPS") or 0)
	end
	joueur:GetAttributeChangedSignal("DPS"):Connect(majDps)
	majDps()

	-- Boutons des menus, à gauche
	local boutonOpen = UIKit.bouton(
		ecran,
		"✨ Open",
		Color3.fromRGB(170, 80, 255),
		UDim2.fromOffset(150, 48),
		UDim2.new(0, 15, 0.4, 0)
	)
	boutonOpen.MouseButton1Click:Connect(surOpen)

	local boutonInventaire = UIKit.bouton(
		ecran,
		"🎒 Unités",
		Color3.fromRGB(70, 130, 255),
		UDim2.fromOffset(150, 48),
		UDim2.new(0, 15, 0.4, 58)
	)
	boutonInventaire.MouseButton1Click:Connect(surInventaire)

	-- Petit conseil en bas de l'écran
	local conseil = Instance.new("TextLabel")
	conseil.AnchorPoint = Vector2.new(0.5, 1)
	conseil.Position = UDim2.new(0.5, 0, 1, -8)
	conseil.Size = UDim2.fromOffset(560, 28)
	conseil.BackgroundTransparency = 1
	conseil.Text = "Approche-toi des ennemis : tes unités équipées attaquent toutes seules !"
	conseil.Font = Enum.Font.FredokaOne
	conseil.TextScaled = true
	conseil.TextColor3 = Color3.fromRGB(255, 255, 255)
	conseil.TextStrokeTransparency = 0.4
	conseil.Parent = ecran
end

return Hud
