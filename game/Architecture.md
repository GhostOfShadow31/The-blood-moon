# Architecture du projet

Ce document décrit l'organisation actuelle du projet **The Blood Moon** (Godot 4.6, GDScript).

Il doit être mis à jour dès qu'une modification touche la structure (nouveau dossier, scène déplacée, nouvelle convention). Dernière révision complète : 25/12/2026.

---

## Arborescence générale

```text
.
├── assets/        Ressources graphiques et fichiers bruts
├── data/          Données du jeu (traductions)
├── game/          Logique, scènes et scripts
├── ressources/    Données de dialogue (hors de game/, voir plus bas)
└── shaders/       Shaders
```

Les fichiers de configuration et de documentation (`project.godot`, `README.md`, `Architecture.md`, `License.md`, etc.) sont à la racine du projet.

Scène principale : `game/core/GameRoot.tscn`.

---

## `assets/`

Fichiers bruts : images, polices. Aucune logique.

```text
assets/
├── fonts/      Polices (monogram)
├── levels/     Tuiles et fonds propres à un niveau (cave/)
├── misc/       Éléments divers
├── sprites/    Sprites : player, entities, items, objects
└── ui/         Interface : dialog, journal, map
```

Tout asset externe doit être déclaré dans `License.md` (auteur, pack, lien, licence).

## `data/`

```text
data/
└── translations/   dialogues.csv (key,en,fr) et .translation compilés
```

Les dialogues référencent des **clés de traduction**, jamais du texte.

## `ressources/`

```text
ressources/
└── dialogues/   DialogueData et les gravures de la grotte
```

Ce dossier est **à la racine** et non dans `game/` : c'est un héritage à ne pas reproduire. À terme, le déplacer dans `game/ressources/` (ou dans `data/`) serait plus cohérent.

## `shaders/`

`bud_glow.gdshader` : lueur des bourgeons. Un même `ShaderMaterial` est partagé par plusieurs couches.

---

## `game/`

L'organisation repose sur le **rôle fonctionnel** des éléments, pas sur leur type de fichier.

```text
game/
├── core/         Orchestration et état global
├── entities/     Entités vivantes
├── levels/       Niveaux
├── objects/      Objets du monde
├── player/       Joueur
├── ressources/   Classes de données (Resource)
├── systems/      Systèmes génériques
└── ui/           Interface
```

### `game/core/`

- `GameRoot` : orchestrateur. Charge le niveau, place le joueur, relie l'UI et la caméra, réagit aux signaux du joueur (`health_changed`, `died`), gère les piques et la séquence de mort. **Ne gère plus** les dégâts entre ennemis et joueur.
- `Game_data.gd` (autoload `GameData`) : état du jeu **en mémoire** (pas de sauvegarde disque). Structure : `global`, `journal` (consumables, collectibles, quests, bestiary, abilities), `levels[id]` (`state`, `rooms`, `markers`).

### `game/entities/`

- `cave_slime/` : le Cave Slime (hérite d'`Enemy`).
- `death/` : La Mort, PNJ rencontré à la mort du joueur.

### `game/levels/`

- `Level.gd` : interface abstraite des niveaux. `SpawnContext.gd` : contexte d'apparition.
- `cave/` : niveau d'introduction.
  - `CaveLevel.tscn` : implémente `Level`, assemble les sous-scènes.
  - `map/CaveMap.tscn` : terrain, salles, murs, objets du gameplay.
  - `decor/CaveDecor.tscn` : décor en parallaxe (aucun script, aucune logique).

### `game/objects/`

Objets présents dans le monde, chacun dans son dossier : `wall`, `loot`, `mushrooms` (collectibles), `dead_slime`, `engraving`, `puzzle_element/` (`crystal`, `dolmen`, `mirror`).

### `game/player/`

`Player.gd` et `PlayerAnimationController.gd`.

### `game/ressources/`

Classes de ressources et leurs `.tres` : `GameResource`, `Item`, `Quest`, `Ability`, `ItemEffect`. Contient aussi les `.tres` des objets du jeu (champignons, potions, ennemis, capacités, quêtes).

### `game/systems/`

- `camera/` : `CameraController`.
- `enemy/` : classe de base `Enemy`.
- `interaction/` : classe de base `Interactable`.
- `puzzles/` : `Puzzle` et ses types (séquence, inverse, faisceau).

### `game/ui/`

Autoload `UI` (`UI.tscn` / `UI.gd`) et ses panneaux : `journal/`, `map/`, `dialog/`, `feedback/`. `restes/` contient d'anciens éléments d'interface (`DialogueUI`, `pv.gd`, `Overlay`) encore présents dans `GameRoot.tscn` : à nettoyer.

---

## Conventions de code

- Identifiants en **anglais**, commentaires en **français**.
- GDScript **entièrement typé**, indentation par tabulations.
- Un commentaire `#` au-dessus de chaque fonction ; sections `# ====` dans les gros scripts.
- `class_name` pour les classes partagées.
- Les « interfaces » sont des classes de base dont les méthodes font `assert(false, "Must be implemented")` (`Level`, `Enemy`, `Interactable`).
- On implémente ce dont le niveau actuel a besoin, puis on généralise seulement ce qui le mérite.

## Dégâts et combat

Chaque victime gère elle-même ses dégâts, son invulnérabilité et son recul.

- **Ennemi vers joueur** : l'ennemi appelle `player.take_damage(amount, source_position)`. Le joueur applique son propre knockback (jamais appelé de l'extérieur).
- **Joueur vers ennemi** : la hitbox de l'épée appelle `enemy.take_damage(amount, source_position)`. L'ennemi se repousse seul.
- **Le joueur émet** `health_changed(current, maximum)` et `died`. `GameRoot` les écoute pour l'ambiance (à 1 PV ou moins) et la séquence de mort.
- **Piques** : détectées par `GameRoot` (`Level.is_spike`), qui inflige les dégâts puis replace le joueur en lieu sûr.
- `Enemy` ne contient plus que `take_damage` et `is_dead`. Les dégâts de contact des slimes sont testés à chaque frame physique (le joueur ignore les coups pendant son invulnérabilité).

