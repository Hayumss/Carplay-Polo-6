#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
{ # lu en entier avant de partir : ce fichier est remplacé en route
  titre "$(dit "Installer ou mettre a jour" "Install or update")"
  if ! C=$(carte_rql); then
    ancienne=
    for v in /media/mp00?; do [ -e $v/custom/mst2-cluster-nav ] && ancienne=1; done
    if [ -n "$ancienne" ]; then
      dit "Cette carte n'a pas la 2.0. Pour l'installer, fais d'abord RQL_avance ->" "This card is not version 2.0. To install it, first use RQL_avance ->"
      dit "'TOUT DESINSTALLER', puis installe-la comme la premiere fois." "'UNINSTALL EVERYTHING', then install it like the first time."
    else
      dit "Carte SD avec RQL introuvable. Decompresse le paquet a la RACINE d'une carte" "No SD card with RQL found. Unzip the package to the ROOT of a FAT32"
      dit "en FAT32, mets-la dans SD1 et recommence." "card, put it in SD1 and try again."
    fi
    echo
    dit "Rien n'a ete modifie." "Nothing was changed."
    exit 1
  fi
  combien=0
  for v in /media/mp00?; do [ -s $v/custom/rql/controle.txt ] && combien=$((combien + 1)); done
  if [ $combien -gt 1 ]; then
    dit "Deux cartes ont RQL : je ne sais pas laquelle prendre. Enleve l'ancienne et recommence." "Two cards have RQL: cannot tell which one to use. Remove the old one and try again."
    dit "Rien n'a ete modifie." "Nothing was changed."
    exit 1
  fi
  T=$MEM/rql-maj.sh
  if ! cp $C/custom/greenmenu/scripts/rql_maj.sh $T || [ "$(tail -1 $T)" != "# fin rql_maj" ] ||
      ! ksh -n $T; then
    rm -f $T
    dit "La carte est abimee : formate-la et decompresse le paquet a nouveau." "The card is damaged: format it and unzip the package again."
    dit "Rien n'a ete modifie." "Nothing was changed."
    exit 1
  fi
  ksh $T $C
  r=$?
  rm -f $T
  exit $r
}
