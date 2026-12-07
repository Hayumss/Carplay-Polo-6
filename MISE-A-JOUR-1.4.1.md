# Mise a jour RQL 1.4.1 : faire le diagnostic de ton autoradio

Ce guide est pour toi si "1. Verifier la compatibilite" t'a dit **PAS COMPATIBLE**
(par exemple si ton autoradio est en P0480T au lieu de P0478T).

La 1.4.1 ne change rien au CarPlay : elle ajoute seulement un diagnostic qui
**enregistre les fichiers de ton autoradio sur la carte SD**. Avec ces fichiers, on peut
preparer une version de RQL compatible avec ton autoradio.

> Tu as deja RQL qui marche et tu veux juste passer en 1.4.1 ? Fais seulement les
> etapes 1 et 2 ci-dessous : ton CarPlay cockpit ne change pas, pas besoin de reinstaller.

**Rien n'est installe ni modifie dans la voiture.** Il n'y a pas de donnees personnelles
dans le diagnostic (ni numero de serie, ni telephone).

---

## Ce qu'il faut

- Ta carte SD (FAT32) avec **au moins 100 Mo libres**
- Un PC
- La toolbox deja installee (si tu as deja vu le menu RQL_menu, c'est bon)

> Tu n'as jamais installe la toolbox ? Fais d'abord les etapes 1 et 2 du `LISEZMOI.txt`
> (Software update -> MIBStd2_Online_Approval), puis reviens ici.

---

## Etape 1 : preparer la carte SD (sur le PC)

1. Telecharge **`RQL-carte-SD-1.4.1.zip`** dans **Releases** :
   https://github.com/Hayumss/Carplay-Polo-6/releases/tag/v1.4.1
2. Mets la carte SD dans le PC.
3. **La carte doit etre en FAT32 et VIDE** : il ne doit rien rester de l'ancienne version.
   Le plus simple est de la **formater** :
   clic droit sur la carte dans l'Explorateur -> **Formater** -> Systeme de fichiers **FAT32**
   -> **Demarrer**.
   - Le formatage **efface tout** ce qu'il y a sur la carte.
   - Si Windows ne propose pas FAT32 (carte de plus de 32 Go), prends une carte de 32 Go
     ou moins.
4. Decompresse le zip a la **RACINE** de la carte (`metainfo2.txt` doit etre directement
   sur la carte, pas dans un sous-dossier).
5. Ejecte la carte proprement.

## Etape 2 : copier le nouveau menu dans l'autoradio

1. Mets le **contact** (moteur allume, c'est mieux).
2. Mets la carte dans le lecteur **SD1**.
3. Maintiens le bouton **MENU** environ 10 secondes -> **Testmode** -> **Green Engineering Menu**.
4. **MIB STD2 Toolbox** -> **Customization** -> **GreenMenu**
   -> **"Copy custom Green Engineering Menu screens and scripts to unit"**.
5. Attends que ce soit termine.

> Cette etape est **obligatoire** : sans elle, l'autoradio garde l'ancien diagnostic
> (celui qui sortait un fichier vide).

## Etape 3 : lancer le diagnostic

1. **Ferme** le Green Menu, puis **rouvre-le** (MENU 10 s -> Testmode -> Green Engineering Menu).
2. **MIB STD2 Toolbox** -> **Customization** -> **RQL_menu** -> **RQL_avance**.
3. Verifie que la ligne s'appelle bien :
   **"Enregistrer un diagnostic + fichiers de l'autoradio sur la carte SD (sans donnees perso)"**.
   Si elle s'appelle encore "Enregistrer un diagnostic sur la carte SD (sans donnees
   personnelles)", refais l'etape 2.
4. Appuie dessus et **attends jusqu'a une minute**.
   Ne retire pas la carte et ne coupe pas le contact pendant ce temps.

## Etape 4 : lire le resultat

Si ton autoradio n'a pas la meme version que celle de RQL, l'ecran affiche :

```
PAS COMPATIBLE : ton autoradio n'a pas la version prevue, n'installe pas RQL.
C'est normal et sans risque : rien n'a ete installe ni modifie.
Les fichiers de ton autoradio sont enregistres sur la carte
pour qu'on puisse faire une version compatible avec la tienne.

Dossier : /media/mp000/rql-diagnostic-20261207-1530
17 fichiers de l'autoradio copies.

Envoie TOUT le dossier rql-diagnostic-20261207-1530 (zippe-le sur le PC).
```

C'est **normal** que ce soit marque PAS COMPATIBLE : c'est justement pour ca qu'on a
besoin de tes fichiers. Le nombre de fichiers peut etre un peu different selon l'autoradio,
c'est pas grave.

**N'appuie PAS sur "2. Installer en essai"** tant qu'on ne t'a pas donne une version
compatible.

Si l'ecran affiche **"ATTENTION, certains fichiers n'ont pas pu etre copies"**, la carte
est pleine : libere de la place sur la carte et recommence l'etape 3.

## Etape 5 : envoyer le dossier

1. Retire la carte et mets-la dans le PC.
2. A la racine de la carte, il y a un dossier **`rql-diagnostic-AAAAMMJJ-HHMM`**
   (avec `diagnostic.txt` et un dossier `fichiers`).
3. Clic droit sur le dossier -> **Compresser dans un fichier ZIP**
   (ou "Envoyer vers -> Dossier compresse").
4. Le zip fait plusieurs dizaines de Mo : il est **trop gros pour Discord**. Envoie-le
   avec **WeTransfer** (gratuit) ou **Google Drive**, puis colle le lien sur le Discord :
   https://discord.gg/gAr964KJsX

---

## En cas de probleme

| Message | Solution |
|---|---|
| "Aucune carte SD trouvee" | Remets la carte dans le lecteur SD1 et recommence. |
| "Impossible d'ecrire sur la carte" | Le petit verrou sur le cote de la carte est sur LOCK : remets-le en position deverrouillee. |
| "Compatibilite non verifiee" | Le contenu RQL n'est pas sur la carte : refais l'etape 1. Les fichiers sont quand meme enregistres, tu peux les envoyer. |
| La ligne du diagnostic a l'ancien nom | Refais l'etape 2 ("Copy custom ..."), puis ferme et rouvre le Green Menu. |
| Je ne trouve pas RQL_menu | La toolbox n'est pas installee : voir `LISEZMOI.txt`, etapes 1 a 3. |
