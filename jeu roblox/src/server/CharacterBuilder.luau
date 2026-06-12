-- Construit l'apparence des personnages (unités et ennemis) à partir de blocs,
-- avec des détails selon le manga : bandeau ninja, chapeau de paille, sabres, cornes...
local CharacterBuilder = {}

local DEFAUTS = {
	Echelle = 1,
	TypeCorps = "Humanoide", -- ou "Serpent" (pour les monstres marins)
	CouleurPeau = Color3.fromRGB(235, 195, 160),
	CouleurHaut = Color3.fromRGB(100, 100, 110),
	CouleurBas = Color3.fromRGB(60, 60, 70),
	Cheveux = "plat", -- "plat", "pics", "long" ou "aucun"
	CouleurCheveux = Color3.fromRGB(60, 45, 30),
	CouleurYeux = Color3.fromRGB(25, 25, 25),
	Accessoires = {},
}

local function completer(apparence)
	local a = {}
	if apparence then
		for cle, valeur in apparence do
			a[cle] = valeur
		end
	end
	for cle, valeur in DEFAUTS do
		if a[cle] == nil then
			a[cle] = valeur
		end
	end
	return a
end

local function part(modele, nom, taille, cf, couleur, options)
	options = options or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Anchored = true
	p.CanCollide = options.Collision == true
	p.Material = options.Materiau or Enum.Material.SmoothPlastic
	if options.Forme then
		p.Shape = options.Forme
	end
	if options.Transparence then
		p.Transparency = options.Transparence
	end
	p.Parent = modele
	return p
end

-- Cylindre vertical (l'axe d'un cylindre Roblox est X, on le redresse)
local function cylindreVertical(modele, nom, hauteur, diametre, position, couleur)
	return part(
		modele,
		nom,
		Vector3.new(hauteur, diametre, diametre),
		CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		couleur,
		{ Forme = Enum.PartType.Cylinder }
	)
end

-- ============ Les coiffures ============

