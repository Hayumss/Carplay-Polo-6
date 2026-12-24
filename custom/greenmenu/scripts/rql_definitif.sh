#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "Mettre en definitif"
if ! installe; then
  echo "RQL n'est pas installe."
elif [ -e $GARDE/definitif ]; then
  echo "Deja en definitif : rien a faire."
  exit 0
elif [ -e $MEM/rql-arme ]; then
  echo "PAS ENCORE : redemarre l'autoradio, verifie que tout marche, puis reviens ici."
elif [ ! -e $MEM/rql-marche ]; then
  echo "PAS ENCORE : RQL ne tourne pas en ce moment."
  [ -s $GARDE/raison ] && echo "Raison : $(cat $GARDE/raison)"
  echo "Refais 'MISE A JOUR depuis la carte SD', redemarre, et reviens pendant ce demarrage."
elif [ ! -e $MEM/rql-interface-calme ]; then
  echo "PAS ENCORE : l'essai vient de demarrer. Attends 1 minute et recommence."
else
  ouvrir_systeme
  changer $SERVICES origine_services avec_services
  fermer_systeme
  if ! inscrit; then
    echo "RATE : le demarrage n'a pas pu etre change. Rien de grave : RQL s'arretera au prochain."
    exit 1
  fi
  : > $GARDE/definitif
  rm -f $GARDE/raison
  noter "definitif"
  retirer_ancienne || echo "(les anciens fichiers n'ont pas pu etre retires, sans consequence)"
  sync
  echo "EN DEFINITIF : RQL se lancera a chaque demarrage."
  exit 0
fi
exit 1
