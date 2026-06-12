-- Les mondes du jeu : chacun est inspiré d'un manga,
-- avec ses propres ennemis et son propre coût d'invocation ("open")
local Worlds = {}

Worlds.Ordre = { "Monde1", "Monde2" }

Worlds.Infos = {
	Monde1 = {
		Nom = "Île des Ninjas",
		Inspiration = "Naruto",
		CoutOpen = 50,
		CouleurSol = Color3.fromRGB(106, 170, 80),
		Materiau = Enum.Material.Grass,
		Centre = Vector3.new(0, 0, 20), -- la plaine entre le torii et le temple
		OrbePosition = Vector3.new(20, 0, 238), -- le socle d'open, près de la place du village
		CouleurOrbe = Color3.fromRGB(255, 120, 60),

		Ennemis = {
			{
				Id = "NinjaDeserteur",
				Nom = "Ninja Déserteur",
				PV = 40,
				Recompense = 8,
				Nombre = 5,
				Apparence = {
					Echelle = 1,
					CouleurHaut = Color3.fromRGB(60, 60, 70),
					CouleurBas = Color3.fromRGB(45, 45, 55),
					Cheveux = "pics",
					CouleurCheveux = Color3.fromRGB(40, 30, 25),
					Accessoires = { "MasqueTissu", "Sabre" },
				},
			},
			{
				-- (anciennement "Zabuza", devenu une unité invocable dans le tableur)
				Id = "EpeisteDeserteur",
				Nom = "Épéiste Déserteur",
				PV = 350,
				Recompense = 50,
				Nombre = 4,
				Apparence = {
					Echelle = 1.25,
					CouleurHaut = Color3.fromRGB(75, 80, 90),
					CouleurBas = Color3.fromRGB(50, 50, 60),
					Cheveux = "pics",
					CouleurCheveux = Color3.fromRGB(30, 30, 35),
					Accessoires = { "MasqueTissu", "GrandSabre" }, -- bandage + sa lame géante
				},
			},
			{
				Id = "DemonRenard",
				Nom = "Démon Renard à Neuf Queues",
				PV = 2500,
				Recompense = 300,
				Nombre = 3,
				Apparence = {
					Echelle = 1.7,
					CouleurPeau = Color3.fromRGB(220, 90, 30), -- fourrure orange-rouge
					CouleurHaut = Color3.fromRGB(180, 70, 25),
					CouleurBas = Color3.fromRGB(150, 55, 20),
					Cheveux = "aucun",
					CouleurYeux = Color3.fromRGB(255, 220, 60), -- yeux jaunes féroces
					Accessoires = { "OreillesRenard", "QueuesRenard" },
				},
			},
		},
	},
	Monde2 = {
		Nom = "Mer des Pirates",
		Inspiration = "One Piece",
		CoutOpen = 750,
		CouleurSol = Color3.fromRGB(225, 200, 130),
		Materiau = Enum.Material.Sand,
		Centre = Vector3.new(650, 0, 0), -- l'île pirate, au large à l'est
		OrbePosition = Vector3.new(650, 0, -90), -- le socle d'open, sur la plage sud
		CouleurOrbe = Color3.fromRGB(80, 160, 255),

		Ennemis = {
			{
				Id = "PirateIvre",
				Nom = "Pirate Ivre",
				PV = 5000,
				Recompense = 450,
				Nombre = 5,
				Apparence = {
					Echelle = 1,
					CouleurHaut = Color3.fromRGB(170, 80, 60),
					CouleurBas = Color3.fromRGB(70, 60, 55),
					Cheveux = "plat",
					CouleurCheveux = Color3.fromRGB(50, 35, 25),
					Accessoires = { "Bandana", "Bouteille" },
					CouleurBandana = Color3.fromRGB(160, 40, 45),
				},
			},
			{
				Id = "OfficierCorsaire",
				Nom = "Officier Corsaire",
				PV = 25000,
				Recompense = 1800,
				Nombre = 4,
				Apparence = {
					Echelle = 1.2,
					CouleurHaut = Color3.fromRGB(225, 225, 230), -- uniforme blanc
					CouleurBas = Color3.fromRGB(45, 65, 120),
					Cheveux = "plat",
					CouleurCheveux = Color3.fromRGB(60, 45, 30),
					Accessoires = { "ChapeauMarine", "Sabre", "Cape" },
					CouleurCape = Color3.fromRGB(45, 65, 120),
				},
			},
			{
				Id = "MonstreMarin",
				Nom = "Monstre Marin",
				PV = 120000,
				Recompense = 8000,
				Nombre = 3,
				Apparence = {
					Echelle = 1.8,
					TypeCorps = "Serpent", -- un grand serpent de mer
					CouleurPeau = Color3.fromRGB(45, 140, 150),
					CouleurYeux = Color3.fromRGB(255, 220, 80),
				},
			},
		},
	},
}

return Worlds