local function creerCheveux(modele, s, a)
	if a.Cheveux == "aucun" then
		return
	end
	local c = a.CouleurCheveux

	-- Base qui couvre le haut de la tête
	part(modele, "Cheveux", Vector3.new(1.58 * s, 0.4 * s, 1.58 * s), CFrame.new(0, 5.35 * s, 0), c)

	if a.Cheveux == "pics" then
		-- Crête hérissée façon Naruto (pics dans tous les sens)
		local pics = {
			{ 0, 0, 0, 0 },
			{ 0.45, 0.15, 0, -22 },
			{ -0.45, 0.15, 0, 22 },
			{ 0, 0.5, 18, 0 },
			{ 0.3, -0.35, -25, -15 },
			{ -0.3, -0.35, -25, 15 },
		}
		for i, info in pics do
			part(
				modele,
				"Pic" .. i,
				Vector3.new(0.55 * s, 0.85 * s, 0.55 * s),
				CFrame.new(info[1] * s, 5.55 * s, info[2] * s) * CFrame.Angles(math.rad(info[3]), 0, math.rad(info[4])),
				c
			)
		end
	elseif a.Cheveux == "pics_sasuke" then
		-- Coupe Uchiwa : mèches qui encadrent le visage + pics relevés à l'arrière
		part(
			modele,
			"MecheG",
			Vector3.new(0.4 * s, 1.2 * s, 0.55 * s),
			CFrame.new(-0.78 * s, 4.75 * s, -0.5 * s) * CFrame.Angles(math.rad(8), 0, math.rad(-10)),
			c
		)
		part(
			modele,
			"MecheD",
			Vector3.new(0.4 * s, 1.2 * s, 0.55 * s),
			CFrame.new(0.78 * s, 4.75 * s, -0.5 * s) * CFrame.Angles(math.rad(8), 0, math.rad(10)),
			c
		)
		for i = -1, 1 do
			part(
				modele,
				"PicArr" .. (i + 2),
				Vector3.new(0.6 * s, 1.1 * s, 0.6 * s),
				CFrame.new(i * 0.5 * s, 5.75 * s, 0.55 * s) * CFrame.Angles(math.rad(-38), 0, 0),
				c
			)
		end
	elseif a.Cheveux == "balayage" then
		-- Chevelure balayée sur le côté façon Kakashi
		part(
			modele,
			"MasseCheveux",
			Vector3.new(1.55 * s, 1.0 * s, 1.55 * s),
			CFrame.new(0.18 * s, 5.55 * s, 0) * CFrame.Angles(0, 0, math.rad(-16)),
			c
		)
		for i = 0, 3 do
			part(
				modele,
				"PicK" .. i,
				Vector3.new(0.5 * s, 0.85 * s, 0.5 * s),
				CFrame.new((-0.6 + i * 0.4) * s, 5.75 * s, 0) * CFrame.Angles(math.rad(-10), 0, math.rad(-28)),
				c
			)
		end
	elseif a.Cheveux == "bol" then
		-- Coupe au bol façon Rock Lee : calotte posée haut pour laisser voir les sourcils
		part(modele, "Bol", Vector3.new(1.74 * s, 0.7 * s, 1.74 * s), CFrame.new(0, 5.45 * s, 0), c)
	elseif a.Cheveux == "queue" then
		-- Queue d'ananas façon Shikamaru
		part(modele, "BaseQueue", Vector3.new(0.75 * s, 0.7 * s, 0.75 * s), CFrame.new(0, 5.65 * s, 0.35 * s), c)
		part(
			modele,
			"Queue",
			Vector3.new(0.55 * s, 1.1 * s, 0.55 * s),
			CFrame.new(0, 6.3 * s, 0.55 * s) * CFrame.Angles(math.rad(22), 0, 0),
			c
		)
	elseif a.Cheveux == "long" then
		part(modele, "CheveuxLongs", Vector3.new(1.5 * s, 2.4 * s, 0.35 * s), CFrame.new(0, 4.1 * s, 0.85 * s), c)
	end
end

-- ============ Les accessoires ============

local ACCESSOIRES = {}

-- Bandeau ninja avec sa plaque de métal
function ACCESSOIRES.Bandeau(modele, s, _a)
	part(
		modele,
		"Bandeau",
		Vector3.new(1.62 * s, 0.32 * s, 1.62 * s),
		CFrame.new(0, 5.05 * s, 0),
		Color3.fromRGB(45, 55, 90)
	)
	part(
		modele,
		"PlaqueBandeau",
		Vector3.new(0.7 * s, 0.28 * s, 0.1 * s),
		CFrame.new(0, 5.05 * s, -0.84 * s),
		Color3.fromRGB(190, 195, 205),
		{ Materiau = Enum.Material.Metal }
	)
end

-- Bandeau incliné qui couvre l'œil gauche (façon Kakashi)
function ACCESSOIRES.BandeauOeil(modele, s, _a)
	part(
		modele,
		"Bandeau",
		Vector3.new(1.64 * s, 0.55 * s, 1.64 * s),
		CFrame.new(0, 4.98 * s, 0) * CFrame.Angles(0, 0, math.rad(-14)),
		Color3.fromRGB(45, 55, 90)
	)
	part(
		modele,
		"PlaqueBandeau",
		Vector3.new(0.62 * s, 0.42 * s, 0.1 * s),
		CFrame.new(-0.28 * s, 4.95 * s, -0.85 * s) * CFrame.Angles(0, 0, math.rad(-14)),
		Color3.fromRGB(190, 195, 205),
		{ Materiau = Enum.Material.Metal }
	)
	-- Volet qui masque l'œil gauche
	part(
		modele,
		"CacheOeil",
		Vector3.new(0.45 * s, 0.45 * s, 0.06 * s),
		CFrame.new(-0.35 * s, 4.72 * s, -0.8 * s),
		Color3.fromRGB(45, 55, 90)
	)
