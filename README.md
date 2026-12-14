# La Part du silence

Une bibliothèque, à minuit. Une fiche à rendre depuis trente ans. Dans les travées, quelque chose classe les silences.

Jeu solo d’horreur en vue subjective, entièrement en français. Trois salles, six documents à examiner et deux fins. Le jeu contient des poursuites, des sons soudains, des lieux sombres et un récit d’inondation et d’exclusion. Pas de gore explicite.

## Bande-annonce

[![Bande-annonce animée de La Part du silence, sans son](proofs/bande-annonce.webp)](https://raw.githubusercontent.com/clem-pnt/the-library/downloads-v1.0.0/La-Part-du-silence.mp4)

[Télécharger la bande-annonce avec son · MP4 HD · 1 min 10 s](https://raw.githubusercontent.com/clem-pnt/the-library/downloads-v1.0.0/La-Part-du-silence.mp4)

## Télécharger la version 1.0.0

[Windows x64](https://raw.githubusercontent.com/clem-pnt/the-library/downloads-v1.0.0/La-Part-du-silence-Windows.zip) · [Linux x86-64](https://raw.githubusercontent.com/clem-pnt/the-library/downloads-v1.0.0/La-Part-du-silence-Linux.zip)

[Voir la version complète, les sources et les sommes SHA-256](https://github.com/clem-pnt/the-library/releases/tag/v1.0.0)

## Jouer

Décompressez l’archive de votre plateforme dans un dossier accessible en écriture. Aucun compte, moteur ou téléchargement supplémentaire n’est requis pour jouer.

- **Windows x64** — lancez `Sorne.exe`. Laissez `Sorne.pck` à côté. Le programme est distribué sans signature commerciale.
- **Linux x86-64** — depuis le dossier extrait, lancez `./Sorne.x86_64`. Si le désarchiveur a perdu le droit d’exécution, faites d’abord `chmod +x Sorne.x86_64`.

Au premier lancement, ajustez la luminosité avec gauche et droite, puis validez avec Entrée ou A. Dans chaque salle, cherchez les deux tables latérales aux lampes vertes. Visez une fiche à courte distance. Le dossier permet de comparer les pièces à l’abri du danger, mais les indices décisifs sont dans le décor : plaques des allées, caisses, bobines. Sous l’horloge, composez les trois chiffres et validez. Une cote fausse fait sonner la machine et attire le Blanc. Une cote juste ouvre la porte latérale droite, près de l’entrée : les trois salles forment un seul bâtiment, et l’on peut revenir sur ses pas.

Le tapis amortit les pas. Le Blanc suit un bruit jusqu’à sa source. Un rayon de livres coupe sa vue. Pour le semer, courez jusqu’à un angle, changez de direction et marchez accroupi, lampe éteinte. Les feuilles et les sous-titres indiquent son approche.

## Commandes

| Action | Clavier et souris | Manette, repères Xbox |
| --- | --- | --- |
| Déplacement | ZQSD en AZERTY, WASD en QWERTY | Stick gauche |
| Vue | Souris | Stick droit |
| Courir, s’accroupir | Maintenir Maj, Ctrl | Maintenir LB, B |
| Interagir | E ou clic gauche | A |
| Lampe, dossier | F, I | Y, X |
| Faire pivoter une fiche | Glisser au clic gauche ou ← → | Stick droit |
| Ranger | Entrée, Échap ou clic droit | A ou B |
| Menus | Flèches, Entrée, Échap ou souris | Croix, A, B |
| Cote | Chiffres ou clavier à l’écran, retour arrière, Entrée | Croix pour choisir, A pour inscrire chaque chiffre puis valider, X pour effacer |
| Pause | Échap | Menu / Start |

En pause, le dossier et les options sont accessibles sans faire avancer le Blanc. Les déplacements et actions de jeu au clavier peuvent être réaffectés dans **Options → Touches**. On peut ralentir le Blanc, régler le champ de vision, le volume, la sensibilité et la luminosité, supprimer le balancement ou le grain, désactiver les ombres de la lampe, activer les sous-titres ou passer en plein écran.

## Reprendre

Un emplacement local. Sauvegarde automatique après chaque nouvelle fiche, cote validée et entrée dans une salle. La pause permet aussi de sauvegarder et de charger. Après une capture ou un chargement, vous repartez de l’entrée de la salle avec les pièces acquises. Après les crédits, **Continuer** permet de retourner au dernier pupitre pour faire l’autre choix. Une nouvelle partie remplace la précédente après confirmation.

Les fichiers `dossier.json` et `preferences.json` se trouvent dans le dossier utilisateur de Godot.

- Windows — `%APPDATA%\Godot\app_userdata\La Part du silence\`
- Linux — `${XDG_DATA_HOME:-~/.local/share}/godot/app_userdata/La Part du silence/`

## Configuration

Cible indicative, sans certification matérielle : Windows 10/11 x64 ou Linux x86-64 récent, pilote OpenGL 3.3 ou supérieur, 4 Gio de mémoire, 250 Mo disponibles pour le jeu décompressé, écran 16:9 et sortie stéréo. Rendu initial en fenêtre 1 280 × 720, redimensionnable. La résolution finale dépend de la taille de la fenêtre. Si l’affichage est lent, réduisez-la et désactivez les ombres de la lampe. Le casque est conseillé.

## Développement

Les sources incluent toutes les ressources de jeu. Avec Godot **4.8 stable** standard et ses modèles d’export, depuis la racine du dépôt sous Linux, exécutez les commandes suivantes.

```bash
godot --headless --path game --import
godot --path game
tools/export.sh
tests/check.sh
```

Les exports vont dans `dist/`. Les scripts de recette et de capture sont décrits dans [TECH.md](TECH.md). [TEST_REPORT.md](TEST_REPORT.md) recense les résultats, [KNOWN_ISSUES.md](KNOWN_ISSUES.md) les limites et [CREDITS.md](CREDITS.md) les attributions. Le [GDD](GDD.md) et les traces de test révèlent les solutions et les fins.
