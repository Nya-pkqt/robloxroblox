# Anime Monde Simulator 🎮

Un simulateur Roblox inspiré d'Anime Champions Simulator :
des mondes inspirés de mangas, des ennemis à vaincre avec tes unités,
et un système d'invocation ("open") avec 7 raretés.

## Comment lancer le jeu

1. Ouvrir un terminal dans ce dossier et lancer :
   ```
   rojo serve
   ```
2. Ouvrir **Roblox Studio** → créer un nouveau **Baseplate**.
3. Dans Studio : onglet **Plugins** → bouton **Rojo** → **Connect**.
4. Appuyer sur **Play** (▶) pour tester le jeu.

## Structure du projet

```
src/
├── shared/          (code partagé serveur + client)
│   ├── Config.luau      → réglages généraux
│   ├── Rarities.luau    → les 7 raretés et leurs chances
│   ├── Worlds.luau      → les mondes (ennemis, coûts d'open)
│   ├── Units.luau       → le catalogue des unités
│   ├── Remotes.luau     → communication serveur ↔ client
│   └── Format.luau      → affichage des grands nombres (1.5k, 2M…)
├── server/          (logique du jeu, côté serveur)
│   ├── DataService.luau → sauvegarde des joueurs
│   ├── MapService.luau  → construction de la carte
│   ├── EnemyService.luau→ ennemis, dégâts, récompenses
│   ├── UnitService.luau → unités qui suivent et attaquent
│   └── GachaService.luau→ le système d'open
└── client/          (interface du joueur)
    ├── Hud.luau         → argent + boutons
    ├── MenuOpen.luau    → menu d'invocation
    ├── Inventaire.luau  → liste des unités, équiper
    └── UIKit.luau       → aide pour construire l'interface
```

## Les mondes

| Monde | Inspiration | Coût d'un open |
|---|---|---|
| Île des Ninjas | Naruto | 50 $ |
| Mer des Pirates | One Piece | 750 $ |

## Les raretés

Commun (44,9 %) → Peu commun (27 %) → Rare (15 %) → Épique (8 %)
→ Légendaire (4 %) → Mythique (1 %) → Secret (0,1 %)

## Commandes utiles

| Commande | Effet |
|---|---|
| `rojo serve` | Synchronise le code avec Roblox Studio |
| `rojo build -o jeu.rbxl` | Crée un fichier de jeu complet |
| `selene src` | Vérifie les erreurs dans le code |
| `stylua src` | Formate le code proprement |
