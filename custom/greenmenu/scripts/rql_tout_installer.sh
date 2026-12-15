#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Tout installer"
if [ ! -x $SCR/mcn_install.sh ]; then
  echo "Scripts absents de l'autoradio."
  echo "Refais : GreenMenu -> 'Copy custom Green Engineering Menu screens and scripts to unit'."
  exit 1
fi

if grep -q '>>> rql' $HMI 2>/dev/null; then
  echo "-- Ancien module d'essai : retrait"
  ksh $SCR/rql_retirer_test.sh | tail -3
  echo
fi

. $SCR/mcn_common.sh
if mcn_navignore_lines > /dev/null 2>&1; then
  echo "INSTALLATION REFUSEE. Rien n'a ete modifie."
  echo "Le patch 'dual navigation' de la toolbox est active : RQL ne peut pas"
  echo "s'installer par-dessus. Desactive-le d'abord :"
  echo "GreenMenu -> Customization -> Navigation -> Disable dual navigation,"
  echo "puis redemarre l'autoradio (bouton marche appuye 10 s) et recommence."
  exit 1
fi

echo "-- Cockpit RQL : installation depuis la carte SD"
$SCR/mcn_install.sh > /dev/shmem/rql-install.txt 2>&1
r=$?
if [ $r -ne 0 ] || [ ! -e $DATA/trial ]; then
  tail -8 /dev/shmem/rql-install.txt
  rm -f /dev/shmem/rql-install.txt
  echo
  echo "INSTALLATION REFUSEE (raison au-dessus, en anglais). Rien n'a ete modifie."
  echo "Pour l'explication : '1. Verifier la compatibilite'."
  exit 1
fi
rm -f /dev/shmem/rql-install.txt

if [ ! -e $DATA/options ]; then
  echo 7000 > $DATA/revbar
  rm -f $DATA/revbar-noinfo $DATA/revbar-nobar $DATA/revbar-nomusic $DATA/revbar-nowarm $DATA/revbar-nostats $DATA/image-legere $DATA/revbar-noboite $DATA/revbar-noturbo $DATA/revbar-nolimite $DATA/revbar-sport $DATA/boite-seuil $DATA/boite-delai
  touch $DATA/options
fi
[ -z "$1" ] || choisir_telephones "$1"
sync

. $SCR/util_mount.sh
for e in mst2-cluster-nav.esd rql.esd rql-avance.esd rql-carplay-cockpit.esd; do
  rm -f $GEM/$e
done
for s in rql_cn_activer rql_cn_desactiver rql_cn_desinstaller rql_cn_etat rql_cn_installer \
    rql_cn_essai rql_cn_carte rql_cn_fleches rql_cn_fps20 rql_cn_fps25 rql_cn_zoom125 \
    rql_cn_zoom_off rql_cn_revbar6000 rql_cn_revbar7000 rql_cn_revbar_off rql_masquer_anglais \
    rql_essai_regime rql_install_core rql_journal; do
  rm -f $SCR/$s.sh
done
sync
. $SCR/util_mount_ro.sh

echo
echo "INSTALLE EN ESSAI pour : $(telephones_nom)"
echo
liste_options
echo
echo "Maintenant :"
echo " - redemarre l'autoradio ('Redemarrer l'autoradio', en haut du menu) : c'est le demarrage d'essai ;"
echo " - branche le telephone, lance ta navigation : la carte doit s'afficher sur le cockpit ;"
echo " - si tout marche, attends 1 minute puis '3. Mettre en definitif'."
echo "Si quelque chose ne va pas, redemarre simplement : tout revient d'origine."
