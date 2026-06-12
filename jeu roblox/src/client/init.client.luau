-- Point d'entrée du client : crée l'interface et écoute le serveur
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(script.Hud)
local Inventaire = require(script.Inventaire)
local MenuOpen = require(script.MenuOpen)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local ecran = Instance.new("ScreenGui")
ecran.Name = "SimulateurUI"
ecran.ResetOnSpawn = false
ecran.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

MenuOpen.init(ecran)
Inventaire.init(ecran)
Hud.init(ecran, MenuOpen.basculer, Inventaire.basculer)

-- On récupère le profil au démarrage, puis à chaque mise à jour
local profil = Remotes.getFunction("ObtenirProfil"):InvokeServer()
if profil then
	Inventaire.maj(profil)
end

Remotes.getEvent("ProfilMaj").OnClientEvent:Connect(function(nouveauProfil)
	Inventaire.maj(nouveauProfil)
end)

-- Résultats des opens faits sur les socles physiques
Remotes.getEvent("ResultatsOpen").OnClientEvent:Connect(function(reponse)
	MenuOpen.afficherReponse(reponse)
end)

print("✅ Client du simulateur prêt !")
