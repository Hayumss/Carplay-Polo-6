#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Mettre en definitif"
if ! ok_installe; then
  pas_installe
  exit 1
fi
if [ -e $DATA/enabled ]; then
  echo "Deja en definitif."
  echo
  etat
  exit 0
fi
if [ -e /dev/shmem/mst2-cluster-nav-armed ]; then
  echo "PAS ENCORE : tu n'as pas encore redemarre depuis l'installation. Fais"
  echo "'Redemarrer l'autoradio', verifie que tout marche, puis reviens ici."
  exit 1
fi
if [ ! -e /dev/shmem/mst2-cluster-nav-on ]; then
  echo "PAS ENCORE : le cockpit RQL ne tourne pas en ce moment."
  echo "Fais '2. Installer en essai', redemarre, verifie que la carte s'affiche,"
  echo "puis reviens ici pendant ce demarrage."
  exit 1
fi
if [ ! -e /dev/shmem/mst2-cluster-nav-hmi-ok ]; then
  echo "PAS ENCORE : l'essai vient de demarrer. Attends 1 minute et recommence."
  exit 1
fi
$SET enable > /dev/null 2>&1
sync
if [ -e $DATA/enabled ]; then
  echo "EN DEFINITIF : le cockpit RQL se lancera a chaque demarrage."
else
  echo "REFUSE : le module n'est plus inscrit. Refais '2. Installer en essai'."
fi
echo
etat
