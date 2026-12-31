<p align="right"><b>Français</b> · <a href="README.en.md">English</a></p>

<h1 align="center">Navigation CarPlay et Android Auto<br>sur le Virtual Cockpit de la VW Polo</h1>

<p align="center"><b>Waze, Google Maps et Plans directement sur le compteur (cluster)</b><br>Infos moteur en direct, puissance, chronos 0-100, mode Circuit, radars de stationnement et menu tactile</p>

<p align="center">
  <a href="https://hayumss.github.io/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit/essai/?fr"><img src="images/essai-anime.gif" alt="Essaie RQL dans ton navigateur : touche le menu, le Virtual Cockpit change" width="100%"></a>
</p>

<p align="center">
  <a href="https://hayumss.github.io/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit/essai/?fr"><img src="images/essayer.png" alt="Essayer le cockpit en direct" width="520"></a>
  <br><br>
  <a href="https://www.paypal.me/callmehayums"><img src="images/soutenir.png" alt="Soutenir le projet avec PayPal" width="520"></a>
  <br><br>
  <a href="https://discord.gg/gAr964KJsX"><img src="images/discord.png" alt="Une question, un problème ? Viens sur le Discord" width="520"></a>
</p>

<p align="center">
  <a href="../../releases/latest"><img src="https://img.shields.io/badge/T%C3%A9l%C3%A9charger%20RQL%202.0-30363D?style=for-the-badge" alt="Télécharger RQL 2.0"></a>
</p>

RQL affiche la carte de ton téléphone (**Waze, Plans, Google Maps**) sur le Virtual Cockpit de la **VW Polo AW**, avec les infos du moteur, des chronos et un menu tactile. C'est **gratuit**.

> [!IMPORTANT]
> **Il faut la navigation d'origine Volkswagen dans la voiture.** Sans le GPS d'origine sur l'écran central, RQL ne peut rien afficher sur le Virtual Cockpit. CarPlay ou Android Auto seul ne suffit pas.