end

-- Les moustaches de renard sur les joues (façon Naruto)
function ACCESSOIRES.Moustaches(modele, s, _a)
	local c = Color3.fromRGB(70, 55, 45)
	for _, cote in { -1, 1 } do
		for i = 0, 2 do
			part(
				modele,
				"Moustache",
				Vector3.new(0.5 * s, 0.07 * s, 0.06 * s),
				CFrame.new(0.48 * s * cote, (4.82 - i * 0.16) * s, -0.76 * s),
				c
			)
		end
	end
end

-- Cernes sombres autour des yeux (façon Gaara)
function ACCESSOIRES.CernesSombres(modele, s, _a)
	local c = Color3.fromRGB(55, 40, 65)
	for _, cote in { -1, 1 } do
		part(
			modele,
			"Cerne",
			Vector3.new(0.4 * s, 0.46 * s, 0.05 * s),
			CFrame.new(0.35 * s * cote, 4.74 * s, -0.76 * s),
			c
		)
	end
end

-- Tatouage rouge sur le front (le kanji « amour » de Gaara)
function ACCESSOIRES.Tatouage(modele, s, a)
	part(
		modele,
		"Tatouage",
		Vector3.new(0.34 * s, 0.42 * s, 0.05 * s),
		CFrame.new(-0.42 * s, 5.08 * s, -0.76 * s),
		a.CouleurTatouage or Color3.fromRGB(185, 40, 40)
	)
end

-- Gros sourcils (façon Rock Lee / Gai)
function ACCESSOIRES.GrosSourcils(modele, s, _a)
	local c = Color3.fromRGB(30, 30, 30)
	for _, cote in { -1, 1 } do
		part(
			modele,
			"Sourcil",
			Vector3.new(0.44 * s, 0.18 * s, 0.08 * s),
			CFrame.new(0.35 * s * cote, 4.98 * s, -0.77 * s),
			c
		)
	end
end

-- Yeux Sharingan rouges (façon Sasuke / Itachi / Madara)
function ACCESSOIRES.Sharingan(modele, s, _a)
	for _, cote in { -1, 1 } do
		part(
			modele,
			"Sharingan",
			Vector3.new(0.27 * s, 0.32 * s, 0.06 * s),
			CFrame.new(0.35 * s * cote, 4.75 * s, -0.81 * s),
			Color3.fromRGB(200, 30, 30)
		)
		part(
			modele,
			"Pupille",
			Vector3.new(0.11 * s, 0.13 * s, 0.05 * s),
			CFrame.new(0.35 * s * cote, 4.75 * s, -0.84 * s),
			Color3.fromRGB(10, 10, 10)
		)
	end
end

-- Lignes rouges sous les yeux (façon Jiraiya)
function ACCESSOIRES.LignesRouges(modele, s, _a)
	for _, cote in { -1, 1 } do
		part(
			modele,
			"LigneRouge",
			Vector3.new(0.12 * s, 0.75 * s, 0.05 * s),
			CFrame.new(0.3 * s * cote, 4.4 * s, -0.77 * s),
			Color3.fromRGB(180, 40, 40)
		)
	end
end

-- Longue écharpe (façon Konohamaru)
function ACCESSOIRES.Echarpe(modele, s, a)
	local c = a.CouleurEcharpe or Color3.fromRGB(70, 110, 200)
	part(modele, "Echarpe", Vector3.new(1.35 * s, 0.5 * s, 1.35 * s), CFrame.new(0, 3.95 * s, 0), c)
	part(
		modele,
		"PanEcharpe",
		Vector3.new(0.5 * s, 1.4 * s, 0.25 * s),
		CFrame.new(0.65 * s, 3.1 * s, 0.45 * s) * CFrame.Angles(math.rad(-10), 0, 0),
		c
	)
