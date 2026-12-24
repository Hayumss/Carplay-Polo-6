#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
{ # lu en entier avant de partir : ce fichier s'efface lui-même
  titre "Tout desinstaller"
  ouvrir_systeme
  rendre_origine
  if traces; then
    fermer_systeme
    echo
    echo "DESINSTALLATION INCOMPLETE : le menu est garde pour recommencer."
    echo "Fais 'Enregistrer un diagnostic', puis envoie-le."
    exit 1
  fi
  if C=$(carte_sd) && [ -s $GARDE/reglages.txt ] && mkdir -p $C/rql-reglages; then
    for f in reglages.txt records.txt; do [ -s $GARDE/$f ] && cp $GARDE/$f $C/rql-reglages/; done
    echo "Tes reglages et records sont copies dans rql-reglages, sur la carte."
  fi
  rm -rf $LIBS $A_LIBS $GARDE $A_GARDE
  rm -f $MENU/0-rql-menu.esd $MENU/0-rql-menu-avance.esd $SCRIPTS/rql_*.sh $SCRIPTS/mcn_*.sh
  fermer_systeme
  echo
  echo "TOUT EST DESINSTALLE : l'autoradio a ses fichiers d'origine."
  echo "Ferme le Green Menu et redemarre l'autoradio."
  exit 0
}