**[Compatibilité](#compatibilité)** · **[Fonctions](#ce-que-fait-rql)** · **[Installation](docs/installation.md)** · **[Mise à jour](docs/installation.md#mettre-à-jour)** · **[Dépannage](docs/depannage.md)**

<p align="center"><sub>Images faites sur PC avec le vrai affichage de RQL. La carte et les valeurs sont inventées.</sub></p>

## Soutiens le projet

Derrière RQL, il n'y a pas d'entreprise. **Juste un passionné et sa Polo.**

Je teste sur ma propre voiture, et les écrans noirs, c'est moi qui les ai eus. Je pourrais vendre RQL. Je préfère le donner à tout le monde : **pas de pub, pas d'abonnement, rien de bloqué.**

En échange, je ne demande rien. Mais si RQL tourne dans ta voiture et te donne le sourire, un petit don me touche vraiment et m'aide à continuer. **Chaque don compte.**

<p align="center">
  <a href="https://www.paypal.me/callmehayums"><img src="images/soutenir.png" alt="Soutenir le projet avec PayPal" width="400"></a>
</p>

## Une question, un problème ?

**Viens sur le Discord.** C'est là que je réponds et que j'aide. Dis ta voiture, la version de ton autoradio et ce que tu vois, avec une photo si tu peux.

<p align="center">
  <a href="https://discord.gg/gAr964KJsX"><img src="images/discord.png" alt="Une question, un problème ? Viens sur le Discord" width="400"></a>
</p>

## Compatibilité

| | Il te faut |
|---|---|
| **Voiture** | VW Polo 6 (AW) avec Virtual Cockpit, environ 2018 à 2021 |
| **Navigation** | **Navigation d'origine Volkswagen, obligatoire** |
| **Autoradio** | MIB2 Standard, version `P0478T` ou `P0480T` ([où la trouver](docs/installation.md#trouver-ta-version)) |
| **Téléphone** | iPhone (CarPlay) ou Android (Android Auto) |
| **Branchement** | Câble USB, directement sur la prise de la voiture |
| **Carte SD** | 32 Go au plus, en FAT32, vide |
| **Première fois** | VCDS, son câble et un PC, pour activer le Green Menu |

> **Pas de boîtier sans fil.** Les petits adaptateurs (dongles) vendus sur Amazon et ailleurs pour avoir CarPlay ou Android Auto sans fil ne sont pas compatibles. Débranche le boîtier et relie ton téléphone avec un câble.

Le **MIB3** n'est pas compatible. Un doute sur ta version ? RQL la vérifie avant d'installer et refuse les autres sans rien changer.

## Ce que fait RQL

Appuie sur un titre pour ouvrir ou fermer.

<details open>
<summary><b>Tous les jours : carte, moteur et musique</b></summary>
<br>

La carte au centre, le compte-tours en haut, les températures à gauche, la musique à droite.

<img src="images/quotidien.png" alt="Carte, infos moteur et musique" width="100%">

</details>

<details open>
<summary><b>Run : puissance et chronos</b></summary>
<br>

Puissance, couple, turbo, G et chronos. Après chaque run, la courbe de puissance s'affiche. Sur P, tu as le bilan.

<img src="images/run-anime.gif" alt="Le mode Run pendant un 0 à 100" width="100%">

<img src="images/courbe.png" alt="Courbe de puissance" width="100%">

<img src="images/bilan.png" alt="Bilan sport" width="100%">

</details>

<details open>
<summary><b>Circuit : tout l'écran, sans la carte</b></summary>
<br>

Rapport, vitesse, régime, températures et chronos **0-100**, **80-120** et **100-200**, avec tes records.

<img src="images/circuit.png" alt="Mode Circuit" width="100%">

</details>

<details>
<summary><b>Flèches de direction</b></summary>
<br>

Avant un virage, la flèche prend la place de la musique. Ça marche en CarPlay avec Plans et Google Maps. Waze n'envoie pas ces infos à la voiture.

<img src="images/fleches.png" alt="Flèche avant un virage" width="100%">

</details>

<details>
<summary><b>Radars avant et arrière</b></summary>
<br>

À activer dans le menu.

<img src="images/radars.png" alt="Radars de stationnement" width="100%">

</details>

<details>
<summary><b>Résumé du trajet et records</b></summary>
<br>

Il s'affiche quand tu passes sur P.

<img src="images/resume.png" alt="Résumé du trajet et records" width="100%">

</details>

<details>
<summary><b>Alertes boîte chaude (DQ200) et turbo</b></summary>
<br>

Pour ménager la boîte à l'arrêt et le turbo avant de couper.

<img src="images/alerte-boite.png" alt="Alerte boîte chaude" width="100%">

<img src="images/alerte-turbo.png" alt="Alerte turbo chaud" width="100%">

</details>

<details>
<summary><b>Le menu RQL, au doigt</b></summary>
<br>

Tout se règle sur l'écran central : profils, couleur, affichages, alertes, mise à jour.

<img src="images/menu-profils.png" alt="Menu, page Profils" width="100%">

<img src="images/menu-cockpit.png" alt="Menu, page Cockpit" width="100%">

</details>

## Installation

1. Télécharge **`RQL-carte-SD-2.0.zip`** dans **[Releases](../../releases/latest)**.
2. Décompresse-le à la racine d'une carte SD vide.
3. Mets la carte dans la voiture et suis le **[guide d'installation](docs/installation.md)**.

Le premier démarrage est toujours un **essai** : si quelque chose ne va pas, redémarre et l'autoradio revient d'origine.

Tu as déjà RQL ? Va directement à **[Mettre à jour](docs/installation.md#mettre-à-jour)**.

## Nouveau dans la 2.0

- Tout le cockpit réécrit
- Menu RQL tactile, à la place du Green Menu une fois installé
- **Français ou anglais**, pour le menu et le cockpit
- Mode Circuit
- Radars de stationnement sur le cockpit (à activer dans le menu)
- Diagnostic plus complet

Corrigé :

- La musique et les flèches qui ne s'affichaient plus avec CarPlay
- Le mode définitif qui se perdait
- Les images abîmées sur l'écran central pendant les longs trajets (à confirmer en voiture)

> **À savoir.** Ces trois corrections et la version anglaise sont testées sur PC, pas encore en voiture. Android Auto n'a pas encore été essayé en voiture avec la 2.0.

## Aide et soutien

- **Une question, un problème ?** Regarde le [dépannage](docs/depannage.md), puis passe sur le **[Discord](https://discord.gg/gAr964KJsX)**.
- **Un script sur mesure pour ta Polo ?** J'en fais aussi (payant). Demande sur le Discord.
- **RQL tourne dans ta voiture ?** Il ne te coûte rien, mais il me prend beaucoup de temps. **[Fais un petit don](https://www.paypal.me/callmehayums)** : ça me touche à chaque fois.

[VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit](https://github.com/Hayumss/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit) et [VW-Polo-Android-Auto-Navigation-Cluster-Virtual-Cockpit](https://github.com/Hayumss/VW-Polo-Android-Auto-Navigation-Cluster-Virtual-Cockpit) contiennent la même chose : prends n'importe lequel.

<sub>Pas de vente. Projet indépendant, sans lien avec Volkswagen, Apple ou Google. Tu l'installes sous ta responsabilité. Licence de la MIB STD2 Toolbox : <a href="carte-SD/licences">carte-SD/licences</a>.</sub>
