# La Part du silence

Une bibliothèque, à minuit. Une fiche à rendre depuis trente ans. Dans les travées, quelque chose classe les silences.

Jeu solo d’horreur en vue subjective, entièrement en français. Trois salles, six documents à examiner et deux fins. Le jeu contient des poursuites, des sons soudains, des lieux sombres et un récit d’inondation et d’exclusion. Pas de gore explicite.

## Bande-annonce

[![La Part du silence, aperçu animé sans son. Cliquer pour le film sonore.](proofs/bande-annonce.webp)](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0.mp4)

[Voir la bande-annonce avec son · MP4 · 1 min 10 s](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0.mp4) · [Passage vers le Dépôt en images](proofs/v11/seuil.jpg)

## Télécharger la version 1.1.0

| Plateforme | Téléchargement |
| --- | --- |
| Windows x64 | [Installateur](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0-Windows-Setup.exe) · [ZIP portable](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0-Windows-x64.zip) |
| Linux x86-64 | [AppImage](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0-Linux-x86_64.AppImage) · [Archive tar.gz](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0-Linux-x86_64.tar.gz) |
| macOS Intel et Apple Silicon | [Application universelle en ZIP](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/La-Part-du-silence-1.1.0-macOS-universal.zip) |

[Notes et sources de la version](https://github.com/clem-pnt/the-library/releases/tag/v1.1.0) · [Sommes SHA-256](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/SHA256SUMS.txt) · [Comparaison des images](proofs/v11/README.md)

### Autres paquets (.deb, .rpm, .msi)

| Format | Fichier | Installation |
| --- | --- | --- |
| Debian, Ubuntu, Mint | `la-part-du-silence_1.1.0_amd64.deb` | `sudo apt install ./la-part-du-silence_1.1.0_amd64.deb`, puis lancer « La Part du silence » ou `la-part-du-silence` |
| Fedora, openSUSE | `la-part-du-silence-1.1.0-1.x86_64.rpm` | `sudo dnf install ./la-part-du-silence-1.1.0-1.x86_64.rpm` |
| Windows (MSI, déploiement géré) | `La-Part-du-silence-1.1.0-Windows-x64.msi` | double-clic, ou `msiexec /i La-Part-du-silence-1.1.0-Windows-x64.msi /qn` |

Ces paquets réemballent les exécutables déjà vérifiés de la version 1.1.0 (mêmes empreintes que le `.tar.gz` et le `.zip`). Reconstruction : `tools/distro.sh <archive Linux .tar.gz> <archive Windows .zip> <dossier de sortie>`.

## Installation

**Windows** — Lancez l’installateur pour créer les raccourcis du bureau et du menu Démarrer. La désinstallation se fait depuis Applications installées. Pour le ZIP portable, extrayez le dossier et lancez `Sorne.exe` en laissant `Sorne.pck` à côté. Les exécutables ne sont pas signés.

**Linux** — Décompressez l’archive et lancez `./Sorne.x86_64` dans le dossier extrait. Pour l’AppImage, ouvrez un terminal dans le dossier de téléchargement.

```bash
chmod +x La-Part-du-silence-1.1.0-Linux-x86_64.AppImage
./La-Part-du-silence-1.1.0-Linux-x86_64.AppImage
```

Sans FUSE, ajoutez `--appimage-extract-and-run` à la seconde commande.

**macOS** — L’application est sans signature de distribution et sans notarisation. Son lancement reste à vérifier sur Mac.

1. Dans le dossier du téléchargement, lancez `shasum -a 256 La-Part-du-silence-1.1.0-macOS-universal.zip` et comparez la valeur au [manifeste](https://github.com/clem-pnt/the-library/releases/download/v1.1.0/SHA256SUMS.txt).
2. Décompressez le ZIP. Glissez **La Part du silence.app** dans **Applications** et ouvrez-la une première fois.
3. Si macOS bloque l’ouverture, fermez l’alerte, puis allez dans **Réglages Système → Confidentialité et sécurité → Sécurité**. Cliquez sur **Ouvrir quand même** à côté du nom du jeu, authentifiez-vous et confirmez **Ouvrir**. Sur les anciennes versions, faites Ctrl-clic sur l’app, puis **Ouvrir → Ouvrir**. Une politique de sécurité locale peut empêcher cette exception.

## Jouer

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

Les fichiers `dossier.json`, `preferences.json` et `qualite.cfg` se trouvent dans le dossier utilisateur de Godot.

- Windows — `%APPDATA%\Godot\app_userdata\La Part du silence\`
- Linux — `${XDG_DATA_HOME:-~/.local/share}/godot/app_userdata/La Part du silence/`
- macOS — `~/Library/Application Support/Godot/app_userdata/La Part du silence/`

## Configuration

Le jeu utilise Forward+ par défaut. Sur une petite configuration, ouvrez **Options → Qualité au redémarrage**, choisissez **Basse**, revenez au menu et relancez le jeu. Si la fenêtre ne s’ouvre pas, ajoutez `--rendering-method gl_compatibility` à la commande de lancement. Ce mode utilise OpenGL 3.3 ou équivalent. La fenêtre initiale de 1 280 × 720 est redimensionnable.

## Développement

Sous Linux, avec Godot 4.8 stable, les trois modèles d’export et les [outils de construction](TECH.md), une commande reconstruit les cinq paquets, le film et le manifeste dans `dist/v11/`.

```bash
tools/pack.sh
```

Pour jouer depuis les sources, lancez `godot --path game` après import. Consultez le [rapport de tests](TEST_REPORT.md), les [limites connues](KNOWN_ISSUES.md) et les [crédits](CREDITS.md). Le [GDD](GDD.md) et les journaux de test dévoilent les solutions et les fins.
