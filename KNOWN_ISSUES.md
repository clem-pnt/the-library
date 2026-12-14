# Limites connues

## Validation matérielle et compatibilité

- Aucun GPU matériel n’est exposé à l’instance Debian 13. Le rendu est assuré par Mesa llvmpipe sur quatre cœurs de quota. L’export Linux a donné de 4,26 à 4,89 images par seconde en 1080p dans ce contexte. Les 60 FPS sur PC de milieu de gamme restent un objectif à vérifier. Les 24 images par seconde de la bande-annonce résultent d’une capture hors ligne.
- Le programme Windows x64 est testé sous Wine 10.0. Il reste à l’essayer sur Windows natif. Wine signale des fonctions non implémentées concernant notamment le Bluetooth, la file WinRT `CreateDispatcherQueueController`, la mesure du blanc SDR et les affinités de fils d’exécution. Sous Xvfb, le pilote avertit qu’il ne peut pas régler la synchronisation verticale. Ces diagnostics persistent sur le chemin graphique de la machine de test.
- Les boutons de manette sont testés par injection d’événements. Il reste à vérifier sur matériel les axes analogiques, les zones mortes, les branchements à chaud et le confort. La première manette est utilisée pour les sticks. La réaffectation concerne le clavier.
- Les contrôles automatisés couvrent deux cheminements complets et des états critiques. Ils ne constituent pas une garantie d’absence de défaut sur toutes les machines ou pour toutes les trajectoires. Aucun essai humain indépendant de difficulté, de durée ou d’efficacité dramatique n’a été réalisé. L’audio a été évalué par capture, analyse des niveaux et repérage temporel. L’écoute critique au casque reste à faire.

## Périmètre et choix de fabrication

- Récit court avec trois salles apparentées, six fiches, trois énigmes et deux épilogues écrits. La durée de 12 à 20 minutes du GDD est une intention de conception. Une personne connaissant le chemin et les cotes peut terminer beaucoup plus vite. Les salles sont reliées physiquement par des portes latérales et l’on peut revenir en arrière (branche `niveau-continu-et-enigmes`). Les salles voisines ne sont dessinées que si la porte est ouverte et que le joueur est dans la moitié proche de cette porte : sur llvmpipe à 960 × 540, le coût mesuré est de 3 à 6 % par rapport à la version à salle unique.
- La sauvegarde enregistre la progression et les documents. Le chargement réinitialise la position, la lampe et la patrouille à l’entrée. Un seul emplacement, sans synchronisation en ligne.
- Les matières et modèles sont procéduraux. L’API de Poly Haven a renvoyé un refus HTTP 403. Les autres bibliothèques d’assets n’ont pas été nécessaires. Le rendu assume une esthétique stylisée, des motifs de reliure récurrents et des objets d’examen partageant une même fiche cartonnée. Les mises en page lisibles sont affichées séparément.
- L’éclairage indirect précalculé est limité à un rebond sur le sol depuis des surfaces simplifiées. Il n’y a pas de GI dynamique complète. Les ombres dynamiques concernent la torche. Les halos, la brume volumétrique locale et les ombres de contact restent des approximations. La transition des livres vers les façades simplifiées à dix mètres peut se voir.
- La synthèse vocale est employée pour l’automate municipal. Le récit de Jeanne passe par les écrits. L’audio est stéréo avec sources localisées et réverbération, sans traitement binaural spécialisé.

## Prochaines vérifications utiles

Mesurer les temps de trame et les changements de salle sur une carte milieu de gamme en 1080p, contrôler les sticks sous Windows et Linux et organiser une découverte à l’aveugle. Ajuster ensuite le guidage et les seuils de poursuite à partir de ces observations.
