# Recette de La Part du silence

14 décembre 2026 UTC. Projet Godot 4.8 stable officiel `6b1d9928d`. Debian 13 x86-64, quota de quatre cœurs, 32 Gio de RAM, Mesa 25.0.7 llvmpipe LLVM 19, Xvfb 24 bits. Windows x64 via Wine 10. Les sources de jeu de la distribution correspondent au commit `e8ef2b8`.

## Systèmes et progression

`tests/check.sh` exécute la suite et les parcours en mode sans affichage. Chaque commande a un délai maximal, un contrôle du code de sortie et une vérification des marqueurs de réussite. Les deux exports ont été refaits après correction de la sensibilité de la souris. L’import et l’export n’ont signalé ni erreur ni avertissement.

| Exécution | Assertions système | Traversées intégrales |
| --- | --- | --- |
| Projet | [37/37](proofs/source-suite.txt) | [2/2](proofs/source-bot.txt) |
| Export Linux | [37/37](proofs/linux-suite.txt) | [2/2](proofs/linux-bot.txt) |
| Export Windows sous Wine | [37/37](proofs/wine-suite.txt) | [2/2](proofs/wine-bot.txt) |

Il s’agit des mêmes 37 vérifications répétées sur trois cibles. Elles portent sur la persistance des préférences, la validation des sauvegardes, les doublons, les fiches obligatoires, les réponses invalides et valides, le rétablissement du pupitre, l’accès aux postes, les murs, l’occultation, le bruit, la poursuite, la recherche, la patrouille, la capture, les menus, la réaffectation et les événements de boutons de manette. Aucun cas désactivé dans ces suites.

Le bot choisit les voies par A*, pilote le contrôleur à chaque pas et vérifie que la position reste navigable. Il vise les postes, active les interactions, range les pièces, saisit les réponses de référence, choisit chaque fin et vérifie le retour au titre après les crédits. Il n’écrit ni la position du joueur, ni son inventaire, ni l’état des verrous. Le Blanc reste actif, sans assistance. Chaque double parcours représente **4 281 pas physiques, 235 mètres et quatre captures**. Le second acte a ainsi testé la reprise après la première fiche puis après la seconde. Les trois cotes ont été validées pour chacune des deux fins. Aucune sortie du sol, attente bloquante ou fermeture inattendue observée. Le bot connaît les réponses et ne mesure pas la difficulté ni le temps de lecture.

[La recette d’entrée](proofs/input.txt) injecte des événements dans Godot avec `Input.parse_input_event`. Elle passe par le calibrage et le titre, avance, vérifie le blocage sur une colonne puis le contournement, tourne la caméra de 90°, prend une fiche et la relit, éteint la lampe, teste la position accroupie, la pause, la sauvegarde et le chargement. Les premiers essais ont permis de repérer une dépendance entre la rotation et l’échelle de la fenêtre. La caméra utilise désormais `screen_relative`.

## Rendu et performances

`tests/render.sh` lance les deux parcours avec le rendu OpenGL actif, en 768 × 432, horloge fixe de 10 images par seconde et pilote audio de test. L’horloge fixe permet de reproduire les commandes sans dépendre de la vitesse de rendu. Voir [Linux](proofs/graphics-linux.txt) et [Windows via Wine](proofs/graphics-wine.txt). Les diagnostics Xvfb et Wine sont détaillés dans [KNOWN_ISSUES.md](KNOWN_ISSUES.md). Les sorties de Wine conservent les messages de la couche de compatibilité.

Mesures sur l’export Linux à 1 920 × 1 080, sans limitation à une cadence fixe, avant la dernière correction d’entrée qui ne modifie pas le circuit de rendu. Pour chaque salle, la caméra parcourt l’allée en balayant les côtés, torche et menace actives. Dix trames de mise en route, puis 40 intervalles chronométrés au temps mural. Le coût de chargement initial est exclu. [Relevé brut](proofs/benchmark.txt).

| Salle | Images/s | Médiane | 95e centile | Appels de dessin en fin de passage |
| --- | ---: | ---: | ---: | ---: |
| Prêts | 4,26 | 229,94 ms | 288,26 ms | 382 |
| Dépôt | 4,89 | 197,84 ms | 259,25 ms | 409 |
| Réserve | 4,48 | 218,40 ms | 284,98 ms | 462 |

