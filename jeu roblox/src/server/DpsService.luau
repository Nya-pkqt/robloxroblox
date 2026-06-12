-- Calcule les dégâts par seconde (DPS) de chaque joueur, sur une fenêtre
-- glissante de 5 secondes, et les publie dans l'attribut "DPS" du joueur
-- (le HUD du client l'affiche en direct).
local Players = game:GetService("Players")

local DpsService = {}

local FENETRE = 5 -- secondes prises en compte pour la moyenne

local degatsRecents = {} -- [joueur] = liste de { T = horodatage, Degats = montant }

function DpsService.enregistrer(joueur: Player, degats: number)
	local liste = degatsRecents[joueur]
	if not liste then
		liste = {}
		degatsRecents[joueur] = liste
	end
	table.insert(liste, { T = os.clock(), Degats = degats })
end

function DpsService.init()
	Players.PlayerRemoving:Connect(function(joueur)
		degatsRecents[joueur] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			local maintenant = os.clock()
			for joueur, liste in degatsRecents do
				local total = 0
				for i = #liste, 1, -1 do
					if maintenant - liste[i].T > FENETRE then
						table.remove(liste, i)
					else
						total += liste[i].Degats
					end
				end
				joueur:SetAttribute("DPS", math.floor(total / FENETRE))
			end
		end
	end)
end

return DpsService