end

-- Grand rouleau de parchemin dans le dos (façon Jiraiya)
function ACCESSOIRES.GrandRouleau(modele, s, _a)
	part(
		modele,
		"Rouleau",
		Vector3.new(2.6 * s, 0.95 * s, 0.95 * s),
		CFrame.new(0, 3.5 * s, 1.0 * s),
		Color3.fromRGB(225, 215, 190),
		{ Forme = Enum.PartType.Cylinder }
	)
end

-- Lame géante portée dans le dos (façon Zabuza)
function ACCESSOIRES.GrandSabre(modele, s, _a)
	part(
		modele,
		"LameGeante",
		Vector3.new(1.7 * s, 3.1 * s, 0.16 * s),
		CFrame.new(0.2 * s, 3.5 * s, 1.0 * s) * CFrame.Angles(0, 0, math.rad(10)),
		Color3.fromRGB(200, 205, 210),
		{ Materiau = Enum.Material.Metal }
	)
	part(
		modele,
		"MancheGeant",
		Vector3.new(0.26 * s, 1.3 * s, 0.26 * s),
		CFrame.new(-0.45 * s, 1.7 * s, 1.0 * s),
		Color3.fromRGB(60, 45, 35)
	)
end

-- Oreilles de renard (façon Démon Renard / Kyûbi)
function ACCESSOIRES.OreillesRenard(modele, s, a)
	local c = a.CouleurPeau
	for _, cote in { -1, 1 } do
		part(
			modele,
			"Oreille",
			Vector3.new(0.5 * s, 0.85 * s, 0.3 * s),
			CFrame.new(0.5 * s * cote, 5.65 * s, 0) * CFrame.Angles(0, 0, math.rad(-15 * cote)),
			c
		)
	end
end

-- Plusieurs queues touffues (façon Démon Renard / Kyûbi)
function ACCESSOIRES.QueuesRenard(modele, s, a)
	local c = a.CouleurPeau
	for i = -2, 2 do
		part(
			modele,
			"QueueR" .. (i + 3),
			Vector3.new(0.42 * s, 2.4 * s, 0.42 * s),
			CFrame.new(i * 0.42 * s, 3.0 * s, 1.25 * s) * CFrame.Angles(math.rad(42), 0, math.rad(i * 13)),
			c
		)
	end
end

-- Masque en tissu qui couvre le bas du visage
function ACCESSOIRES.MasqueTissu(modele, s, a)
	local couleur = a.CouleurHaut:Lerp(Color3.new(0, 0, 0), 0.35)
	part(modele, "MasqueTissu", Vector3.new(1.56 * s, 0.62 * s, 1.56 * s), CFrame.new(0, 4.38 * s, 0), couleur)
end

-- Masque blanc d'Anbu qui couvre tout le visage
function ACCESSOIRES.MasqueAnbu(modele, s, _a)
	part(
		modele,
		"MasqueAnbu",
		Vector3.new(1.45 * s, 1.45 * s, 0.12 * s),
		CFrame.new(0, 4.65 * s, -0.8 * s),
		Color3.fromRGB(240, 240, 235)
	)
	part(
		modele,
		"FenteGauche",
		Vector3.new(0.3 * s, 0.08 * s, 0.06 * s),
		CFrame.new(-0.35 * s, 4.8 * s, -0.88 * s),
		Color3.fromRGB(20, 20, 20)
	)
	part(
		modele,
		"FenteDroite",
		Vector3.new(0.3 * s, 0.08 * s, 0.06 * s),
		CFrame.new(0.35 * s, 4.8 * s, -0.88 * s),
		Color3.fromRGB(20, 20, 20)
	)
end

