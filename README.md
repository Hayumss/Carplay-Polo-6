# RQL - CarPlay sur le Virtual Cockpit (VW Polo AW)

Contenu de la carte SD : MIB STD2 Toolbox + RQL.

> **RQL 1.6.2 = version de test.** Elle passe tous les tests sur PC mais n'a pas encore roule dans
> une voiture. Pour la version eprouvee, prends la **1.5** dans Releases. L'installation se fait en
> essai : si quelque chose ne va pas, redemarre l'autoradio et tout revient d'origine.

## Gratuit, pour toute la communaute

Ce projet est et restera **gratuit** : je ne veux pas le vendre, car je souhaite que toute la
communaute puisse en profiter.

Si le projet t'a aide et que tu veux le soutenir, tu peux faire un **don** (libre, sans obligation) :

**[Faire un don via PayPal](https://www.paypal.me/callmehayums)**

Merci a tous ceux qui soutiennent le projet !

## Discord

**https://discord.gg/gAr964KJsX**

- Une question ? Le mieux est de passer par le Discord.
- Je realise aussi des **scripts personnalises et uniques (payants)** pour les Polo :
  CarPlay ou tout autre script. Demande sur le Discord.

## Videos de l'installation

- [Etape 1](https://youtube.com/shorts/q8aKespAlyg)
- [Etape 2](https://youtu.be/oHZrEU40D3k)
- [Etape 3](https://youtu.be/bUIkfIEyZKI)
- [Etape 4](https://youtube.com/shorts/qKgQxyIqov4)

## Ce qu'il faut

- Polo AW avec le **Virtual Cockpit**
- Autoradio **MIB2 Standard avec navigation** (2 lecteurs SD), version **MST2_EU_VW_ZR_P0478T** ou **MST2_EU_VW_ZR_P0480T**
- Un **iPhone** (CarPlay)
- **VCDS + cable + PC**, pour activer le Green Menu
- Une **carte SD** (FAT32)

Pas sur de ta version ? Le bouton "1. Verifier la compatibilite" du menu RQL controle tout avant d'installer.

## Ce que fait RQL

La carte CarPlay (Waze, Plans, Google Maps) sur le Virtual Cockpit, et autour d'elle :

- **Compte-tours** en haut du cockpit, avec zone rouge (plus basse tant que l'huile est froide)
- **Infos moteur** a gauche : huile moteur, huile de boite, eau, couple, turbo, batterie
- **Musique** a droite : pochette, titre et artiste du morceau en cours
- **Accueil anime** quand CarPlay demarre, pendant que la carte se charge (nouveau, 1.6)
- **Trajet** en bas pendant un guidage CarPlay : km restants, heure d'arrivee, temps restant (nouveau, 1.6.2)
- **Fleches de direction** a droite, qui glissent par-dessus la musique avant un virage : fleche,
  distance, rue (CarPlay, nouveau, 1.6.2)
- **Mode sport** : puissance, chronos 0-100 et 100-200, G, temperatures (nouveau, 1.6)
- **Courbe de puissance** affichee a la fin d'un run, en mode sport (nouveau, 1.6)
- **Profils en un clic** : Quotidien, Run ou Minimal (nouveau, 1.6)
- **Resume du trajet** quand tu passes sur P : vitesse max, 0 a 100, virage et freinage max,
  regime, turbo et couple max, conso, distance, duree, moyenne, carburant, badge ECO / NORMAL / SPORTIF
- **Mes records** : vitesse max, 0 a 100 et meilleure conso, en or quand tu les bats
- **Alerte boite chaude (DQ200)** quand tu restes arrete en D avec la boite chaude
- **Turbo a refroidir** : compte a rebours sur P avant de couper le moteur
- **Couleur** au choix, **image nette**, **fluidite** 25 images/s, **zoom arriere**,
  ou les **fleches d'origine** a la place de la carte

Tout se coche ou se decoche dans RQL_menu.

## Installation

1. Telecharger `RQL-carte-SD` dans **Releases** (ou Code -> Download ZIP).
2. Copier tout le contenu a la RACINE d'une carte SD en **FAT32 et VIDE** (formatee, voir plus bas)
   (`metainfo2.txt` doit etre a la racine).
3. Carte dans le lecteur SD1 : MENU 10 s -> Testmode -> Software update -> MIBStd2_Online_Approval.
   L'autoradio redemarre.
4. Green Menu -> MIB STD2 Toolbox -> Customization -> GreenMenu -> Copy custom...
5. Fermer / rouvrir le Green Menu -> Customization -> RQL_menu :
   1. Verifier la compatibilite
   2. Installer en essai, puis redemarrer
   3. Tout marche ? Mettre en definitif

Detail dans `LISEZMOI.txt`.

## Mettre a jour RQL

Tu as deja RQL (ou la toolbox) installe ? Pas besoin de refaire le Software update :

1. Telecharger le nouveau `RQL-carte-SD` dans **Releases**.
2. **Vider la carte SD** : il ne doit rien rester de l'ancienne version. Le plus simple est de
   la **formater en FAT32** (clic droit sur la carte -> Formater -> Systeme de fichiers FAT32
   -> Demarrer). Attention, ca efface tout ce qu'il y a dessus. Au-dela de 32 Go, Windows ne
   propose pas FAT32 : prends une carte de 32 Go ou moins.
   Puis decompresser le zip a la RACINE de la carte vide (`metainfo2.txt` doit etre a la racine).
3. Contact mis, carte dans le lecteur **SD1** : Green Menu -> MIB STD2 Toolbox -> Customization -> GreenMenu
   -> **Copy custom Green Engineering Menu screens and scripts to unit**.
4. Fermer / rouvrir le Green Menu -> Customization -> RQL_menu.
5. Seulement si la release dit que le **CarPlay cockpit** change :
   1. Verifier la compatibilite
   2. Installer en essai, puis redemarrer (tes options sont gardees)
   3. Tout marche ? Mettre en definitif

Pour la **1.6.2**, fais aussi l'etape 5 : le CarPlay cockpit change (trajet, fleches, et tout ce que la 1.6 apportait).
Installation refusee a cause de "dual navigation" ? Green Menu -> MIB STD2 Toolbox -> Customization -> Navigation -> **Disable dual navigation**, redemarre l'autoradio, puis refais **2. Installer en essai**.
Autoradio pas compatible ? Suis le guide [MISE-A-JOUR-1.4.1.md](MISE-A-JOUR-1.4.1.md) pour envoyer ton diagnostic.
