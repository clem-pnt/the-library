# Fabrication et architecture

## Exécution

La scène texte `game/hall.tscn` possède une racine Node3D. Le projet utilise Godot 4.8 standard, le rendu GL Compatibility et une simulation à 60 Hz. Aucun module natif, compte distant, téléchargement de ressources ou service réseau n’est nécessaire au jeu.

| Fichier dans `game/scripts/` | Rôle |
| --- | --- |
| `game.gd` | Orchestration de la partie, états de l’interface et transitions, contrôles et sauvegarde des points de reprise |
| `room.gd` | Construction de la salle, affectation des matériaux aux maillages, éclairage, obstacles, cibles et grille de navigation |
| `white.gd` | Perception et automate du Blanc. Sans dépendance au rendu |
| `record.gd` | Lecture et vérification des dossiers, écriture temporaire puis renommage |
| `hud.gd` | Interface 2D et détection des zones cliquables en coordonnées logiques 1 280 × 720 |
| `mixer.gd` | Pistes synchrones, sons ponctuels, sources 3D, bus de réverbération et limiteur |
| `bot.gd` | Tests de systèmes et pilote de traversée |
| `tour.gd` | Séquencier de capture et mesure chronométrée |

Les fichiers JSON sont inclus par les deux préréglages d’export. `rooms.json` décrit les rangées, postes, matières, ambiance, fiches, annonces et cotes. `story.json` contient les séquences narratives, `settings.json` les réglages et codes physiques par défaut. L’identité d’une pièce est le double de l’indice de salle plus l’indice local de la fiche. L’interface et les libellés de commandes sont en français dans les scripts.

## Simulation

Un mètre vaut une unité. Chaque salle est un plan de 16 × 24 mètres. Le sol ne comporte ni escalier ni trou. Le contrôleur intègre la vitesse sur les deux axes horizontaux, avec une limite de vitesse diagonale et une marge de 32 cm autour des obstacles. La hauteur de caméra et le mouvement de tête sont indépendants des collisions. Les pas correspondent à une distance parcourue. La caméra lit la souris en pixels écran, indépendamment de l’étirement du canevas. Une cible doit être à moins de 2,55 m dans le cône de visée.

Les obstacles servent aussi à couper les lignes de vue et à remplir une grille A* de 25 cm. Les diagonales coupant les angles solides sont interdites. Le Blanc lisse sa trajectoire par visibilité, s’oriente vers sa prochaine étape et ne poursuit que la dernière position observée. Le rayon d’audition varie de 1,2 à 13 m avant atténuation par le tapis. La portée visuelle de 6,3 m passe à 9,5 m avec une lampe et diminue de moitié en position basse. Un délai de grâce protège l’arrivée. La lecture, le dossier et les menus suspendent le déplacement du Blanc. Les boucles d’ambiance restent audibles.

Le mode d’accessibilité ralentit l’horloge de l’agent. La capture ramène à l’entrée après deux secondes. L’état persistant contient le numéro de salle, les fiches et le déverrouillage. Les données de test ont le préfixe `qa_`. Le point de reprise final reste disponible après les crédits.

## Image et son

`tools/mill.py` produit une bibliothèque glTF binaire sous Blender. Les modèles sont assemblés en mètres avec les UV par face. Le transfert passe de Y vertical à Z vertical dans Blender, puis revient en Y vertical à l’export. Chaque nom de matériau est associé à une finition au chargement. Un atlas de cent dos imprimés, des dimensions tirées avec une graine fixe et trois variantes de rayons alimentent les deux faces des meubles. Au-delà de 10 m une version à façades simplifiées remplace les livres individuels. L’import génère également des niveaux de détail. Les noyaux des rayonnages servent d’occulteurs.

La torche projette des ombres. Les suspensions perdent de l’intensité près du Blanc. `tools/bounce.py` évalue hors ligne l’éclairement de surfaces diffuses représentant parois et rayonnages et projette un rebond sur une grille au sol. `floor.gdshader` applique ce résultat en coordonnées du monde. Le calcul ignore les occultations secondaires et le mobilier mobile. `mist.gdshader` intègre une densité radiale sur des ellipsoïdes autour des lampes, tronqués à la profondeur opaque. Une brume de distance complète ces volumes. `grade.gdshader` applique l’étalonnage, le grain, la vignette et la montée de danger avant le dessin de l’interface.

Les fichiers son sont des WAV mono 24 kHz. Les oscillateurs et bruits filtrés sont calculés hors ligne. Les pas du lecteur sont centrés. Craquements et souffle du Blanc sont localisés dans la scène. Les couches de tension et de fond s’atténuent après une cote validée. Les annonces de service sont synthétisées et filtrées hors ligne.

## Reproduire sous Linux

À la racine, avec l’exécutable officiel Godot 4.8 stable dans le PATH. Les deux modèles de la version correspondante, `linux_release.x86_64` et `windows_release_x86_64.exe`, doivent se trouver sous `$XDG_DATA_HOME/godot/export_templates/4.8.stable/` ou dans le chemin utilisateur Godot par défaut. Les archives officielles ont été contrôlées avec les [sommes SHA-512 de la publication](https://github.com/godotengine/godot/releases/download/4.8-stable/SHA512-SUMS.txt).

```bash
tools/export.sh
tests/check.sh
# Inclure l’exécutable Windows dans les contrôles si Wine est disponible
WINE64=/chemin/vers/wine64 tests/check.sh
# Les commandes suivantes demandent un affichage OpenGL
tests/render.sh
dist/Linux/Sorne.x86_64 --resolution 1920x1080 --audio-driver Dummy -- --bench
godot --path game --audio-driver Dummy -s ../tests/screens.gd -- --check-ui
tools/movie.sh
tests/media.sh
tools/pack.sh
```

Sous Xvfb, utiliser un écran virtuel 24 bits de 1 920 × 1 080 et Mesa llvmpipe. Les captures d’interface vont dans `/tmp/sorne-??.jpg`. Le séquencier de Movie Maker pilote des plans dans les vraies salles, avec des cartons, des poses dirigées et les sons du moteur. La bande-annonce est indépendante du parcours de validation. FFmpeg conserve 70 secondes en H.264 et AAC. Le script de conditionnement archive le dernier commit Git et les distributions de `dist/`. Les archives distribuables restent hors du dépôt.

### Régénération facultative

Les éléments de jeu sont versionnés. Pour les reconstruire, utiliser Blender 4.3.2, Python 3, NumPy 2.3.5, SciPy 1.17.0, Pillow 13.0.0 et eSpeak NG 1.52 avec les données françaises. Les polices nécessaires sont fournies. Les quatre commandes ci-dessous remplacent les sorties correspondantes dans `game/`.

```bash
python3 tools/paint.py
python3 tools/bounce.py
blender -b -t 3 -P tools/mill.py
python3 tools/sound.py
godot --headless --path game --import
```

Les graines de synthèse sont fixes. Les versions des bibliothèques et des encodeurs peuvent modifier les octets des sorties.