-- Chapeau de paille
function ACCESSOIRES.ChapeauPaille(modele, s, _a)
	local paille = Color3.fromRGB(230, 205, 120)
	cylindreVertical(modele, "BordChapeau", 0.18 * s, 3.0 * s, Vector3.new(0, 5.5 * s, 0), paille)
	cylindreVertical(modele, "HautChapeau", 0.8 * s, 1.6 * s, Vector3.new(0, 5.85 * s, 0), paille)
	cylindreVertical(
		modele,
		"RubanChapeau",
		0.25 * s,
		1.65 * s,
		Vector3.new(0, 5.65 * s, 0),
		Color3.fromRGB(190, 50, 50)
	)
end

-- Casquette d'officier de marine
function ACCESSOIRES.ChapeauMarine(modele, s, _a)
	part(
		modele,
		"Casquette",
		Vector3.new(1.7 * s, 0.55 * s, 1.7 * s),
		CFrame.new(0, 5.55 * s, 0),
		Color3.fromRGB(240, 240, 240)
	)
	part(
		modele,
		"Visiere",
		Vector3.new(1.1 * s, 0.14 * s, 0.6 * s),
		CFrame.new(0, 5.3 * s, -1.05 * s),
		Color3.fromRGB(35, 40, 60)
	)
	part(
		modele,
		"Insigne",
		Vector3.new(0.4 * s, 0.3 * s, 0.08 * s),
		CFrame.new(0, 5.6 * s, -0.88 * s),
		Color3.fromRGB(230, 195, 80)
	)
end

-- Bandana de pirate
function ACCESSOIRES.Bandana(modele, s, a)
	local couleur = a.CouleurBandana or Color3.fromRGB(190, 50, 50)
	part(modele, "Bandana", Vector3.new(1.62 * s, 0.42 * s, 1.62 * s), CFrame.new(0, 5.25 * s, 0), couleur)
	part(modele, "NoeudBandana", Vector3.new(0.4 * s, 0.5 * s, 0.2 * s), CFrame.new(0, 5.1 * s, 0.92 * s), couleur)
end

-- Cornes de démon
function ACCESSOIRES.Cornes(modele, s, _a)
	local ivoire = Color3.fromRGB(230, 220, 200)
	part(
		modele,
		"CorneGauche",
		Vector3.new(0.3 * s, 0.9 * s, 0.3 * s),
		CFrame.new(-0.55 * s, 5.6 * s, 0) * CFrame.Angles(0, 0, math.rad(20)),
		ivoire
	)
	part(
		modele,
		"CorneDroite",
		Vector3.new(0.3 * s, 0.9 * s, 0.3 * s),
		CFrame.new(0.55 * s, 5.6 * s, 0) * CFrame.Angles(0, 0, math.rad(-20)),
		ivoire
	)
end

-- Cape dans le dos
function ACCESSOIRES.Cape(modele, s, a)
	local couleur = a.CouleurCape or Color3.fromRGB(60, 60, 70)
	part(modele, "Cape", Vector3.new(2.3 * s, 3.1 * s, 0.22 * s), CFrame.new(0, 2.6 * s, 0.78 * s), couleur)
end

-- Un sabre au côté
local function creerSabre(modele, s, cote, decalageZ)
	part(
		modele,
		"Fourreau",
		Vector3.new(0.28 * s, 2.3 * s, 0.45 * s),
		CFrame.new(1.15 * s * cote, 1.9 * s, (0.3 + decalageZ) * s)
			* CFrame.Angles(math.rad(15), 0, math.rad(10 * cote)),
		Color3.fromRGB(45, 45, 50)
	)
	part(
		modele,
		"Poignee",
		Vector3.new(0.22 * s, 0.7 * s, 0.22 * s),
		CFrame.new(1.32 * s * cote, 3.05 * s, (0.05 + decalageZ) * s)
			* CFrame.Angles(math.rad(15), 0, math.rad(10 * cote)),
		Color3.fromRGB(110, 70, 40)
	)
end

function ACCESSOIRES.Sabre(modele, s, _a)
	creerSabre(modele, s, -1, 0)
end

