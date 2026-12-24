#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
{ # lu en entier avant de partir : ce fichier est remplacé en route
  titre "Installer ou mettre a jour"
  if ! C=$(carte_rql); then
    ancienne=
    for v in /media/mp00?; do [ -e $v/custom/mst2-cluster-nav ] && ancienne=1; done
    if [ -n "$ancienne" ]; then
      echo "Cette carte a une version 1.7. Pour y revenir, fais d'abord RQL_avance ->"
      echo "'TOUT DESINSTALLER', puis installe-la comme la premiere fois."
    else
      echo "Carte SD avec RQL introuvable. Decompresse le paquet a la RACINE d'une carte"
      echo "en FAT32, mets-la dans SD1 et recommence."
    fi
    echo
    echo "Rien n'a ete modifie."
    exit 1
  fi
  combien=0
  for v in /media/mp00?; do [ -s $v/custom/rql/controle.txt ] && combien=$((combien + 1)); done
  if [ $combien -gt 1 ]; then
    echo "Deux cartes ont RQL : je ne sais pas laquelle prendre. Enleve l'ancienne et recommence."
    echo "Rien n'a ete modifie."
    exit 1
  fi
  T=$MEM/rql-maj.sh
  if ! cp $C/custom/greenmenu/scripts/rql_maj.sh $T || [ "$(tail -1 $T)" != "# fin rql_maj" ] ||
      ! ksh -n $T; then
    rm -f $T
    echo "La carte est abimee : formate-la et decompresse le paquet a nouveau."
    echo "Rien n'a ete modifie."
    exit 1
  fi
  ksh $T $C
  r=$?
  rm -f $T
  exit $r
}
