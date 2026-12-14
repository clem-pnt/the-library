# Journal de production
## 01 • Conception
Dépôt initial vide. Debian 13, 4 cœurs de quota, 32 Gio, 60 Gio libres, aucun GPU exposé. Blender 4.3.2, Python, FFmpeg. Godot 4.8 stable et modèles Windows/Linux obtenus du dépôt officiel et vérifiés par SHA-512. API Poly Haven inaccessible (403), fabrication locale des matières. Format narratif court en trois actes. Prochaine étape : produire et filmer les Prêts sous Mesa.

## 02 • Tranche verticale
Prêts construits dans Blender et instanciés sous Godot. Deux prises Movie Maker en rendu logiciel. Le premier montage a révélé du texte miroir et des fiches brûlées. Faces arrière retirées, exposition reprise, texture de fiche indépendante de la lampe, ombres de contact, poussière et étalonnage ajoutés. Revue du second montage de 14,3 s (voir proofs/prets.jpg), crête –4,3 dBFS, sortie audio propre après arrêt explicite. La prise met en scène lecture, Blanc et déverrouillage, avec déplacements dirigés et solution injectée pour la caméra. Le test de parcours réel reste à faire. Prochaine étape : deux autres salles, menus et fins.

## 03 • Fonds municipal
Trois salles jouables. Le Dépôt conserve les marques de crue et des caisses qui dévient le parcours. La Réserve possède ses magnétophones et ses fiches suspendues. Six pièces, trois annonces, deux issues. Intégration du titre, du calibrage, de l’inspection 3D, des commandes manette, des réglages et des sauvegardes. Prochaine étape : traversées par agent, tests d’états et revue des trois salles.

## 04 • Traversées et première recette
Le bot franchit les deux dénouements sur la scène, 4 411 pas physiques et quatre captures. Tests de systèmes sur les deux premières distributions. Suppression de la dépendance au clavier physique en mode sans affichage. Attente du drainage des flux audio avant la fermeture. Revue des 18 écrans, des trois salles et de la bande-annonce provisoire à 4 i/s. Correction de la distance de poursuite dans le montage. Prochaine étape : éclairage local, seconde recette des binaires et performances.

## 05 • Éclairage et validation
Occultation par le cœur des rayonnages, réponse des suspensions au passage du Blanc, brume locale intégrée sur le rayon de vue et calcul hors ligne d'un rebond diffus sur le sol. Saisie physique des chiffres sur AZERTY et six vérifications de boutons de manette supplémentaires. Exports sans avertissement. 37 assertions et les deux parcours passent sur sources et sur chaque distribution en mode sans affichage. 235 m et quatre captures sur le double parcours final. Mesures à 1 920 × 1 080 sur llvmpipe. Prochaine étape : vérification graphique, capture finale et emballage.

## 06 • Entrées
Le premier parcours d’événements clavier s’est arrêté sur une colonne. La recette vérifie maintenant le contact puis le contournement. L’essai a également mis en évidence une rotation dépendante de la mise à l’échelle de la fenêtre. La caméra lit désormais le déplacement physique à l’écran. Reprise des exports et de la recette. Les contrôles de saisie couvrent calibrage, menu, déplacement, visée, interaction, relecture, lampe, position basse, sauvegarde et reprise. Prochaine étape : vérifier les preuves finales et les archives.

## 07 • Livraison
Les deux programmes exportés ont parcouru les deux branches avec et sans affichage. Capture finale de 70 secondes en H.264 stéréo, contrôlée par décodage, planche de vues et mesures par plan. Mix relevé de 3 dB. Documentation, licences et preuves intégrées aux distributions. Les fichiers de diffusion sont reconstruits dans dist/ et restent hors Git. Les limites matérielles, le périmètre et les diagnostics externes figurent dans KNOWN_ISSUES.md.

## 08 • Niveau continu et énigmes (branche `niveau-continu-et-enigmes`)
Reprise par Claude. Les trois salles sont construites ensemble et reliées par des portes latérales : la cote juste ouvre la porte, on revient librement en arrière, chaque salle garde son Blanc. Les énigmes ne s’énoncent plus elles-mêmes : la cote I croise une fiche avec les plaques des allées et l’ordre du récit (837), la cote II demande de déduire des heures et de lire les secteurs sur les caisses (381), la cote III impose de compter huit bobines dont deux cachées dans les salles précédentes (000). Une cote fausse attire le Blanc. 57 assertions, deux parcours avec aller-retour, rendu OpenGL vérifié. Prochaine étape : passe graphique et paquets de distribution.

