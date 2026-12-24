# RQL 2.0 BETA - CarPlay et Android Auto sur le Virtual Cockpit (VW Polo AW)

> **Ceci est une version BETA, pour ceux qui veulent tester.** Elle a encore des defauts connus.
> Tu veux du stable ? Prends la **[1.7.11](../../releases/tag/v1.7.11)**, elle reste en ligne et
> c'est toujours la version conseillee.

Les depots [Carplay-Polo-6](https://github.com/Hayumss/Carplay-Polo-6) et
[Android-Auto-Polo-6](https://github.com/Hayumss/Android-Auto-Polo-6) contiennent exactement la meme
beta : prends n'importe lequel.

## Nouveau dans la 2.0

- **Tout le cockpit reecrit**
- **Menu RQL tactile** sur l'ecran central, a la place du Green Menu une fois installe
- **Radars de stationnement** avant et arriere sur le cockpit (a activer dans le menu)
- **Mode Circuit** : chronos 0-100, 80-120 et 100-200, avec les records
- **Diagnostic** plus complet, pour trouver les pannes plus vite

## Defauts connus

- **La musique ne s'affiche pas** avec CarPlay (ni titre, ni pochette, ni sur le compteur
  d'origine). La cause est en cours de recherche.
- Les **fleches de direction** avec CarPlay risquent de manquer aussi.
- **Android Auto n'a pas encore ete essaye en voiture** avec cette version.
- Essayee en voiture sur **une seule Polo** pour l'instant (autoradio P0478T, iPhone). La P0480T est
  acceptee et verifiee sur PC, mais pas encore en voiture.

## Ce qu'il faut

- **Polo 6 (AW)** avec le **Virtual Cockpit** et l'autoradio **MIB2 Standard avec navigation**
- Version **MST2_EU_VW_ZR_P0478T** ou **MST2_EU_VW_ZR_P0480T** (le MIB3 n'est pas compatible)
- Une **carte SD** de 32 Go au plus, en **FAT32** et **vide**

Toute autre version d'autoradio est refusee, sans rien changer.

## Installer la beta

**Tu as deja RQL 1.7 :**

1. Telecharge `RQL-carte-SD-2.0-beta.1.zip` dans **Releases**.
2. Formate la carte SD en FAT32 (ca efface tout ce qu'il y a dessus), puis decompresse le zip a la
   RACINE.
3. Contact mis, carte dans **SD1** : Green Menu -> RQL_menu -> **MISE A JOUR depuis la carte SD**.
4. **Redemarre l'autoradio**. Ce demarrage est un essai.
5. Tout marche ? Attends 1 minute, puis **Mettre en definitif**. Sinon, redemarre : l'autoradio
   revient d'origine.

**Premiere installation :** suis `LISEZMOI.txt`, partie "PREMIERE FOIS".

## Revenir a la 1.7

1. Dans RQL_avance : **TOUT DESINSTALLER**, puis redemarre l'autoradio.
2. Mets la **[1.7.11](../../releases/tag/v1.7.11)** sur une carte SD vide.
3. Installe-la comme la premiere fois.

## Signaler un probleme

Fais un diagnostic (menu RQL -> Systeme -> **Diagnostic**) avec le telephone branche, puis passe par
le Discord : **https://discord.gg/gAr964KJsX**

N'envoie pas le dossier du diagnostic en public : il peut contenir des informations sur ta voiture.

## Gratuit

Ce projet est et restera **gratuit**. Pas de vente. S'il t'a aide, un **don** libre fait plaisir :

[![Faire un don via PayPal](https://img.shields.io/badge/PayPal-Faire%20un%20don-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.me/callmehayums)

Licence de la MIB STD2 Toolbox : dossier `licences`.
