# Limites connues de la version 1.1.0

## Rendu et plateformes

- Les mesures du [rapport de recette](TEST_REPORT.md) portent sur un rendu logiciel. Le mode Forward+ est trop lent sur cette machine pour jouer confortablement. La fréquence en 1080p sur carte graphique physique reste inconnue. La bande-annonce est une capture hors ligne.
- **Les journaux ne sont pas tous exempts d’avertissements.** Sur Xvfb, le pilote GLX indique que la synchronisation verticale ne peut pas être réglée lors du benchmark et du changement de qualité. Le parcours de test Linux en Compatibilité utilise EGL sur un écran virtuel sans MIT-SHM. Ses journaux et ceux du parcours Vulkan sont propres.
- Windows x64 est testé sous Wine 10.0, sans validation Windows native. Avec Wine standard, le composant WinRT simulé renvoie `0x80004001` à `CreateDispatcherQueueController`. La recette finale utilise `WINEDLLOVERRIDES=coremessaging=` pour faire emprunter à Godot son chemin sans cette DLL facultative. Le programme distribué n’impose aucun réglage Wine. La lecture du blanc SDR et les affinités de fils restent non implémentées sous Wine. Les quatre journaux avec affichage contiennent `WARNING: Failed to get SDR white level` et les messages `SetThreadIdealProcessorEx failed`. La recette stricte renvoie donc un échec malgré les 57 assertions et les deux parcours réussis. Aucun de ces diagnostics n’apparaît sans affichage.
- L’application macOS ne porte pas de signature de distribution du jeu et n’est pas notarisée. Les modèles du moteur contiennent leurs propres données de signature. La structure du paquet est contrôlée depuis Linux. Le lancement, les messages Gatekeeper et la compatibilité des pilotes restent à confirmer sur Intel et Apple Silicon. Voir la [procédure d’ouverture](README.md#installation).
- L’AppImage a été exécutée par extraction automatique. Le montage FUSE et l’intégration graphique par un gestionnaire de bureau restent à vérifier.

## Portée de la revue

- Les 37 indices ont été examinés de face à deux mètres en 1080p. Un angle rasant, la brume, la résolution ou la luminosité de l’écran peuvent affecter la lecture. La qualité basse utilise un éclairage direct et une brume simplifiée. La bibliothèque de 100 reliures est réutilisée avec des décalages et des teintes variables.
- Les contrôles automatisés ne mesurent ni la difficulté, ni le temps de découverte, ni l’efficacité de la peur. Pas de joueur humain indépendant, de manette physique ni d’écoute critique au casque. Les événements de manette sont simulés. Le mixage est stéréo avec réverbération.
- Un seul emplacement de sauvegarde local. Le chargement replace le personnage à l’entrée de la salle la plus avancée et réinitialise la patrouille. La désinstallation laisse les sauvegardes dans le profil utilisateur.
