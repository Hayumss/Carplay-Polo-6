#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
{ # lu en entier avant de partir : ce fichier s'efface lui-même
  titre "$(dit "Tout desinstaller" "Uninstall everything")"
  ouvrir_systeme
  rendre_origine
  if traces; then
    fermer_systeme
    echo
    dit "DESINSTALLATION INCOMPLETE : le menu est garde pour recommencer." "UNINSTALL INCOMPLETE: the menu is kept so you can try again."
    dit "Fais 'Enregistrer un diagnostic', puis envoie-le." "Use 'Save diagnostics', then send it."
    exit 1
  fi
  if C=$(carte_sd) && [ -s $GARDE/reglages.txt ] && mkdir -p $C/rql-reglages; then
    for f in reglages.txt records.txt; do [ -s $GARDE/$f ] && cp $GARDE/$f $C/rql-reglages/; done
    dit "Tes reglages et records sont copies dans rql-reglages, sur la carte." "Your settings and records are copied to rql-reglages, on the card."
  fi
  rm -rf $LIBS $A_LIBS $GARDE $A_GARDE
  rm -f $MENU/0-rql-menu.esd $MENU/0-rql-menu-avance.esd $SCRIPTS/rql_*.sh $SCRIPTS/mcn_*.sh
  fermer_systeme
  echo
  dit "TOUT EST DESINSTALLE : l'autoradio a ses fichiers d'origine." "EVERYTHING IS UNINSTALLED: the radio has its original files."
  dit "Ferme le Green Menu et redemarre l'autoradio." "Close the Green Menu and restart the radio."
  exit 0
}
