# RQL - CarPlay sur le Virtual Cockpit (VW Polo AW)

Contenu de la carte SD : MIB STD2 Toolbox + RQL.

## Discord

**https://discord.gg/gAr964KJsX**

- Une question ? Le mieux est de passer par le Discord.
- Je fais aussi des **scripts personnalises (payants)** pour le CarPlay ou tout autre script :
  demande sur le Discord.

## Videos de l'installation

- [Etape 1](https://youtube.com/shorts/q8aKespAlyg)
- [Etape 2](https://youtu.be/oHZrEU40D3k)
- [Etape 3](https://youtu.be/bUIkfIEyZKI)
- [Etape 4](https://youtube.com/shorts/qKgQxyIqov4)

## Ce qu'il faut

- Polo AW avec le **Virtual Cockpit**
- Autoradio **MIB2 Standard avec navigation** (2 lecteurs SD), version **MST2_EU_VW_ZR_P0478T**
- Un **iPhone** (CarPlay)
- **VCDS + cable + PC**, pour activer le Green Menu
- Une **carte SD** (FAT32)

Pas sur de ta version ? Le bouton "1. Verifier la compatibilite" du menu RQL controle tout avant d'installer.

## Installation

1. Telecharger `RQL-carte-SD` dans **Releases** (ou Code -> Download ZIP).
2. Copier tout le contenu a la RACINE d'une carte SD en FAT32 (`metainfo2.txt` doit etre a la racine).
3. Carte dans le lecteur SD1 : MENU 10 s -> Testmode -> Software update -> MIBStd2_Online_Approval.
   L'autoradio redemarre.
4. Green Menu -> MIB STD2 Toolbox -> Customization -> GreenMenu -> Copy custom...
5. Fermer / rouvrir le Green Menu -> Customization -> RQL_menu :
   1. Verifier la compatibilite
   2. Installer en essai, puis redemarrer
   3. Tout marche ? Mettre en definitif

Detail dans `LISEZMOI.txt`.
