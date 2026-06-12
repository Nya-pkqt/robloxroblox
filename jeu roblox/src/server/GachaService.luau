-- Le système d'invocation ("open") : on dépense de l'argent
-- pour obtenir des unités aléatoires selon les chances de rareté.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local Rarities = require(ReplicatedStorage.Shared.Rarities)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Units = require(ReplicatedStorage.Shared.Units)
local Worlds = require(ReplicatedStorage.Shared.Worlds)

local GachaService = {}

local rng = Random.new()

local function tirerUnite(mondeId: string): string
	local rarete = Rarities.tirer(rng)
	local choix = Units.parMondeEtRarete(mondeId, rarete)

	-- Sécurité : si aucune unité de cette rareté dans ce monde, on descend d'un cran
	local index = table.find(Rarities.Ordre, rarete) or 1
	while #choix == 0 and index > 1 do
		index -= 1
		choix = Units.parMondeEtRarete(mondeId, Rarities.Ordre[index])
	end

	local unitId = choix[rng:NextInteger(1, #choix)]

	-- Chance de transformation en variante Shiny ✨ (Légendaire, Mythique, Secret...)
	local shinyId = Units.varianteShiny(unitId)
	if shinyId and rng:NextNumber() < Config.ChanceShiny then
		return shinyId
	end
	return unitId
end

-- Fait un open pour un joueur (utilisé par le menu ET par les socles physiques)
function GachaService.ouvrir(joueur: Player, mondeId: string, nombre: number?)
	nombre = (nombre == 10) and 10 or 1
	local monde = Worlds.Infos[mondeId]
	local profil = DataService.profil(joueur)
	if not (monde and profil) then
		return { Erreur = "Profil non chargé" }
	end

	local cout = monde.CoutOpen * nombre
	if profil.Argent < cout then
		return { Erreur = "Pas assez d'argent ! (coût : " .. cout .. "$)" }
	end

	DataService.ajouterArgent(joueur, -cout)

	local resultats = {}
	for _ = 1, nombre do
		local unitId = tirerUnite(mondeId)
		local entree = DataService.ajouterUnite(joueur, unitId)
		table.insert(resultats, entree)
	end

	DataService.notifier(joueur)
	return { Resultats = resultats }
end

function GachaService.init()
	Remotes.getFunction("Ouvrir").OnServerInvoke = function(joueur, mondeId, nombre)
		return GachaService.ouvrir(joueur, mondeId, nombre)
	end
end

return GachaService
