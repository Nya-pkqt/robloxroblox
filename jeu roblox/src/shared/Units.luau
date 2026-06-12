-- Catalogue des unités, fidèle au tableur "ANIME NEW ERA.ods" de Yann.
-- Une unité par rareté et par monde.
-- Les variantes "Shiny" (✨) ne sortent pas directement à l'open : chaque tirage
-- Légendaire / Mythique / Secret a une chance (Config.ChanceShiny) de se transformer
-- en sa version Shiny. Elles sont marquées Shiny = true + Base = id de l'unité de base.
-- L'Apparence ne sert que de secours : si un modèle R6 du même nom existe dans
-- ReplicatedStorage.Modeles, c'est lui qui est utilisé (règle de la Direction Artistique).
local Units = {}

Units.Catalogue = {
	-- ===== Monde 1 : Naruto =====
	RockLee = {
		Nom = "Rock Lee",
		Monde = "Monde1",
		Rarete = "Commun",
		Degats = 2,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(60, 150, 70),
			CouleurBas = Color3.fromRGB(60, 150, 70),
			Cheveux = "bol",
			CouleurCheveux = Color3.fromRGB(20, 20, 25),
			Accessoires = { "GrosSourcils", "Bandeau" },
		},
	},
	Sasuke = {
		Nom = "Sasuke",
		Monde = "Monde1",
		Rarete = "PeuCommun",
		Degats = 6,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(35, 45, 70),
			CouleurBas = Color3.fromRGB(230, 230, 235),
			Cheveux = "pics_sasuke",
			CouleurCheveux = Color3.fromRGB(30, 30, 40),
			Accessoires = { "Bandeau", "Sharingan", "Sabre" },
		},
	},
	Zabuza = {
		Nom = "Zabuza",
		Monde = "Monde1",
		Rarete = "Rare",
		Degats = 12,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(75, 80, 90),
			CouleurBas = Color3.fromRGB(50, 50, 60),
			Cheveux = "pics",
			CouleurCheveux = Color3.fromRGB(30, 30, 35),
			Accessoires = { "MasqueTissu", "GrandSabre" },
		},
	},
	Gaara = {
		Nom = "Gaara",
		Monde = "Monde1",
		Rarete = "Epique",
		Degats = 25,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(120, 40, 50),
			CouleurBas = Color3.fromRGB(90, 30, 40),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(170, 60, 45),
			CouleurYeux = Color3.fromRGB(110, 170, 170),
			Accessoires = { "CernesSombres", "Tatouage", "Gourde" },
		},
	},
	Jiraya = {
		Nom = "Jiraya",
		Monde = "Monde1",
		Rarete = "Legendaire",
		Degats = 50,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(150, 70, 45),
			CouleurBas = Color3.fromRGB(90, 110, 80),
			Cheveux = "long",
			CouleurCheveux = Color3.fromRGB(240, 240, 240),
			Accessoires = { "LignesRouges", "GrandRouleau", "Bandeau" },
		},
	},
	JirayaPain = {
		Nom = "✨ Jiraya Pain",
		Monde = "Monde1",
		Rarete = "Legendaire",
		Shiny = true,
		Base = "Jiraya",
		Degats = 75,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(150, 70, 45),
			CouleurBas = Color3.fromRGB(90, 110, 80),
			Cheveux = "long",
			CouleurCheveux = Color3.fromRGB(240, 240, 240),
			Accessoires = { "LignesRouges", "GrandRouleau", "Cape" },
			CouleurCape = Color3.fromRGB(40, 40, 45),
		},
	},
	Hashirama = {
		Nom = "Hashirama",
		Monde = "Monde1",
		Rarete = "Mythique",
		Degats = 110,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(140, 35, 40), -- armure rouge
			CouleurBas = Color3.fromRGB(90, 25, 30),
			Cheveux = "long",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
		},
	},
	HashiramaMark = {
		Nom = "✨ Hashirama Marque",
		Monde = "Monde1",
		Rarete = "Mythique",
		Shiny = true,
		Base = "Hashirama",
		Degats = 160,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(140, 35, 40),
			CouleurBas = Color3.fromRGB(90, 25, 30),
			Cheveux = "long",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			CouleurYeux = Color3.fromRGB(255, 220, 80), -- mode sage éveillé
		},
	},
	NarutoHermite = {
		Nom = "Naruto Hermite",
		Monde = "Monde1",
		Rarete = "Secret",
		Degats = 320,
		Vitesse = 1,
		Portee = 40,
		Apparence = {
			CouleurHaut = Color3.fromRGB(235, 120, 30),
			CouleurBas = Color3.fromRGB(235, 120, 30),
			Cheveux = "pics",
			CouleurCheveux = Color3.fromRGB(245, 205, 65),
			CouleurYeux = Color3.fromRGB(230, 180, 60), -- yeux de crapaud du mode ermite
			Accessoires = { "Bandeau", "Moustaches", "Cape" },
			CouleurCape = Color3.fromRGB(170, 40, 40),
		},
	},
	Naruto = {
		Nom = "✨ Naruto",
		Monde = "Monde1",
		Rarete = "Secret",
		Shiny = true,
		Base = "NarutoHermite",
		Degats = 480,
		Vitesse = 1,
		Portee = 40,
		Apparence = {
			CouleurHaut = Color3.fromRGB(255, 170, 40), -- aura dorée
			CouleurBas = Color3.fromRGB(255, 170, 40),
			Cheveux = "pics",
			CouleurCheveux = Color3.fromRGB(255, 230, 120),
			CouleurYeux = Color3.fromRGB(230, 120, 30),
			Accessoires = { "Bandeau", "Moustaches", "Cape" },
			CouleurCape = Color3.fromRGB(255, 200, 80),
		},
	},

	-- ===== Monde 2 : One Piece =====
	Luffy = {
		Nom = "Luffy",
		Monde = "Monde2",
		Rarete = "Commun",
		Degats = 45,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(200, 50, 50),
			CouleurBas = Color3.fromRGB(70, 90, 140),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(30, 25, 25),
			Accessoires = { "ChapeauPaille" },
		},
	},
	Nami = {
		Nom = "Nami",
		Monde = "Monde2",
		Rarete = "PeuCommun",
		Degats = 90,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(245, 245, 250),
			CouleurBas = Color3.fromRGB(70, 110, 180),
			Cheveux = "long",
			CouleurCheveux = Color3.fromRGB(235, 120, 50),
		},
	},
	Zoro = {
		Nom = "Zoro",
		Monde = "Monde2",
		Rarete = "Rare",
		Degats = 200,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(240, 240, 235),
			CouleurBas = Color3.fromRGB(40, 60, 45),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(80, 170, 90),
			Accessoires = { "TroisSabres" },
		},
	},
	Ace = {
		Nom = "Ace",
		Monde = "Monde2",
		Rarete = "Epique",
		Degats = 450,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(235, 195, 160), -- torse nu
			CouleurBas = Color3.fromRGB(45, 45, 55),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			Accessoires = { "Bandana" }, -- son chapeau orange (approximation)
			CouleurBandana = Color3.fromRGB(230, 140, 50),
		},
	},
	Mihawk = {
		Nom = "Mihawk",
		Monde = "Monde2",
		Rarete = "Legendaire",
		Degats = 900,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(45, 45, 55),
			CouleurBas = Color3.fromRGB(45, 45, 55),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			CouleurYeux = Color3.fromRGB(220, 180, 60), -- ses yeux de faucon
			Accessoires = { "GrandSabre", "Cape" },
			CouleurCape = Color3.fromRGB(60, 30, 35),
		},
	},
	MihawkShiny = {
		Nom = "✨ Mihawk",
		Monde = "Monde2",
		Rarete = "Legendaire",
		Shiny = true,
		Base = "Mihawk",
		Degats = 1350,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(30, 30, 40),
			CouleurBas = Color3.fromRGB(30, 30, 40),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			CouleurYeux = Color3.fromRGB(255, 215, 80),
			Accessoires = { "GrandSabre", "Cape" },
			CouleurCape = Color3.fromRGB(120, 40, 45),
		},
	},
	Law = {
		Nom = "Law",
		Monde = "Monde2",
		Rarete = "Mythique",
		Degats = 2000,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(240, 220, 100), -- sweat jaune et noir
			CouleurBas = Color3.fromRGB(60, 70, 110),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			Accessoires = { "Bandana", "Sabre" }, -- son bonnet (approximation)
			CouleurBandana = Color3.fromRGB(230, 230, 225),
		},
	},
	LawAwake = {
		Nom = "✨ Law Éveillé",
		Monde = "Monde2",
		Rarete = "Mythique",
		Shiny = true,
		Base = "Law",
		Degats = 3000,
		Vitesse = 1,
		Portee = 35,
		Apparence = {
			CouleurHaut = Color3.fromRGB(40, 40, 50),
			CouleurBas = Color3.fromRGB(40, 40, 50),
			Cheveux = "plat",
			CouleurCheveux = Color3.fromRGB(25, 25, 30),
			CouleurYeux = Color3.fromRGB(120, 220, 240),
			Accessoires = { "Bandana", "Sabre" },
			CouleurBandana = Color3.fromRGB(230, 230, 225),
		},
	},
	-- (pas encore de Secret pour One Piece dans le tableur)
}

-- Renvoie la liste des ids d'unités d'un monde et d'une rareté donnés
-- (les variantes Shiny sont exclues : on ne les obtient que par transformation)
function Units.parMondeEtRarete(monde: string, rarete: string)
	local liste = {}
	for id, info in Units.Catalogue do
		if info.Monde == monde and info.Rarete == rarete and not info.Shiny then
			table.insert(liste, id)
		end
	end
	table.sort(liste)
	return liste
end

-- Renvoie l'id de la variante Shiny d'une unité, ou nil s'il n'y en a pas
function Units.varianteShiny(unitId: string): string?
	for id, info in Units.Catalogue do
		if info.Shiny and info.Base == unitId then
			return id
		end
	end
	return nil
end

return Units
