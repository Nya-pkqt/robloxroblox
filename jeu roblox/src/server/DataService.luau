-- Gère les données des joueurs : argent, unités possédées, unités équipées.
-- Sauvegarde automatique via DataStore.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local DataService = {}

local profils = {} -- [joueur] = ses données
local store = nil

local function nouveauProfil()
	return {
		Argent = Config.ArgentDepart,
		Unites = {}, -- liste de { Uuid = ..., UnitId = ... }
		Equipees = {}, -- liste de Uuid
	}
end

local function cle(joueur: Player)
	return "joueur_" .. joueur.UserId
end

local function charger(joueur: Player)
	local donnees = nil
	if store then
		local ok, resultat = pcall(function()
			return store:GetAsync(cle(joueur))
		end)
		if ok then
			donnees = resultat
		else
			warn("Échec du chargement des données de " .. joueur.Name .. " : " .. tostring(resultat))
		end
	end

	local profil = donnees or nouveauProfil()
	profil.Argent = profil.Argent or Config.ArgentDepart
	profil.Unites = profil.Unites or {}
	profil.Equipees = profil.Equipees or {}

	profils[joueur] = profil
	joueur:SetAttribute("Argent", profil.Argent)
end

local function sauvegarder(joueur: Player)
	local profil = profils[joueur]
	if not (profil and store) then
		return
	end
	local ok, erreur = pcall(function()
		store:SetAsync(cle(joueur), profil)
	end)
	if not ok then
		warn("Échec de la sauvegarde de " .. joueur.Name .. " : " .. tostring(erreur))
	end
end

function DataService.profil(joueur: Player)
	return profils[joueur]
end

function DataService.ajouterArgent(joueur: Player, montant: number)
	local profil = profils[joueur]
	if not profil then
		return
	end
	profil.Argent = math.max(0, profil.Argent + montant)
	joueur:SetAttribute("Argent", profil.Argent)
end

function DataService.ajouterUnite(joueur: Player, unitId: string)
	local profil = profils[joueur]
	if not profil then
		return nil
	end
	local entree = { Uuid = HttpService:GenerateGUID(false), UnitId = unitId }
	table.insert(profil.Unites, entree)
	return entree
end

-- Envoie le profil complet au client (pour mettre à jour l'interface)
function DataService.notifier(joueur: Player)
	local profil = profils[joueur]
	if profil then
		Remotes.getEvent("ProfilMaj"):FireClient(joueur, profil)
	end
end

function DataService.init()
	-- Crée tout de suite les canaux de communication pour que le client
	-- ne reste pas bloqué à les attendre
	Remotes.getEvent("ProfilMaj")
	Remotes.getEvent("ResultatsOpen")

	local ok, resultat = pcall(function()
		return DataStoreService:GetDataStore("Simulateur_v1")
	end)
	if ok then
		store = resultat
	else
		warn("⚠️ DataStore indisponible : la sauvegarde est désactivée pour cette session.")
	end

	Players.PlayerAdded:Connect(charger)
	Players.PlayerRemoving:Connect(function(joueur)
		sauvegarder(joueur)
		profils[joueur] = nil
	end)
	for _, joueur in Players:GetPlayers() do
		task.spawn(charger, joueur)
	end

	game:BindToClose(function()
		for _, joueur in Players:GetPlayers() do
			sauvegarder(joueur)
		end
	end)

	-- Sauvegarde automatique toutes les 2 minutes
	task.spawn(function()
		while true do
			task.wait(120)
			for _, joueur in Players:GetPlayers() do
				sauvegarder(joueur)
			end
		end
	end)

	-- Le client demande son profil au démarrage
	Remotes.getFunction("ObtenirProfil").OnServerInvoke = function(joueur)
		local debut = os.clock()
		while not profils[joueur] and os.clock() - debut < 10 do
			task.wait(0.1)
		end
		return profils[joueur]
	end
end

return DataService
