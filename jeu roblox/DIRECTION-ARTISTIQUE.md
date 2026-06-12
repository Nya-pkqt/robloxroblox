# 🎨 Direction Artistique — Anime Era Simulator

> **CE FICHIER EST LA RÉFÉRENCE ABSOLUE.** À relire au début de chaque session de travail
> sur le design. Établi le 12/06/2026 avec Yann, après étude en direct du jeu de référence
> **Anime Champions Simulator (ACS)** sur son écran.

---

## ⭐ RÈGLE N°1 — La forme des personnages (unités ET ennemis)

**Tous les personnages (unités invocables ET ennemis) doivent avoir la forme d'un
AVATAR ROBLOX classique (rig R6 « blocky »)** — comme les modèles **Kakashi** et
**Madara** déjà installés dans `ReplicatedStorage.Modeles`. C'est le choix
explicite et définitif de Yann.

- ✅ **OUI** : modèles gratuits du **Creator Store / Toolbox** avec corps d'avatar
  Roblox (torse en bloc, bras/jambes en blocs, grosse tête) habillés en personnage
  d'anime (cheveux mesh, tenue, accessoires).
- ❌ **NON** : meshs sculptés d'une seule pièce (style figurine chibi générée par IA)
  — c'était la première tentative, rejetée car « pas la forme d'un avatar Roblox ».
- ❌ **NON** : modèles aux proportions anime réalistes (fins, élancés, style figurine
  manga) — rejetés aussi.

### Pipeline technique des personnages
1. Chercher sur le Creator Store : `search_creator_store` (« <perso> r6 npc character »)
   puis `insert_from_creator_store`.
2. **Vérifier DE FACE avec une capture** (`screen_capture`) avant de valider — les
   recherches renvoient parfois le mauvais perso (la recherche « sasuke » a donné Madara,
   « naruto » a donné un Goku Super Saiyan).
3. Retirer les scripts cachés du modèle (sécurité), l'ancrer.
4. Le ranger dans `ReplicatedStorage.Modeles` renommé **exactement** comme l'id du
   catalogue (`Kakashi`, `Madara`, `Naruto`, `Sasuke`… = clés de `src/shared/Units.luau`
   et champs `Id` des ennemis dans `src/shared/Worlds.luau`).
5. `CharacterBuilder.construire` les charge automatiquement (priorité : Modèle fourni >
   Mesh généré > corps en blocs procédural).
6. **SAUVEGARDER LA PLACE (Ctrl+S)** après chaque insertion — les modèles vivent dans
   le fichier .rbxl, pas dans le code.
7. Modèles en attente/bonus dans `ReplicatedStorage.ModelesReserve`
   (il y a déjà : un Goku Super Saiyan, un candidat Naruto à vérifier de face).

---

## 🗺️ Le style des maps (observé dans ACS en direct)

### Structure générale
- Chaque monde = **une petite ville/zone thématique dense**, pas une grande plaine vide.
- **Un monument géant central** comme repère visuel (statue de marine géante à Pirate
  Town, statue de Hokage pour le village ninja…).
- **Chemins** de sable/pavés qui serpentent, **bordés de barrières en bois**.
- Sol stylisé : **dalles hexagonales** aux couleurs vives par thème (le monde Dragon
  Ball avait un sol BLEU — oser les couleurs non réalistes).
- Décor dense partout : bâtiments low-poly à toits colorés, arbres stylisés, bancs,
  caisses, tonneaux, lampadaires, buissons, rochers.
- Verticalité : murailles, escaliers, collines en arrière-plan.

### Gameplay posé dans le monde (pas dans des menus !)
- **Socle d'open physique** par monde : un piédestal avec l'icône du monde qui flotte
  au-dessus + le prix affiché (ex. « Pirate Orb — 22.5K »). On **marche dessus** pour
  invoquer, c'est instantané (pas d'écran intermédiaire).
- **Portail de téléportation** par zone (anneau bleu lumineux avec faisceau vertical).
- **Camps d'ennemis** : groupes de 3 à 5 ennemis IDENTIQUES par faction, plantés le
  long des chemins, nom + barre de PV au-dessus (« Marine 1 », « Red Force »…).
- Objets bonus posés au sol (orbes à acheter, fleurs/papillons décoratifs).

### Ce qui existe déjà dans la place Studio « anime era simulator »
- `workspace.MapNaruto` : village ninja (torii, temple Hokage, pont, ~70 cerisiers,
  collines en Terrain sculpté). Étendue ≈ 600×600 studs centrée à l'origine.
  PlazaSpawn à (0, 0.3, 258) = spawn des joueurs.
- `workspace.MapPirates` : île de sable à centre (650, 0, 0) entourée d'océan, avec
  bateau pirate mesh IA, 12 palmiers mesh IA, ponton, tonneaux, torches.
  **À transformer en vraie ville portuaire style Marineford** (muraille, maisons
  blanches à toits orange/rouges, statue géante, places pavées).

---

## ⚔️ Unités & ennemis en jeu

- Les unités invoquées flottent autour du joueur (mini-taille, échelle ×0.55) et
  attaquent automatiquement l'ennemi le plus proche.
- Style ACS à viser : **gros effets visuels d'attaque** (orbes violets, slashs colorés)
  + **dégâts flottants** (« 270 DPS burst », « JACKPOT! ») — les effets compensent
  l'absence d'animation squelettique.
- Les ennemis sont immobiles, en camps, réapparaissent ~3 s après leur mort.
- **DPS du joueur affiché** en haut à gauche (comme ACS).

## 🎰 Système d'invocation (gacha)

- 7 raretés : Commun 44,9 % / Peu commun 27 % / Rare 15 % / Épique 8 % /
  Légendaire 4 % / Mythique 1 % / **Secret 0,1 %**.
- Couleurs de rareté (bordures de cartes, noms au-dessus des unités) :
  gris, vert, bleu, violet, orange, rouge, noir.
- ACS confirme l'usage de **noms parodiques** (« Kioken » = Goku, « Proud Prince » =
  Vegeta, « Echolo » = Piccolo). On utilise les vrais noms en développement, mais
  **prévoir un passage en noms parodiques avant publication** (risque de modération).
- Idée à retenir d'ACS : **Index/collection** par monde avec silhouettes « ??? » pour
  les non-découverts + compteur (« 199/267 ») ; multiplicateurs visibles (Luck, Drops,
  Coins, Xp) en bas à droite.

## 🌍 Les mondes (vision long terme, façon ACS)

- ACS organise ses mondes en « galaxies » : îles flottantes dans l'espace reliées par
  des chemins pointillés, silhouettes uniques, mondes verrouillés en ombre noire.
- Nos mondes actuels : Monde1 = Île des Ninjas (Naruto), Monde2 = Mer des Pirates
  (One Piece). Candidats suivants : Dragon Ball (on a déjà le Goku !), Hero Academy,
  Demon Slayer…

## 🔧 Rappels techniques (voir aussi la mémoire du projet)

- `rojo serve` doit être lancé SANS sandbox (sinon Studio ne peut pas s'y connecter).
- Outils MCP Studio : `execute_luau` (Edit/Client/Server), `screen_capture` (réessayer
  si timeout), `generate_mesh` (IA), `search_creator_store`/`insert_from_creator_store`,
  `start_stop_play`. En mode Play, impossible d'éditer (attendre le Stop).
- Toujours **vérifier visuellement** le résultat avec une capture après chaque
  changement de design.