## Persistance (en mémoire)

Les états sont rangés par niveau dans `GameData` :

| Clé | Contenu |
|---|---|
| `wall/<id>` | mur ouvert ou non (identifiant du type `01`) |
| `puzzle/<id>` | énigme résolue ou non |
| `loot/<id>` | cache ouverte ou non (identifiant du type `01`) |

Les collectibles ne portent pas d'état propre : le journal fait foi (`GameData` possède l'`Item` ou non). Les murs et les caches s'ajoutent à un **groupe** pour vérifier au lancement que leurs identifiants sont uniques.

## Physique (couches nommées)

| Couche | Nom |
|---|---|
| 1 | Terrain |
| 4 | Player |
| 6 | MirroirElement |

À compléter lors de la révision des couches physiques.

## Rendu

Résolution de base **320×180**, stretch `canvas_items`, filtre `nearest`, plein écran. Rendu Forward Plus.

### Décor en parallaxe

Le décor est une scène à part (`CaveDecor`) composée de nœuds `Parallax2D` (un `scroll_scale` par plan). Le plan de jeu n'est pas dans cette scène. Un `TileSet` partagé (`.tres`) sert aux couches de terrain et de détails.

Valeurs de `scroll_scale` par plan : *à renseigner*.

### Ordre d'affichage (`z_index`)

Les écarts sont volontaires : ils laissent de la place pour insérer une couche sans tout renuméroter. Chaque catégorie a sa propre valeur ; ne pas en partager une avec le décor.

| z | Contenu |
|---|---|
| -30 | Fond de couleur (`ColorRect` de `CaveMap`) |
| -20 | Fond lointain (`CaveDecor`) |
| -10 | Fond proche (`CaveDecor`) |
| 0 | Terrain, murs, piques, torches, gravures |
| 1 | Loot, trigger d'énigme, décor posé derrière le joueur |
| 2 | Éléments d'énigme (dolmens, cristaux, miroirs) |
| 3 | Slimes |
| 4 | `BeamLight` |
| 5 | Joueur |
| 6 | Décor devant le joueur |
| 10 | Premier plan (parallaxe) |
| 100 | Guides d'édition (jamais visibles en jeu) |

`La Mort` (`Death`) est actuellement à 0 : à fixer (4 proposé). Le z de l'`UI` n'a pas d'effet sur le monde : l'ordre entre monde et interface dépend de la propriété `layer` du `CanvasLayer`.

Pour lister les `z_index` :

```text
grep -rn "z_index\|z_as_relative" --include=*.tscn --include=*.tres --include=*.gd .
```

## Entrées

Touches physiques (QWERTY de référence) : déplacement WASD / flèches / manette, saut `ui_accept`, attaque clic gauche, interaction `ui_interact` (W), journal `ui_journal` (E), carte `ui_map` (Tab), debug `!`. Le journal et la carte sont gérés par `UI.gd`. La pause (Échap) n'est pas implémentée.

## Traductions

`data/translations/dialogues.csv` est compilé en `.translation` (en / fr) et enregistré dans les paramètres du projet.

---

## À faire côté structure

- Déplacer `ressources/` (racine) dans `game/`.
- Nettoyer `game/ui/restes/`.
- Renseigner les `scroll_scale` et les couches physiques ci-dessus.
- Mettre à jour ce document quand la sauvegarde disque sera ajoutée.
