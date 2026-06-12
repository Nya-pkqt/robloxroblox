-- Les 7 raretés du jeu et leurs chances d'apparition (en %)
local Rarities = {}

Rarities.Ordre = { "Commun", "PeuCommun", "Rare", "Epique", "Legendaire", "Mythique", "Secret" }

Rarities.Infos = {
	Commun = { Nom = "Commun", Chance = 44.9, Couleur = Color3.fromRGB(180, 180, 180) },
	PeuCommun = { Nom = "Peu commun", Chance = 27, Couleur = Color3.fromRGB(96, 220, 96) },
	Rare = { Nom = "Rare", Chance = 15, Couleur = Color3.fromRGB(70, 130, 255) },
	Epique = { Nom = "Épique", Chance = 8, Couleur = Color3.fromRGB(170, 80, 255) },
	Legendaire = { Nom = "Légendaire", Chance = 4, Couleur = Color3.fromRGB(255, 170, 40) },
	Mythique = { Nom = "Mythique", Chance = 1, Couleur = Color3.fromRGB(255, 60, 60) },
	Secret = { Nom = "Secret", Chance = 0.1, Couleur = Color3.fromRGB(35, 35, 35) },
}

-- Tire une rareté au hasard en respectant les chances
function Rarities.tirer(rng: Random): string
	local total = 0
	for _, nom in Rarities.Ordre do
		total += Rarities.Infos[nom].Chance
	end

	local tirage = rng:NextNumber() * total
	local cumul = 0
	for _, nom in Rarities.Ordre do
		cumul += Rarities.Infos[nom].Chance
		if tirage <= cumul then
			return nom
		end
	end
	return Rarities.Ordre[1]
end

return Rarities