-- Les trois sabres du chasseur
function ACCESSOIRES.TroisSabres(modele, s, _a)
	creerSabre(modele, s, 1, -0.35)
	creerSabre(modele, s, 1, 0)
	creerSabre(modele, s, 1, 0.35)
end

-- Bouteille à la main
function ACCESSOIRES.Bouteille(modele, s, _a)
	cylindreVertical(
		modele,
		"Bouteille",
		0.85 * s,
		0.45 * s,
		Vector3.new(-1.5 * s, 1.75 * s, -0.35 * s),
		Color3.fromRGB(130, 90, 50)
	)
end

-- Grosse gourde de sable dans le dos
function ACCESSOIRES.Gourde(modele, s, _a)
	part(
		modele,
		"Gourde",
		Vector3.new(1.3 * s, 1.7 * s, 0.95 * s),
		CFrame.new(0, 2.9 * s, 0.95 * s),
		Color3.fromRGB(190, 160, 110)
	)
	part(
		modele,
		"Bouchon",
		Vector3.new(0.35 * s, 0.3 * s, 0.35 * s),
		CFrame.new(0, 3.9 * s, 0.95 * s),
		Color3.fromRGB(120, 90, 60)
	)
end

-- Long nez du tireur
function ACCESSOIRES.NezLong(modele, s, a)
	part(
		modele,
		"NezLong",
		Vector3.new(1.0 * s, 0.22 * s, 0.22 * s),
		CFrame.new(0, 4.55 * s, -1.2 * s) * CFrame.Angles(0, math.rad(90), 0),
		a.CouleurPeau,
		{ Forme = Enum.PartType.Cylinder }
	)
end

-- ============ Les corps ============

-- Le corps humain classique (le devant du personnage est vers -Z)
local function corpsHumanoide(modele, a, collision)
	local s = a.Echelle

	part(
		modele,
		"JambeGauche",
		Vector3.new(0.9 * s, 1.8 * s, 0.9 * s),
		CFrame.new(-0.5 * s, 0.9 * s, 0),
		a.CouleurBas,
		{ Collision = collision }
	)
	part(
		modele,
		"JambeDroite",
		Vector3.new(0.9 * s, 1.8 * s, 0.9 * s),
		CFrame.new(0.5 * s, 0.9 * s, 0),
		a.CouleurBas,
		{ Collision = collision }
	)
	part(
		modele,
		"Torse",
		Vector3.new(2.1 * s, 2.1 * s, 1.1 * s),
		CFrame.new(0, 2.85 * s, 0),
		a.CouleurHaut,
		{ Collision = collision }
	)
	part(
		modele,
		"BrasGauche",
		Vector3.new(0.75 * s, 1.9 * s, 0.75 * s),
		CFrame.new(-1.45 * s, 2.9 * s, 0),
		a.CouleurHaut
	)
	part(modele, "BrasDroit", Vector3.new(0.75 * s, 1.9 * s, 0.75 * s), CFrame.new(1.45 * s, 2.9 * s, 0), a.CouleurHaut)
	part(
		modele,
		"Tete",
		Vector3.new(1.5 * s, 1.5 * s, 1.5 * s),
		CFrame.new(0, 4.65 * s, 0),
		a.CouleurPeau,
		{ Collision = collision }
	)

	-- Les yeux
	part(
		modele,
		"OeilGauche",
		Vector3.new(0.22 * s, 0.3 * s, 0.1 * s),
		CFrame.new(-0.35 * s, 4.75 * s, -0.78 * s),
		a.CouleurYeux
	)
	part(
		modele,
		"OeilDroit",
		Vector3.new(0.22 * s, 0.3 * s, 0.1 * s),
		CFrame.new(0.35 * s, 4.75 * s, -0.78 * s),
		a.CouleurYeux
	)

	creerCheveux(modele, s, a)

	for _, nomAccessoire in a.Accessoires do
		local creer = ACCESSOIRES[nomAccessoire]
		if creer then
			creer(modele, s, a)
		end
	end

	return 5.6 * s
