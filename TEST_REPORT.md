# Recette de La Part du silence 1.1.0

14 décembre 2026. Godot 4.8 stable officiel `6b1d9928d`, Debian 13 x86-64, quatre cœurs de quota, 32 Gio, Mesa 25.0.7 llvmpipe LLVM 19, Xvfb 24 bits, Wine 10. Les sources de jeu partent de `f7194c3` sur `niveau-continu-et-enigmes`. Les fichiers de données et le script de l’IA sont inchangés.

## Résultat

Chaque case réunit la suite de 57 assertions et les deux fins, avec un lien par journal. Les douze exécutions ont passé les contrôles fonctionnels. **La vérification stricte des journaux reste en échec sous Wine avec affichage**. Un avertissement concerne la luminosité SDR de l’écran virtuel. Voir les [limites](KNOWN_ISSUES.md).

| Cible | Compatibilité avec affichage | Forward+ avec affichage | Basse sans affichage | Haute sans affichage |
| --- | --- | --- | --- | --- |
| Projet | [57/57](proofs/v11/tests/source-gl_compatibility-screen-suite.txt) · [2/2](proofs/v11/tests/source-gl_compatibility-screen-bot.txt) | [57/57](proofs/v11/tests/source-forward_plus-screen-suite.txt) · [2/2](proofs/v11/tests/source-forward_plus-screen-bot.txt) | [57/57](proofs/v11/tests/source-gl_compatibility-headless-suite.txt) · [2/2](proofs/v11/tests/source-gl_compatibility-headless-bot.txt) | [57/57](proofs/v11/tests/source-forward_plus-headless-suite.txt) · [2/2](proofs/v11/tests/source-forward_plus-headless-bot.txt) |
| Linux x86-64 | [57/57](proofs/v11/tests/linux-gl_compatibility-screen-suite.txt) · [2/2](proofs/v11/tests/linux-gl_compatibility-screen-bot.txt) | [57/57](proofs/v11/tests/linux-forward_plus-screen-suite.txt) · [2/2](proofs/v11/tests/linux-forward_plus-screen-bot.txt) | [57/57](proofs/v11/tests/linux-gl_compatibility-headless-suite.txt) · [2/2](proofs/v11/tests/linux-gl_compatibility-headless-bot.txt) | [57/57](proofs/v11/tests/linux-forward_plus-headless-suite.txt) · [2/2](proofs/v11/tests/linux-forward_plus-headless-bot.txt) |
| Windows x64 sous Wine | [57/57](proofs/v11/tests/wine-gl_compatibility-screen-suite.txt) · [2/2](proofs/v11/tests/wine-gl_compatibility-screen-bot.txt) | [57/57](proofs/v11/tests/wine-forward_plus-screen-suite.txt) · [2/2](proofs/v11/tests/wine-forward_plus-screen-bot.txt) | [57/57](proofs/v11/tests/wine-gl_compatibility-headless-suite.txt) · [2/2](proofs/v11/tests/wine-gl_compatibility-headless-bot.txt) | [57/57](proofs/v11/tests/wine-forward_plus-headless-suite.txt) · [2/2](proofs/v11/tests/wine-forward_plus-headless-bot.txt) |

Les essais graphiques de `tests/check.sh` utilisent une fenêtre de 480 × 270 et une horloge fixe pour reproduire les entrées. Les journaux identifient le moteur réellement actif. OpenGL ES via EGL sur Linux et OpenGL sous Wine servent au parcours Compatibilité. Forward+ utilise Vulkan dans les deux cas. En mode sans affichage, Godot utilise le pilote factice. Ces essais vérifient la logique avec les deux méthodes demandées. Les mesures de performance sont séparées.

Le bot franchit les portes, revient sur ses pas et atteint les deux écrans de crédits. Chaque double traversée représente 6 653 pas physiques, 355 m et quatre captures. Les trois cotes, les contrôles de collision et les 57 assertions sont conservés. Le collecteur de textes du bot lit aussi l’inscription associée aux surfaces texturées. La lecture des pixels est vérifiée séparément sur les planches. La [recette des entrées](proofs/v11/tests/input.txt) passe. Le [test de redémarrage](proofs/v11/restart.txt) vérifie la séquence haute, basse, haute à partir des préférences écrites par le menu.

## Budget de rendu

Outil `--bench`, projet à 960 × 540, torche et menace actives. Dix trames de mise en route et quarante intervalles au temps mural par salle. Le seuil vaut 80 % du dernier relevé de la branche de départ. Le plus faible débit observé en qualité basse est de 9,43 i/s. Les trois seuils sont dépassés.

