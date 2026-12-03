#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Tout desinstaller"
ok=1

if [ -e $DATA/mst2-cluster-nav.jar ] || grep -q 'mst2-cluster-nav' $HMI 2>/dev/null; then
  echo "-- CarPlay cockpit : remise des fichiers d'origine"
  if [ -x $SCR/mcn_uninstall.sh ]; then
    $SCR/mcn_uninstall.sh > /dev/shmem/rql-uninstall.txt 2>&1 || ok=0
    tail -3 /dev/shmem/rql-uninstall.txt
    rm -f /dev/shmem/rql-uninstall.txt
  else
    ok=0
    echo "Script de desinstallation absent : refais 'Copy custom...' puis recommence."
  fi
  echo
fi

if grep -q '>>> rql' $HMI 2>/dev/null; then
  echo "-- Ancien module d'essai : retrait"
  ksh $SCR/rql_retirer_test.sh | tail -3
  echo
fi

if [ $ok != 1 ]; then
  echo "DESINSTALLATION INCOMPLETE : le menu RQL est garde pour recommencer."
  echo "RQL_avance -> 'Enregistrer un diagnostic', puis envoie-le."
  exit 1
fi

rm -rf /tsd/var/rql
echo "-- Menu RQL : retrait"
echo
echo "TOUT EST DESINSTALLE. L'autoradio est comme a l'origine."
echo "Ferme le Green Menu et redemarre l'autoradio."
echo "Pour reinstaller : carte SD, GreenMenu -> 'Copy custom...', puis"
echo "RQL_menu -> TOUT INSTALLER."
sync
. $SCR/util_mount.sh
rm -f $GEM/0-rql-menu.esd $GEM/0-rql-menu-avance.esd $GEM/rql.esd \
  $GEM/rql-avance.esd $GEM/rql-carplay-cockpit.esd $GEM/mst2-cluster-nav.esd
rm -f $SCR/mcn_*.sh $SCR/rql_*.sh
sync
. $SCR/util_mount_ro.sh
