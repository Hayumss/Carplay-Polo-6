# RQL - CarPlay et Android Auto sur le Virtual Cockpit (VW Polo AW)

Contenu de la carte SD : MIB STD2 Toolbox + RQL. **Un seul paquet pour CarPlay et Android Auto** :
au moment d'installer, dans la voiture, tu choisis **CarPlay seulement**, **Android Auto seulement**
ou **les deux** (deux conducteurs, deux telephones). Ca se change ensuite dans le menu, sans reinstaller.

Les depots [Carplay-Polo-6](https://github.com/Hayumss/Carplay-Polo-6) et
[Android-Auto-Polo-6](https://github.com/Hayumss/Android-Auto-Polo-6) contiennent exactement la meme
chose : prends n'importe lequel.

> **RQL 1.7.6** : la 1.7, essayee en voiture avec CarPlay, sans le bandeau trajet et avec la courbe
> apres chaque run et les chronos remis a zero au frein (pas encore essayes en voiture). L'installation se fait toujours en essai : si quelque
> chose ne va pas, redemarre l'autoradio et tout revient d'origine.

> **Android Auto : jamais essaye en vrai**, je n'ai pas de telephone Android. Si tu l'essaies,
> dis-moi sur le Discord si ca marche.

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
  CarPlay, Android Auto ou tout autre script. Demande sur le Discord.

## Videos de l'installation

- [Etape 1](https://youtube.com/shorts/q8aKespAlyg)
- [Etape 2](https://youtu.be/oHZrEU40D3k)
- [Etape 3](https://youtu.be/bUIkfIEyZKI)
- [Etape 4](https://youtube.com/shorts/qKgQxyIqov4)

## Ce qu'il faut

- Polo AW avec le **Virtual Cockpit**
- Autoradio **MIB2 Standard avec navigation** (2 lecteurs SD), version **MST2_EU_VW_ZR_P0478T** ou **MST2_EU_VW_ZR_P0480T**
- Un **iPhone** (CarPlay) ou un **telephone Android** avec **Android Auto**, ou les deux
- **VCDS + cable + PC**, pour activer le Green Menu
- Une **carte SD** (FAT32)

Pas sur de ta version ? Le bouton "1. Verifier la compatibilite" du menu RQL controle tout avant d'installer.

## Ce que fait RQL

La carte du telephone (Waze, Plans, Google Maps) sur le Virtual Cockpit, et autour d'elle :

- **Compte-tours** en haut du cockpit, avec zone rouge (plus basse tant que l'huile est froide)
- **Infos moteur** a gauche : huile moteur, huile de boite, eau, couple, turbo, batterie
- **Musique** a droite : pochette, titre et artiste du morceau en cours
- **Accueil anime** quand CarPlay demarre, pendant que la carte se charge (CarPlay)
- **Fleches de direction** a droite, qui glissent par-dessus la musique avant un virage : fleche,
  distance, rue (CarPlay, avec Plans et Google Maps ; Waze n'envoie pas ces infos a la voiture)
- **Mode sport** : puissance, chronos 0-100 et 100-200, G, temperatures, et un voyant
  A FROID / PRETE / CHAUD (nouveau, 1.7)
- **Courbe de puissance** apres chaque run termine (0-100, 80-120, 100-200), en mode sport, record ou
  pas : elle reste jusqu'a ce que tu la fermes, pied a fond (leve d'abord le pied)
- **Bilan sport** quand tu passes sur P en mode sport : chronos, derniere courbe, maxi du trajet,
  temperatures (nouveau, 1.7)
- **Profils en un clic** : Quotidien, Run ou Minimal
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
   2. Installer en essai : **CarPlay seulement**, **Android Auto seulement** ou **les deux**,
      puis redemarrer
   3. Branche le telephone et lance ta navigation. Tout marche ? Attends 1 minute, puis
      "3. Mettre en definitif"

Le telephone que tu n'as pas choisi marche comme avant, avec le cockpit d'origine.
Les videos montrent une version plus ancienne : le choix du telephone n'y est pas encore.

Detail dans `LISEZMOI.txt`.

## Mettre a jour RQL

Tu as deja RQL (ou la toolbox) installe ? Pas besoin de refaire le Software update :

1. Telecharger le nouveau `RQL-carte-SD` dans **Releases**.
2. **Vider la carte SD** : il ne doit rien rester de l'ancienne version. Le plus simple est de
   la **formater en FAT32** (clic droit sur la carte -> Formater -> Systeme de fichiers FAT32
   -> Demarrer). Attention, ca efface tout ce qu'il y a dessus. Au-dela de 32 Go, Windows ne
   propose pas FAT32 : prends une carte de 32 Go ou moins.
   Puis decompresser le zip a la RACINE de la carte vide (`metainfo2.txt` doit etre a la racine).
3. Contact mis, carte dans le lecteur **SD1** : Green Menu -> RQL_menu ->
   **MISE A JOUR depuis la carte SD**. Tes options, tes records et ton choix de telephone sont gardes.
4. **Redemarrer l'autoradio** (juste en dessous), branche le telephone, verifie que tout marche.
5. Attends 1 minute, puis **3. Mettre en definitif**.

Pas de bouton "MISE A JOUR" dans ton menu (version 1.6.2 ou plus ancienne) ? Une derniere fois :
Green Menu -> MIB STD2 Toolbox -> Customization -> GreenMenu -> **Copy custom Green Engineering Menu
screens and scripts to unit**, ferme et rouvre le Green Menu, puis reprends a l'etape 3.

Changer de telephone plus tard : RQL_menu -> **Telephones : choix suivant**, puis redemarre.

Installation refusee a cause de "dual navigation" ? Green Menu -> MIB STD2 Toolbox -> Customization -> Navigation -> **Disable dual navigation**, redemarre l'autoradio, puis refais **2. Installer en essai**.
Autoradio pas compatible ? Suis le guide [MISE-A-JOUR-1.4.1.md](MISE-A-JOUR-1.4.1.md) pour envoyer ton diagnostic.

## Licence et credits

Le cockpit RQL est une version modifiee de [mst2-cluster-nav](https://github.com/perkthefox/mst2-cluster-nav)
d'Anton Perk, sous licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr) :
meme licence ici, pas de vente. Licence de la MIB STD2 Toolbox : dossier `licences`.
