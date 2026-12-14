# Fabrication et architecture

## Exécution

La scène texte `game/hall.tscn` possède une racine Node3D. Le projet utilise Godot 4.8 standard, Forward+ par défaut ou Compatibilité après redémarrage et une simulation à 60 Hz. Aucun module natif, compte distant, téléchargement de ressources ou service réseau n’est nécessaire au jeu.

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

Les fichiers JSON sont inclus par les trois préréglages d’export. `rooms.json` décrit les rangées, postes, matières, ambiance, fiches, annonces et cotes. `story.json` contient les séquences narratives, `settings.json` les réglages et codes physiques par défaut. L’identité d’une pièce est le double de l’indice de salle plus l’indice local de la fiche. L’interface et les libellés de commandes sont en français dans les scripts.

## Simulation

Un mètre vaut une unité. Chaque salle est un plan de 16 × 24 mètres. Le sol ne comporte ni escalier ni trou. Le contrôleur intègre la vitesse sur les deux axes horizontaux, avec une limite de vitesse diagonale et une marge de 32 cm autour des obstacles. La hauteur de caméra et le mouvement de tête sont indépendants des collisions. Les pas correspondent à une distance parcourue. La caméra lit la souris en pixels écran, indépendamment de l’étirement du canevas. Une cible doit être à moins de 2,55 m dans le cône de visée.

Les obstacles servent aussi à couper les lignes de vue et à remplir une grille A* de 25 cm. Les diagonales coupant les angles solides sont interdites. Le Blanc lisse sa trajectoire par visibilité, s’oriente vers sa prochaine étape et ne poursuit que la dernière position observée. Le rayon d’audition varie de 1,2 à 13 m avant atténuation par le tapis. La portée visuelle de 6,3 m passe à 9,5 m avec une lampe et diminue de moitié en position basse. Un délai de grâce protège l’arrivée. La lecture, le dossier et les menus suspendent le déplacement du Blanc. Les boucles d’ambiance restent audibles.

Le mode d’accessibilité ralentit l’horloge de l’agent. La capture ramène à l’entrée après deux secondes. L’état persistant contient le numéro de salle, les fiches et le déverrouillage. Les données de test ont le préfixe `qa_`. Le point de reprise final reste disponible après les crédits.

## Image et son

`tools/mill.py` produit une bibliothèque glTF binaire sous Blender. Les modèles sont assemblés en mètres avec les UV par face. Le transfert passe de Y vertical à Z vertical dans Blender, puis revient en Y vertical à l’export. Chaque nom de matériau est associé à une finition au chargement. Un atlas de cent dos imprimés, des dimensions tirées avec une graine fixe et trois variantes de rayons alimentent les deux faces des meubles. Les décalages de l’atlas correspondent à des dos entiers et la teinte varie selon le meuble. La façade simplifiée à dix mètres a été retirée. L’import conserve les niveaux de détail du maillage. Les noyaux des rayonnages servent d’occulteurs.

Les suspensions et la torche projettent des ombres en qualité haute. Chaque salle possède son propre volume VoxelGI à deux rebonds. Le calcul préalable encode la géométrie statique. La lumière réagit ensuite à l’éclairage de la scène. Forward+ ajoute le brouillard volumétrique, SSAO et SSIL. Les surfaces utilisent une texture de couleur, une normale et les canaux rouge et vert d’une carte d’occlusion et de rugosité. Le bois, les tapis, le marbre, le papier et le carrelage sont préparés par `tools/finish.py`. L’ancien rebond peint au sol n’est plus utilisé.

La qualité basse utilise OpenGL, une brume de distance et des halos de proximité. À la sortie des options, `qualite.cfg` mémorise le moteur demandé pour le redémarrage. Le jeu ne change pas de moteur en pleine partie.

Les inscriptions sont composées à partir de `rooms.json` avec `tools/lettering.py`. Le jeu associe chaque image aux mots vérifiés par le bot. La distorsion autour du Blanc se calcule dans `grade.gdshader`. La caméra projette la position du Blanc sur l’écran quand il est visible à moins de six mètres. L’effet disparaît derrière un obstacle. L’interface est dessinée ensuite.

