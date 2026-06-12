-- Point d'entrée du serveur : démarre tous les services du jeu
local DataService = require(script.DataService)
local DpsService = require(script.DpsService)
local EnemyService = require(script.EnemyService)
local GachaService = require(script.GachaService)
local MapService = require(script.MapService)
local OrbService = require(script.OrbService)
local UnitService = require(script.UnitService)

DataService.init()
local pointsApparition = MapService.construire()
EnemyService.init(pointsApparition)
UnitService.init()
GachaService.init()
OrbService.init()
DpsService.init()

print("✅ Serveur du simulateur démarré !")
