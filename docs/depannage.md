<p align="right"><a href="en/troubleshooting.md"><img src="https://img.shields.io/badge/Read%20in%20English-1F6FEB?style=for-the-badge" alt="Read in English"></a></p>

# Dépannage

[Retour à l'accueil](../README.md)

<p align="center">
  <a href="https://discord.gg/gAr964KJsX"><img src="../images/discord.png" alt="Une question, un problème ? Viens sur le Discord" width="400"></a>
</p>

Tu ne trouves pas ta réponse ici ? **Passe sur le Discord**, je t'aide là-bas.

| Problème | Quoi faire |
|---|---|
| **Installation refusée : version non compatible** | RQL accepte seulement `P0478T` et `P0480T` ([trouver ta version](installation.md#trouver-ta-version)). Rien n'a été modifié. |
| **Installation refusée : « dual navigation »** | Green Menu → MIB STD2 Toolbox → Customization → Navigation → **Disable dual navigation**. Redémarre, puis recommence. |
| **Installation refusée : fichier abîmé** | Formate la carte SD, décompresse de nouveau le zip, puis recommence. |
| **Pas de bouton MISE A JOUR** | Le menu de la carte n'est pas encore copié. Refais les étapes 3 et 4 de la [première installation](installation.md#première-installation). |
| **RQL a disparu après un redémarrage** | L'essai n'a pas été mis en définitif. Refais la [mise à jour](installation.md#mettre-à-jour). |
| **Pas de carte sur le cockpit** | Vérifie le téléphone choisi dans le menu RQL → **Téléphone**, et que **Carte au cockpit** est allumé. |
| **Pas de flèches avec Waze** | C'est normal : Waze n'envoie pas ces infos à la voiture. |
| **Le bas de la carte est coupé** | Menu RQL → Téléphone → éteins **Image nette**. |

## Arrêter RQL sans le menu

1. Sur une carte SD, crée un fichier vide nommé `rql-arret`, sans `.txt` à la fin.
2. Mets la carte dans la voiture : RQL s'arrête.

Si la carte est là pendant un démarrage, il faudra refaire la mise à jour pour remettre RQL.

## Envoyer un diagnostic

1. Branche le téléphone et attends que le problème arrive.
2. Mets une carte SD, puis menu RQL → **Système** → **Diagnostic**.
3. Passe sur le **[Discord](https://discord.gg/gAr964KJsX)** et décris ce que tu vois.

> **N'envoie pas le dossier du diagnostic en public.** Il peut contenir des informations sur ta voiture.