Les fichiers son sont des WAV mono 24 kHz. Les oscillateurs et bruits filtrés sont calculés hors ligne. Les pas du lecteur sont centrés. Craquements et souffle du Blanc sont localisés dans la scène. Les couches de tension et de fond s’atténuent après une cote validée. Les annonces de service sont synthétisées et filtrées hors ligne.

## Reproduire sous Linux

Utiliser Godot 4.8 stable standard avec les trois modèles officiels `linux_release.x86_64`, `windows_release_x86_64.exe` et `macos.zip` dans `$XDG_DATA_HOME/godot/export_templates/4.8.stable/` ou le dossier Godot par défaut. Les archives officielles ont été contrôlées avec les [sommes SHA-512 de Godot](https://github.com/godotengine/godot/releases/download/4.8-stable/SHA512-SUMS.txt).

La construction utilise Bash, Python 3, Pillow, NumPy, Inkscape, NSIS avec cible amd64-unicode, squashfs-tools, zip, tar, gzip, curl, FFmpeg et ffprobe. Pour la capture, prévoir un affichage Vulkan. Le lanceur AppImage de type 2 est téléchargé et contrôlé par SHA-256. Si la version `continuous` a changé, fournir le fichier vérifié de cette version avec `APPIMAGE_RUNTIME=/chemin/runtime-x86_64`. L’empreinte est inscrite dans le script.

```bash
tools/pack.sh
```

Cette commande importe les ressources, lance les trois exports dans `dist/stage/`, crée les cinq distributions et produit la bande-annonce puis le manifeste dans `dist/v11/`. Le film est capturé hors ligne en 720p, avec une normalisation en deux passes et une mesure après encodage AAC. Pour refaire seulement les paquets après une capture validée, placer le MP4 dans `dist/v11/` et lancer `REUSE_MOVIE=1 tools/pack.sh`. Le film sera contrôlé de nouveau. Pour les seuls exécutables, lancer `tools/export.sh`.

### Recette

```bash
python3 tests/packages.py
tests/appimage.sh
tests/quality.sh
tests/check.sh linux
WINE64=/chemin/vers/wine64 WINEDLLOVERRIDES='coremessaging=' tests/check.sh wine
WINEPREFIX=/chemin/vers/prefixe-de-test WINE64=/chemin/vers/wine64 tests/installer.sh
godot --path game --rendering-method gl_compatibility --resolution 960x540 --audio-driver Dummy -- --bench
godot --path game --rendering-method forward_plus --resolution 960x540 --audio-driver Dummy -- --bench
tests/revue.sh apres forward_plus
tests/revue.sh indices-haute forward_plus
tests/revue.sh indices-apres gl_compatibility
```

Utiliser un préfixe Wine de test déjà initialisé. Les tests de l’installateur refusent de remplacer une installation existante. Pour le parcours graphique Linux sous Xvfb, utiliser un écran de 1 920 × 1 080 en 24 bits, `-extension MIT-SHM` et `GL_DRIVER=opengl3_es` avec Mesa. Les contrôles fonctionnels et le contrôle strict des diagnostics ont des résultats distincts sous Wine. Voir [KNOWN_ISSUES.md](KNOWN_ISSUES.md). Les planches et journaux de cette version sont dans `proofs/v11/`.

### Régénération facultative

Les éléments de jeu sont versionnés. Pour les reconstruire, utiliser Blender 4.3.2, Python 3, NumPy 2.3.5, SciPy 1.17.0, Pillow 13.0.0 et eSpeak NG 1.52 avec les données françaises. Les polices nécessaires sont fournies. Les commandes ci-dessous remplacent les sorties correspondantes dans `game/`.

```bash
python3 tools/paint.py
python3 tools/finish.py
python3 tools/lettering.py
blender -b -t 3 -P tools/mill.py
python3 tools/sound.py
godot --headless --path game --import
godot --path game --rendering-method forward_plus --resolution 256x144 --audio-driver Dummy -s ../tests/bake.gd -- --bake
```

Les graines de synthèse sont fixes. Les versions des bibliothèques et des encodeurs peuvent modifier les octets des sorties.
