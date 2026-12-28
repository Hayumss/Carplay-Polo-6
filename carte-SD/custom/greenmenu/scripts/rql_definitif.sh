#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "$(dit "Mettre en definitif" "Make permanent")"
if ! installe; then
  dit "RQL n'est pas installe." "RQL is not installed."
elif [ -e $GARDE/definitif ]; then
  dit "Deja en definitif : rien a faire." "Already permanent: nothing to do."
  exit 0
elif [ -e $MEM/rql-arme ]; then
  dit "PAS ENCORE : redemarre l'autoradio, verifie que tout marche, puis reviens ici." "NOT YET: restart the radio, check that everything works, then come back here."
elif [ ! -e $MEM/rql-marche ]; then
  dit "PAS ENCORE : RQL ne tourne pas en ce moment." "NOT YET: RQL is not running right now."
  [ -s $GARDE/raison ] && dit "Raison : $(cat $GARDE/raison)" "Reason: $(raison)"
  dit "Refais 'MISE A JOUR depuis la carte SD', redemarre, et reviens pendant ce demarrage." "Do 'UPDATE from the SD card' again, restart, and come back during that start."
elif [ ! -e $MEM/rql-interface-calme ]; then
  dit "PAS ENCORE : l'essai vient de demarrer. Attends 1 minute et recommence." "NOT YET: the trial has just started. Wait 1 minute and try again."
else
  ouvrir_systeme
  changer $SERVICES origine_services avec_services
  fermer_systeme
  if ! inscrit; then
    dit "RATE : le demarrage n'a pas pu etre change. Rien de grave : RQL s'arretera au prochain." "FAILED: the startup could not be changed. No harm done: RQL will stop at the next start."
    exit 1
  fi
  : > $GARDE/definitif
  rm -f $GARDE/raison $GARDE/pauses
  noter "definitif"
  retirer_ancienne || dit "(les anciens fichiers n'ont pas pu etre retires, sans consequence)" "(the old files could not be removed, no consequence)"
  sync
  dit "EN DEFINITIF : RQL se lancera a chaque demarrage." "PERMANENT: RQL will run at every start."
  exit 0
fi
exit 1