| Salle | Référence | Seuil | [Basse](proofs/v11/basse.txt) | [Haute](proofs/v11/haute.txt) |
| --- | ---: | ---: | ---: | ---: |
| Prêts | 6,51 | 5,208 | 10,82 | 2,21 |
| Dépôt des eaux | 6,54 | 5,232 | 9,43 | 2,12 |
| Réserve des voix | 6,28 | 5,024 | 10,03 | 1,89 |

Débits en images par seconde sur processeur. Pas de périphérique graphique physique disponible pour mesurer le 1080p. En revue Movie Maker, SDFGI demandait environ 902 ms par image côté rendu contre 526 ms pour le premier essai VoxelGI. Ce sont deux captures de travail distinctes du banc final.

## Revues de l’image et du son

Les [planches par jalon](proofs/v11/README.md) couvrent les trois salles et les deux seuils. Les 37 inscriptions ont été relues à deux mètres à partir de captures 1080p dans les deux qualités. Après correction de l’émission excessive et des plaques masquées, je n’ai relevé ni mot tronqué ni texte en miroir sur ces vues. Aucun vantail dans le passage ni changement de façade à dix mètres observé sur les plans finaux. La revue par échantillonnage ne couvre pas tous les angles de caméra.

Le [film](proofs/v11/montage.jpg) a été rendu avec Movie Maker en Forward+ à 1 280 × 720, 12 images/s, pendant 70 s. Le [passage de porte](proofs/v11/seuil.jpg) se situe entre 34 et 39 s. Décodage H.264 et AAC intégral, analyse par plan et mesure EBU R128 après encodage, **−16,2 LUFS intégrés et −1,6 dBTP**. [Mesures](proofs/v11/media.txt). Pas d’écoute au casque.

## Distribution

- Les [contrôles des archives](proofs/v11/packages.txt) comparent les exécutables Linux et Windows aux exports testés. Les deux fichiers PE portent le nom et la version du jeu, avec des icônes de 16 à 256 pixels.
- [NSIS](proofs/v11/installer.txt) a installé les fichiers sous le compte de test, créé les raccourcis du bureau et du menu Démarrer, puis retiré le tout en mode silencieux.
- [AppImage](proofs/v11/appimage.txt) a passé l’extraction, la comparaison de l’exécutable, la vérification des icônes et de l’entrée de bureau, puis la suite et les deux parcours via `--appimage-extract-and-run`.
- macOS a fait l’objet d’un contrôle structurel du ZIP, du plist, de l’icône, du droit d’exécution, des tranches arm64 et x86-64 et des 223 entrées du PCK Godot, tailles et empreintes internes comprises. Aucune exécution sur Mac.
- Le [manifeste SHA-256](proofs/v11/SHA256SUMS.txt) couvre les cinq distributions et le film. Les sept fichiers joints, manifeste compris, ont été comparés aux empreintes retournées par GitHub.

## Paquets .deb, .rpm et .msi (branche `paquets-deb-rpm-msi`)

Construits par `tools/distro.sh` à partir des archives publiées de la release v1.1.0, dont les sommes SHA-256 ont été vérifiées avant usage. Aucun réexport du jeu.

| Paquet | Vérification | Résultat |
| --- | --- | --- |
| `.deb` (amd64) | `lintian` ; installation `dpkg -i` sur Ubuntu 24.04 ; suite et deux traversées lancées par `/usr/games/la-part-du-silence` ; désinstallation | 57/57, 2/2, désinstallation propre (aucun fichier restant dans `/opt` ni `/usr/games`) |
| `.rpm` (x86_64) | installation dans une racine isolée ; empreinte de l'exécutable ; suite | exécutable identique à l'archive testée, 57/57 |
| `.msi` (x64) | tables `Directory` et `Shortcut` ; extraction `msiextract` ; empreintes | `Sorne.exe` et `Sorne.pck` identiques au ZIP testé ; raccourcis Menu Démarrer et Bureau présents |

Erreurs `lintian` restantes, propres à la politique de l'archive Debian et assumées pour un paquet tiers : fichiers dans `/opt`, bibliothèques intégrées à l'exécutable Godot (freetype, libjpeg, jsoncpp). Non vérifié : installation `.rpm` sur une vraie Fedora/openSUSE, installation `.msi` sur Windows (pas de Windows ni de Wine ici). Le `.msi` pèse 190 Mo, car `wixl` ne compresse pas le cabinet ; l'installateur NSIS existant reste le choix conseillé pour un particulier.