end

-- Le corps de serpent de mer (pour le Monstre Marin)
local function corpsSerpent(modele, a, collision)
	local s = a.Echelle
	local c = a.CouleurPeau

	part(
		modele,
		"Anneau1",
		Vector3.new(3.6 * s, 3.6 * s, 3.6 * s),
		CFrame.new(0, 1.8 * s, 0.6 * s),
		c,
		{ Forme = Enum.PartType.Ball, Collision = collision }
	)
	part(
		modele,
		"Anneau2",
		Vector3.new(3.0 * s, 3.0 * s, 3.0 * s),
		CFrame.new(0, 3.9 * s, 0.1 * s),
		c,
		{ Forme = Enum.PartType.Ball, Collision = collision }
	)
	part(
		modele,
		"Anneau3",
		Vector3.new(2.4 * s, 2.4 * s, 2.4 * s),
		CFrame.new(0, 5.7 * s, -0.3 * s),
		c,
		{ Forme = Enum.PartType.Ball, Collision = collision }
	)
	part(
		modele,
		"Tete",
		Vector3.new(2.0 * s, 2.0 * s, 2.0 * s),
		CFrame.new(0, 7.2 * s, -0.6 * s),
		c,
		{ Forme = Enum.PartType.Ball, Collision = collision }
	)

	-- Les yeux
	part(
		modele,
		"OeilGauche",
		Vector3.new(0.3 * s, 0.4 * s, 0.15 * s),
		CFrame.new(-0.45 * s, 7.45 * s, -1.5 * s),
		a.CouleurYeux
	)
	part(
		modele,
		"OeilDroit",
		Vector3.new(0.3 * s, 0.4 * s, 0.15 * s),
		CFrame.new(0.45 * s, 7.45 * s, -1.5 * s),
		a.CouleurYeux
	)

	-- Les nageoires
	local nageoire = c:Lerp(Color3.new(0, 0, 0), 0.25)
	part(
		modele,
		"NageoireGauche",
		Vector3.new(0.15 * s, 1.0 * s, 1.3 * s),
		CFrame.new(-1.0 * s, 7.4 * s, -0.6 * s) * CFrame.Angles(0, 0, math.rad(35)),
		nageoire
	)
	part(
		modele,
		"NageoireDroite",
		Vector3.new(0.15 * s, 1.0 * s, 1.3 * s),
		CFrame.new(1.0 * s, 7.4 * s, -0.6 * s) * CFrame.Angles(0, 0, math.rad(-35)),
		nageoire
	)
	part(
		modele,
		"NageoireDos1",
		Vector3.new(0.18 * s, 1.4 * s, 1.1 * s),
		CFrame.new(0, 3.8 * s, 2.0 * s) * CFrame.Angles(math.rad(-25), 0, 0),
		nageoire
	)
	part(
		modele,
		"NageoireDos2",
		Vector3.new(0.18 * s, 1.1 * s, 0.9 * s),
		CFrame.new(0, 5.9 * s, 1.0 * s) * CFrame.Angles(math.rad(-25), 0, 0),
		nageoire
	)

	return 8.4 * s
end

local InsertService = game:GetService("InsertService")

