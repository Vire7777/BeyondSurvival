# Publier le jeu sur itch.io

Deux versions possibles, que l'on peut proposer sur la même page itch.io :

- **Web** : jouable directement dans le navigateur.
- **Windows** : un `.exe` à télécharger.

Les réglages d'export sont déjà prêts dans `game/export_presets.cfg` (préréglages « Web » et « Windows »). Ils incluent les fichiers JSON du jeu et excluent les tests. Les modèles d'export de Godot 4.7.2 doivent être installés une fois : Éditeur → Gérer les modèles d'exportation → Télécharger et installer.

## 1. Produire les versions

### Depuis l'éditeur Godot

1. Ouvrir le projet `game/`.
2. Menu **Projet → Exporter…**
3. Choisir le préréglage **Web** (ou **Windows**).
4. Cliquer **Exporter le projet…**, **décocher « Exporter avec débogage »**, garder le chemin proposé et valider :
   - Web : `exports/web/index.html` (9 fichiers : `index.html`, `index.pck`, `index.wasm`, `index.js`…).
   - Windows : `exports/windows/SOUPIR_Beyond_Survival_2D.exe` (un seul fichier qui contient tout le jeu).

### En ligne de commande (PowerShell, depuis le dossier `game`)

```powershell
& "C:\Users\Custom PC Debrecen\Desktop\Godot_v4.7.2-stable_win64.exe" --headless --path . --export-release "Web" ../exports/web/index.html
```

```powershell
& "C:\Users\Custom PC Debrecen\Desktop\Godot_v4.7.2-stable_win64.exe" --headless --path . --export-release "Windows" ../exports/windows/SOUPIR_Beyond_Survival_2D.exe
```

Le dossier `exports/` est ignoré par git.

## 2. Préparer les archives

itch.io veut un fichier `.zip`.

- **Web** : zipper **le contenu** du dossier `exports/web`, pas le dossier lui-même : `index.html` doit être à la racine du zip.

```powershell
Compress-Archive -Path "C:\SOUPIR\Beyond_Survival_2d\exports\web\*" -DestinationPath "C:\SOUPIR\Beyond_Survival_2d\exports\soupir-web.zip" -Force
```

- **Windows** : zipper l'exécutable.

```powershell
Compress-Archive -Path "C:\SOUPIR\Beyond_Survival_2d\exports\windows\SOUPIR_Beyond_Survival_2D.exe" -DestinationPath "C:\SOUPIR\Beyond_Survival_2d\exports\soupir-windows.zip" -Force
```

## 3. Mettre en ligne sur itch.io

1. Sur itch.io : **Dashboard → Create new project**.
2. **Kind of project** : choisir **HTML** (cela permet la version web ; on peut ajouter la version Windows sur la même page).
3. **Uploads** :
   - envoyer `soupir-web.zip` et cocher **« This file will be played in the browser »** ;
   - envoyer `soupir-windows.zip` et cocher la plateforme **Windows**.
4. **Embed options** (version web) :
   - taille de la fenêtre : **1280 × 800** ;
   - cocher **« Fullscreen button »** (le jeu s'adapte à la taille de l'écran) ;
   - **ne pas** cocher « SharedArrayBuffer support » : la version web est sans threads et n'en a pas besoin ;
   - ne pas cocher « Mobile friendly » (le jeu n'est pas prévu pour le tactile).
5. **Visibility** : laisser en **Draft** (brouillon) ou **Restricted** pour tester soi-même avant de publier, puis passer en **Public**.
6. Enregistrer, ouvrir la page et lancer la version web pour vérifier.

## 4. Bon à savoir

- **Taille** : la version web télécharge environ 115 Mo au premier lancement (77 Mo de données, dont 41 Mo de sons, et 38 Mo de moteur). itch.io accepte jusqu’à 200 Mo par fichier et 1 000 fichiers. Les grandes illustrations sont stockées en WebP avec perte (qualité 85 %) ; l’interface reste sans perte.
- **Son** : les navigateurs bloquent le son jusqu'au premier clic du joueur. La musique démarre donc au premier clic dans le menu.
- **Sauvegardes web** : elles sont gardées dans le navigateur du joueur (IndexedDB). Elles disparaissent s'il vide les données du site ou change de navigateur.
- **Windows** : l'exécutable n'est pas signé. Au premier lancement, Windows affiche un avertissement SmartScreen (« Informations complémentaires → Exécuter quand même »). C'est normal pour un jeu indépendant non signé.
- **Mettre à jour** : réexporter, rezipper, puis sur la page itch.io remplacer le fichier (bouton **Replace** à côté de l'upload). Penser à changer le numéro de version du jeu.
- **Option avancée** : l'outil **butler** d'itch.io envoie les mises à jour en ligne de commande et ne transfère que les différences. Utile si les mises à jour deviennent fréquentes.
- **Plein écran** : touche F11, ou case « Plein écran (F11) » dans les options (gardée d’une session à l’autre). Sur itch.io, le bouton plein écran de la page fait la même chose pour la version web.
- **Icône** : `game/art/icon/` (PNG pour le jeu et le web, ICO pour l’exécutable Windows).

## Essayer la version web sur son PC

Ouvrir `exports/web/index.html` en double-cliquant ne marche pas : le navigateur affiche « Failed to fetch ». Pour des raisons de sécurité, il refuse de charger les fichiers du jeu depuis une adresse `file://` ; il lui faut une adresse `http://`, comme sur itch.io.

Double-cliquez plutôt sur **`tester_web.bat`**, à la racine du dépôt : il lance un petit serveur local et ouvre le jeu dans le navigateur. Fermez sa fenêtre noire pour l'arrêter.

Sur itch.io, ce problème n'existe pas.

## Version Android

Le projet a un préréglage **Android** (Projet → Exporter). Godot connaît déjà le JDK 17 (`C:\Games\jdk-17.0.20.101-hotspot`) et le SDK Android (`%LOCALAPPDATA%\Android\Sdk`) : Éditeur → Paramètres de l'éditeur → Export → Android.

- Identifiant : `com.soupir.beyondsurvival`. Architecture : `arm64-v8a` (tous les téléphones récents). Écran en paysage, plein écran.
- **Code de version** : un entier à augmenter à chaque APK publié (154 pour la 0.0.154), et **nom de version** = numéro du jeu.
- La compression de textures ETC2/ASTC est activée dans le projet : Android l'exige.

En ligne de commande, depuis le dossier `game` :

```powershell
& "$env:USERPROFILE\Desktop\Godot_v4.7.2-stable_win64.exe" --headless --path . --export-debug "Android" ..\exports\android\SOUPIR_Beyond_Survival_2D.apk
```

Cet APK est signé avec la **clé de test** de Godot : il s'installe sur un téléphone (autoriser les « sources inconnues ») ou sur itch.io, mais pas sur le Google Play Store. Pour une vraie publication, créer une clé personnelle une seule fois :

```powershell
& "C:\Games\jdk-17.0.20.101-hotspot\bin\keytool.exe" -genkeypair -v -keystore soupir-release.keystore -alias soupir -keyalg RSA -keysize 2048 -validity 10000
```

puis l'indiquer dans le préréglage (Keystore → Release, alias, mot de passe) et exporter avec `--export-release`. **Garder cette clé et son mot de passe hors du dépôt git, en lieu sûr** : sans elle, plus aucune mise à jour possible sur le Play Store. Le Play Store demande un `.aab` (cocher « Use Gradle Build » et installer le modèle de build Android).

Pour tester sans téléphone : l'émulateur Pixel 3a d'Android Studio fait tourner l'APK (il traduit l'ARM), puis `adb install -r` sur le fichier.
