# Graph Report - .  (2026-06-11)

## Corpus Check
- Corpus is ~9,229 words - fits in a single context window. You may not need a graph.

## Summary
- 126 nodes · 217 edges · 16 communities (14 shown, 2 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 46 edges (avg confidence: 0.8)
- Token cost: 27,242 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Character Accessories|Character Accessories]]
- [[_COMMUNITY_Client UI & HUD|Client UI & HUD]]
- [[_COMMUNITY_Rojo Project Structure|Rojo Project Structure]]
- [[_COMMUNITY_Player Data & Remotes|Player Data & Remotes]]
- [[_COMMUNITY_World Maps|World Maps]]
- [[_COMMUNITY_Gacha & Unit Rolling|Gacha & Unit Rolling]]
- [[_COMMUNITY_Enemy Combat|Enemy Combat]]
- [[_COMMUNITY_Unit Placement|Unit Placement]]
- [[_COMMUNITY_Character Body Building|Character Body Building]]
- [[_COMMUNITY_Claude Settings|Claude Settings]]
- [[_COMMUNITY_Studio MCP Config|Studio MCP Config]]
- [[_COMMUNITY_Cylinder Props|Cylinder Props]]
- [[_COMMUNITY_Sword Accessories|Sword Accessories]]

## God Nodes (most connected - your core abstractions)
1. `part()` - 28 edges
2. `CharacterBuilder.construire()` - 7 edges
3. `GachaService.init()` - 7 edges
4. `Remotes.getFunction()` - 7 edges
5. `afficherResultats()` - 6 edges
6. `UIKit.coin()` - 6 edges
7. `UIKit.bouton()` - 6 edges
8. `UIKit.fenetre()` - 6 edges
9. `UnitService.rafraichir()` - 6 edges
10. `UnitService.init()` - 6 edges

## Surprising Connections (you probably didn't know these)
- `surClicUnite()` --calls--> `Remotes.getFunction()`  [INFERRED]
  src/client/Inventaire.luau → src/shared/Remotes.luau
- `Inventaire.init()` --calls--> `UIKit.fenetre()`  [INFERRED]
  src/client/Inventaire.luau → src/client/UIKit.luau
- `ouvrir()` --calls--> `Remotes.getFunction()`  [INFERRED]
  src/client/MenuOpen.luau → src/shared/Remotes.luau
- `creerEnnemi()` --calls--> `CharacterBuilder.construire()`  [INFERRED]
  src/server/EnemyService.luau → src/server/CharacterBuilder.luau
- `creerModele()` --calls--> `CharacterBuilder.construire()`  [INFERRED]
  src/server/UnitService.luau → src/server/CharacterBuilder.luau

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Open/Invocation Flow** — server_gachaservice, shared_rarities, shared_units, client_menuopen [INFERRED 0.75]
- **Enemies, Units & Worlds Combat Loop** — server_enemyservice, server_unitservice, shared_worlds, server_mapservice [INFERRED 0.75]

## Communities (16 total, 2 thin omitted)

### Community 0 - "Character Accessories"
Cohesion: 0.17
Nodes (22): ACCESSOIRES.Bandana(), ACCESSOIRES.Bandeau(), ACCESSOIRES.BandeauOeil(), ACCESSOIRES.Cape(), ACCESSOIRES.CernesSombres(), ACCESSOIRES.ChapeauMarine(), ACCESSOIRES.Cornes(), ACCESSOIRES.Echarpe() (+14 more)

### Community 1 - "Client UI & HUD"
Cohesion: 0.21
Nodes (14): Hud.init(), Inventaire.init(), Inventaire.maj(), surClicUnite(), afficherMessage(), afficherResultats(), majAffichage(), MenuOpen.basculer() (+6 more)

### Community 2 - "Rojo Project Structure"
Cohesion: 0.14
Nodes (13): $path, name, Shared, $path, Server, $path, StarterPlayerScripts, Client (+5 more)

### Community 3 - "Player Data & Remotes"
Cohesion: 0.25
Nodes (12): charger(), cle(), DataService.ajouterArgent(), DataService.ajouterUnite(), DataService.init(), DataService.notifier(), nouveauProfil(), sauvegarder() (+4 more)

### Community 4 - "World Maps"
Cohesion: 0.27
Nodes (8): Anime Champions Simulator (Inspiration), Anime Monde Simulator, Enemies (Damage & Rewards), Rojo Sync Workflow, Worlds (Manga-Inspired), creerPanneau(), creerSol(), MapService.construire()

### Community 5 - "Gacha & Unit Rolling"
Cohesion: 0.31
Nodes (6): Open / Invocation System, 7 Rarities System, Units Catalog, tirerUnite(), Rarities.tirer(), Units.parMondeEtRarete()

### Community 6 - "Enemy Combat"
Cohesion: 0.36
Nodes (8): creerEnnemi(), EnemyService.infligerDegats(), EnemyService.init(), EnemyService.plusProche(), majBarre(), reapparaitre(), boucle(), tirerProjectile()

### Community 7 - "Unit Placement"
Cohesion: 0.62
Nodes (6): DataService.profil(), creerModele(), nettoyer(), surNouveauJoueur(), UnitService.init(), UnitService.rafraichir()

### Community 8 - "Character Body Building"
Cohesion: 0.40
Nodes (5): CharacterBuilder.construire(), completer(), corpsHumanoide(), corpsSerpent(), creerCheveux()

### Community 11 - "Cylinder Props"
Cohesion: 0.67
Nodes (3): ACCESSOIRES.Bouteille(), ACCESSOIRES.ChapeauPaille(), cylindreVertical()

### Community 12 - "Sword Accessories"
Cohesion: 0.67
Nodes (3): ACCESSOIRES.Sabre(), ACCESSOIRES.TroisSabres(), creerSabre()

## Knowledge Gaps
- **9 isolated node(s):** `allow`, `cmd.exe`, `name`, `$className`, `$path` (+4 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `CharacterBuilder.construire()` connect `Character Body Building` to `Character Accessories`, `Enemy Combat`, `Unit Placement`?**
  _High betweenness centrality (0.299) - this node is a cross-community bridge._
- **Why does `creerModele()` connect `Unit Placement` to `Character Body Building`?**
  _High betweenness centrality (0.151) - this node is a cross-community bridge._
- **Why does `creerEnnemi()` connect `Enemy Combat` to `Character Body Building`?**
  _High betweenness centrality (0.150) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `CharacterBuilder.construire()` (e.g. with `creerEnnemi()` and `creerModele()`) actually correct?**
  _`CharacterBuilder.construire()` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Are the 5 inferred relationships involving `GachaService.init()` (e.g. with `DataService.ajouterArgent()` and `DataService.ajouterUnite()`) actually correct?**
  _`GachaService.init()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Are the 5 inferred relationships involving `Remotes.getFunction()` (e.g. with `surClicUnite()` and `ouvrir()`) actually correct?**
  _`Remotes.getFunction()` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Are the 4 inferred relationships involving `afficherResultats()` (e.g. with `UIKit.bouton()` and `UIKit.coin()`) actually correct?**
  _`afficherResultats()` has 4 INFERRED edges - model-reasoned connections that need verification._