-- Corps à partir d'un modèle 3D fourni (un Model placé dans ReplicatedStorage.Modeles).
-- On le clone, on le fige (parts ancrées), on le met à l'échelle, et on pose ses pieds à y = 0.
-- Renvoie la hauteur. Ajoute une "Tete" invisible pour les barres de vie / projectiles.
local function corpsModele(modele, template, echelle, collision)
	local clone = template:Clone()

	-- On retire les scripts pour éviter tout comportement parasite
	for _, d in clone:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end

	-- Mise à l'échelle (uniquement les Model en supportent le ScaleTo)
	if clone:IsA("Model") then
		pcall(function()
			clone:ScaleTo(echelle)
		end)
	end

	-- On fige tout : pas de chute, pas de physique
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = collision
			d.Massless = true
		end
	end

	-- Recentre : pieds à y = 0, centré en X/Z
	local centre, taille = clone:GetBoundingBox()
	local p = centre.Position
	if clone:IsA("Model") then
		clone:TranslateBy(Vector3.new(-p.X, -(p.Y - taille.Y / 2), -p.Z))
	end

	local hauteur = taille.Y
	clone.Parent = modele

	part(
		modele,
		"Tete",
		Vector3.new(0.6 * echelle, 0.6 * echelle, 0.6 * echelle),
		CFrame.new(0, hauteur * 0.86, 0),
		Color3.new(1, 1, 1),
		{ Transparence = 1 }
	)

	return hauteur
end

-- Corps à partir d'un mesh 3D généré (asset Roblox), reconstruit au runtime.
-- Renvoie la hauteur du personnage. Ajoute une "Tete" invisible pour que les
-- barres de vie et les projectiles (qui visent la tête) continuent de marcher.
local function corpsMesh(modele, infoMesh, echelle, collision)
	local taille = (infoMesh.Taille or Vector3.new(3.4, 6, 1.9)) * echelle
	local hauteur = taille.Y

	local ok, corps = pcall(function()
		return InsertService:CreateMeshPartAsync(infoMesh.Mesh, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)

	if ok and corps then
		corps.Name = "Corps"
		corps.Size = taille
		if infoMesh.Texture then
			corps.TextureID = infoMesh.Texture
		end
		corps.Anchored = true
		corps.CanCollide = collision == true
		-- Centre du mesh placé pour que les pieds touchent y = 0,
		-- avec une rotation corrective si le mesh ne regarde pas vers -Z
		corps.CFrame = CFrame.new(0, hauteur / 2, 0) * CFrame.Angles(0, math.rad(infoMesh.RotationY or 0), 0)
		corps.Parent = modele
	else
		-- Si le mesh ne charge pas, on retombe sur un bloc de secours
		part(modele, "Corps", taille, CFrame.new(0, hauteur / 2, 0), Color3.fromRGB(150, 150, 160), {
			Collision = collision,
		})
	end

	-- Ancre invisible à hauteur de tête pour les GUI et les projectiles
	part(
		modele,
		"Tete",
		Vector3.new(0.6 * echelle, 0.6 * echelle, 0.6 * echelle),
		CFrame.new(0, hauteur * 0.86, 0),
		Color3.new(1, 1, 1),
		{ Transparence = 1 }
	)

	return hauteur
end

-- Construit le personnage complet. Renvoie le modèle (pivot au niveau des pieds) et sa hauteur.
function CharacterBuilder.construire(apparence, collision: boolean?): (Model, number)
	local a = completer(apparence)

	local modele = Instance.new("Model")

	-- La racine invisible sert de point de pivot, au niveau des pieds
	local racine =
		part(modele, "Racine", Vector3.new(1, 0.2, 1), CFrame.new(0, 0, 0), Color3.new(1, 1, 1), { Transparence = 1 })
	modele.PrimaryPart = racine

	local hauteur
	if a.Modele then
		-- Modèle 3D fourni par le joueur (priorité absolue)
		hauteur = corpsModele(modele, a.Modele, a.Echelle or 1, collision == true)
	elseif a.Mesh and a.Mesh.Mesh then
		-- Modèle 3D généré (standard Roblox)
		hauteur = corpsMesh(modele, a.Mesh, a.Echelle or 1, collision == true)
	elseif a.TypeCorps == "Serpent" then
		hauteur = corpsSerpent(modele, a, collision == true)
	else
		hauteur = corpsHumanoide(modele, a, collision == true)
	end

	return modele, hauteur
end

return CharacterBuilder