## 09 • Choisir Forward+ ou Compatibilité au démarrage
Départ f7194c3. Référence et rendu capturés, saturation absente, 57 assertions et deux fins validées. Le volume Vulkan et le contraste des reliefs sont visibles. La bascule par qualite.cfg est vérifiée. Étape suivante, lumière indirecte et puits de jour.

## 10 • Éclairer les nefs par les verrières et VoxelGI
Essais SDFGI et VoxelGI, 902 et 526 ms de calcul graphique par image de revue sur llvmpipe. Trois volumes à deux rebonds retenus. Ombres des suspensions, SSAO et SSIL en haute qualité. Portes encore sombres. 57/57, 2/2.

## 11 • Relief, usure et patines
Les cartes de normales et de rugosité cassent les reflets du parquet et du carrelage. Dans matieres.jpg la porte latérale et les caractères en bout de travée restent à reprendre. Son sans écrêtage, 57/57 et 2/2.

## 12 • Seuils et inscriptions du fonds
Le vantail coulisse dans la paroi. Les deux appliques soulignent l’arche. Après correction de l’émission excessive, je lis les 37 inscriptions de face à deux mètres. Les deux plaques cachées passent sur le pilier. Le bot interroge le texte associé aux surfaces texturées, mêmes assertions. Portes et réverbération contrôlées par film et niveaux. 57/57, 2/2.

## 13 • Le Blanc froisse son reflet
83 feuillets, deux sources froides et des stries mobiles. La réfraction se concentre sur le Blanc en vue directe à moins de six mètres. Sur blanc.jpg le contour se brise et le texte reste stable à distance. Son sans écrêtage. 57/57, 2/2.

## 14 • Rayonnages continus et objets de travail
Les volumes complets restent visibles au-delà de dix mètres. Les bureaux reçoivent livres, plumiers, poids et bandes selon leur usage. Nouvelle cuisson des trois volumes. Pas de saut de géométrie repéré dans details, les deux portes restent libres. 57/57, 2/2. Le plus bas relevé en Compatibilité à 960 × 540 est 9,43 i/s.

## 15 • De la nef au Dépôt
Forward+ donne 2,21 / 2,12 / 1,89 i/s sur le processeur du banc. Le film de 70 s passe de l’arche éclairée à la travée bleue entre 34 et 39 s. J’ai contrôlé ce travelling et le montage par planches, puis décodé la piste AAC après normalisation en deux passes. Mesures du fichier livré dans proofs/v11/media.txt, −16,2 LUFS et −1,6 dBTP.

## 16 • Cinq distributions vérifiables
Les préréglages 4.8 produisent les versions Linux, Windows et macOS universelle. Le premier test des icônes PE a repéré le remplacement du sceau par le thème NSIS. J’ai déclaré les deux icônes directement dans le thème et recommencé la construction, l’installation et la désinstallation. Les deux raccourcis apparaissent, puis disparaissent. Les 223 entrées de chacun des PCK Windows et macOS passent la vérification de contenu. Test du lanceur AppImage avec extraction automatique, 57/57 et 2/2.

La matrice de recette couvre le projet et les exports Linux et Windows, avec et sans affichage. Les 12 couples suite et parcours aboutissent à 57/57 et 2/2. Les exécutions graphiques sous Wine conservent un avertissement de mesure du blanc SDR et des messages sur les affinités de fils. Le contrôle strict des journaux signale ces avertissements, même si les assertions passent.

## 17 • Recette finale et dépôt GitHub
La dernière planche Forward+ confirme que le vantail laisse les deux seuils libres. Les 37 inscriptions restent lisibles à deux mètres dans les deux qualités. La sélection du moteur a été contrôlée sur trois démarrages successifs. Le test après capture donne 57/57 et 2/2. Les données de jeu et le script du Blanc sont identiques à ceux de f7194c3.

Une reconstruction depuis une archive propre avec le film déjà validé passe les contrôles des cinq paquets. L’envoi direct vers uploads.github.com était indisponible. Le job ponctuel GitHub Actions 49333883209 a contrôlé les empreintes des fichiers préparés et joint les sept fichiers au brouillon 1.1.0. Les empreintes SHA-256 fournies par GitHub correspondent aux copies locales. Le workflow ponctuel est retiré après cette vérification.