La cible de 60 images/s est hors de portée de ce rendu logiciel. Le test ne mesure pas les performances sur une carte graphique de milieu de gamme. Les principaux arbitrages sont l’occultation des travées, les niveaux de détail, les atlas partagés, le rebond précalculé, la limitation des ombres dynamiques à la lampe et la construction d’une seule salle à la fois.

## Revue audiovisuelle

- [Tranche verticale](proofs/prets.jpg). Une première capture de 12 secondes a révélé le texte miroir des plaques et une surexposition des fiches. Le second passage de 14,3 secondes confirme la correction des faces arrière, de la brillance du papier et du contraste des allées. L’arrêt des lecteurs audio et l’attente de vidage des flux ont résolu les fuites signalées à la fermeture.
- [Interface](proofs/ui.jpg). Revue des 18 vues, dont les six fiches, le réglage de la luminosité, les menus, les deux épilogues et les crédits.
- [Trois salles](proofs/montage.jpg). Prévisualisation Movie Maker à 4 images/s, correction de la distance de la poursuite, puis montage à 24 images/s. La prise finale intègre l’éclairage indirect du sol et la brume locale. Le film met en scène ses déplacements et ses cartons en temps réel simulé dans Godot. Il ne sert pas de preuve de traversée autonome.
- [Fichier final et mesures audio](proofs/media.txt). Le MP4 est décodable en entier, avec 1 680 images à 1 280 × 720 et deux flux de 70,000 secondes. La première version à 24 i/s atteignait –25,6 LUFS. Après relèvement de 3 dB, le mix donne –22,6 LUFS intégrés et –3,2 dBFS en crête vraie. Les niveaux mesurés montent pour l’annonce entre 29 et 34 s et la poursuite entre 61 et 65 s. Les canaux sont distincts et les quinze plans contiennent du signal, sans échantillon écrêté. Vérification avec `tests/media.sh`. Le jugement à l’écoute sur une sortie physique reste ouvert.
- Les deux exécutions graphiques sur les derniers exports se terminent avec le code 0 et les marqueurs des deux fins. Le message WinRT sous Wine ne bloque pas la traversée. Aucun plantage, blocage ou erreur de script observé sur ces scénarios.

Les tests ne couvrent pas Windows natif, le rendu sur GPU dédié, un périphérique physique de jeu, l’écoute sur casque ou un premier parcours par une personne extérieure.

## Branche niveau-continu-et-enigmes (14 décembre 2026)

Mêmes outils (Godot 4.8 stable `6b1d9928d`), sur les sources uniquement. Les exports n’ont pas été refaits sur cette branche.

| Exécution | Résultat |
| --- | --- |
| Suite de systèmes | [57/57](proofs/source-suite.txt) (37 d’origine + 20 nouvelles) |
| Traversées sans affichage | [2/2](proofs/source-bot.txt), 6 653 pas physiques, 355 m, 4 captures, dont un aller-retour par la porte |
| Traversées avec rendu OpenGL (llvmpipe, Xvfb, 768 × 432) | [2/2](proofs/graphics-source.txt) |
| Recette d’entrée | [PASS](proofs/input.txt) |

Nouvelles vérifications : porte fermée avant la cote ; ancienne cote refusée et Blanc envoyé au pupitre ; porte ouverte après la cote dans les deux salles ; le Blanc ne franchit pas la porte ; passage dans la salle suivante et son propre Blanc ; retour dans une salle résolue ; sauvegarde de la salle la plus avancée ; présence dans le décor de chaque indice nécessaire (plaques, caisses, bobines) ; les huit bobines totalisent neuf voix.

Mesure llvmpipe à 960 × 540 (outil `--bench` d’origine), avant → après : Prêts 6,84 → 6,51 i/s, Dépôt 6,96 → 6,54, Réserve 6,46 → 6,28. Revue des indices dans le décor : `tests/review_shots.gd` (plaques lisibles, étiquettes des caisses déplacées au-dessus des fiches collées, étiquettes des bobines déplacées sur la façade des machines).
