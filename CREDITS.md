# Crédits et licences

**La Part du silence** est une fiction originale créée dans le cadre de ce projet. Sorne, ses archives, Jeanne Varet et les personnages du récit sont imaginaires.

- Conception, textes, programmation, direction artistique, modélisation procédurale, musique, bruitages, tests et montage — Codex.
- Modèles et UV — outils locaux `tools/mill.py` et [Blender 4.3.2](https://www.blender.org/about/license/), GPL. L’export glTF est généré à partir de primitives et de maillages construits par le script. Blender n’est pas redistribué.
- Matières, images de reliure, horloge, cartes et lumière indirecte — `tools/paint.py`, `tools/bounce.py`, NumPy, Pillow et SciPy. Le sceau est dessiné en SVG. Aucun matériau, modèle ou enregistrement extérieur n’a été incorporé depuis Poly Haven, ambientCG ou Freesound.
- Musique, nappes, pas, impulsions et froissements — synthèse originale de `tools/sound.py`. Voix de l’automate — signal français synthétisé par [eSpeak NG 1.52](https://github.com/espeak-ng/espeak-ng), GPL v3 ou ultérieure, puis filtré. Seuls les rendus sonores des répliques originales sont intégrés.
- Typographie — [Liberation Serif, Sans et Mono](https://github.com/liberationfonts/liberation-fonts). Digitized data copyright © 2010 Google Corporation, Reserved Font Names Arimo, Tinos and Cousine. Copyright © 2012 Red Hat, Inc., Reserved Font Name Liberation. SIL Open Font License 1.1. Texte dans `game/art/FONT_LICENSE.txt` ou `licenses/FONT_LICENSE.txt` dans les distributions.
- [Godot Engine](https://godotengine.org/license/) 4.8 stable, licence MIT. Copyright © 2014-present Godot Engine contributors, © 2007–2014 Juan Linietsky et Ariel Manzur. Licence et notices tierces de la version distribuée dans `licenses/GODOT_LICENSE.txt` et `licenses/GODOT_COPYRIGHT.txt`. Sources des notices dans [le tag officiel 4.8-stable](https://github.com/godotengine/godot/tree/4.8-stable).
- Captures produites avec Godot Movie Maker. Encodage et mesures avec [FFmpeg](https://ffmpeg.org/legal.html). Ces outils de fabrication et les programmes de test Wine, Xvfb et Mesa ne sont pas inclus dans les distributions.

Les licences des outils et composants ci-dessus restent celles de leurs auteurs. Ce document n’accorde aucune licence supplémentaire sur le jeu.

## Édition 1.1.0

- Textures de surface, plaques, pochoirs et cartons manuscrits générés par `tools/finish.py` et `tools/lettering.py`. Éclairage indirect par les volumes VoxelGI de Godot.
- [Caveat](https://github.com/google/fonts/tree/main/ofl/caveat), The Caveat Project Authors, SIL OFL 1.1, licence dans `licenses/Caveat.txt`. Seules les inscriptions rasterisées sont embarquées dans le jeu.
- Les notices de la voix synthétique française se trouvent dans `licenses/eSpeak-NG.txt` et `licenses/GPL-3.txt`.
- Lanceur [AppImage de type 2](https://github.com/AppImage/type2-runtime) sous licence MIT, copie dans `licenses/AppImage.txt`. Installateur Windows généré avec [NSIS](https://nsis.sourceforge.io/License).
