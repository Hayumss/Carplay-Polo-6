<p align="right"><a href="en/installation.md"><img src="https://img.shields.io/badge/Read%20in%20English-1F6FEB?style=for-the-badge" alt="Read in English"></a></p>

# Installer RQL

[Retour à l'accueil](../README.md)

> [!IMPORTANT]
> **Il faut la navigation d'origine Volkswagen dans la voiture.** Sans le GPS d'origine sur l'écran central, RQL ne peut rien afficher sur le Virtual Cockpit. CarPlay ou Android Auto seul ne suffit pas.

- [Trouver ta version](#trouver-ta-version)
- [Préparer la carte SD](#préparer-la-carte-sd)
- [Première installation](#première-installation)
- [Mettre à jour](#mettre-à-jour)
- [Changer la langue](#changer-la-langue)
- [Changer de téléphone](#changer-de-téléphone)
- [Désinstaller](#désinstaller)

## Trouver ta version

1. Mets le contact et allume l'autoradio.
2. Reste appuyé sur **MENU** pendant 10 à 20 secondes, jusqu'à ce qu'un nouveau menu s'ouvre.
3. Ouvre **Versions logiciel** (le nom peut changer un peu selon la langue de la voiture).
4. Regarde la fin de la ligne qui commence par `MST2_`, par exemple `MST2_EU_VW_ZR_P0478T`.

RQL marche avec **`P0478T`** et **`P0480T`**. Tu as une autre version ? N'installe pas, et envoie-la sur le **[Discord](https://discord.gg/gAr964KJsX)**.

## Préparer la carte SD

1. Prends une carte de **32 Go ou moins**. Au-delà, Windows ne propose pas FAT32.
2. Formate-la en **FAT32** : clic droit sur la carte, **Formater**, **FAT32**, **Démarrer**.
   Cela efface tout ce qu'il y a dessus.
3. Télécharge **`RQL-carte-SD-2.0.zip`** dans **[Releases](../../../releases/latest)**.
4. Décompresse-le **à la racine** de la carte. Le fichier `metainfo2.txt` doit se voir dès que tu ouvres la carte, sans entrer dans un dossier.

## Première installation

Il faut que le Green Menu soit déjà activé avec VCDS.

1. Mets le contact et la carte dans le lecteur **SD1**.
2. Appuie 10 secondes sur **MENU**, puis **Testmode** → **Software update** → carte SD → **MIBStd2_Online_Approval**.
   L'autoradio redémarre tout seul.
3. Ouvre le **Green Menu** → **MIB STD2 Toolbox** → **Customization** → **GreenMenu** → **Copy custom Green Engineering Menu screens and scripts to unit**.
4. Ferme et rouvre le Green Menu.
5. Continue avec **[Mettre à jour](#mettre-à-jour)**, à partir de l'étape 2.

### En vidéo

Le menu a changé depuis les vidéos, mais le début est le même.

[Étape 1](https://youtube.com/shorts/q8aKespAlyg) · [Étape 2](https://youtu.be/oHZrEU40D3k) · [Étape 3](https://youtu.be/bUIkfIEyZKI) · [Étape 4](https://youtube.com/shorts/qKgQxyIqov4)

## Mettre à jour

Rien à désinstaller avant. Tes réglages et tes records sont gardés.

1. [Prépare la carte SD](#préparer-la-carte-sd) avec la nouvelle version, puis mets-la dans **SD1**, contact mis.
2. Lance la mise à jour :
   - **première fois, ou pas encore de menu RQL sur l'écran** : Green Menu → MIB STD2 Toolbox → Customization → **RQL_menu** → **MISE A JOUR depuis la carte SD** ;
   - **tu as déjà le menu RQL sur l'écran** : menu RQL → **Système** → **Mise à jour**.
3. Appuie sur **Redémarrer l'autoradio**. Ce démarrage est un **essai**.
4. Branche le téléphone et vérifie que tout marche.
5. Attends **1 minute**, puis appuie sur **Mettre en définitif**.

Quelque chose ne va pas à l'étape 4 ? Redémarre sans mettre en définitif : l'autoradio revient d'origine.

> Une fois RQL installé, le menu RQL s'ouvre à la place du Green Menu.
> Pour retrouver l'ancien : **Système** → flèche du bas → **Menu vert**.

> **Ça marche ? Bravo !** RQL est gratuit et fait par une seule personne. Si ça te plaît, **[un petit don](https://www.paypal.me/callmehayums)** m'aide vraiment à continuer.

## Changer la langue

Menu RQL → **Cockpit** → flèche du bas → **Langue / Language**. Le menu et le cockpit changent tout de suite.

## Changer de téléphone

Menu RQL → **Téléphone** → première ligne, pour choisir CarPlay ou Android Auto. Redémarre ensuite l'autoradio.

Le téléphone que tu n'as pas choisi marche comme avant, avec le cockpit d'origine.

## Désinstaller

Lance **Tout désinstaller**, à la fin de la page Système du menu RQL (ou dans RQL_avance), puis redémarre l'autoradio.
