#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
# Le travail est fait par rql_maj.sh de la CARTE : c'est la nouvelle version qui sait s'installer.
{
  titre "Mise a jour"
  C=
  vieux=
  for v in /media/mp00?; do
    if [ -s $v/custom/greenmenu/scripts/rql_maj.sh ]; then
      C=$v
      break
    fi
    [ -e $v/custom/greenmenu/0-rql-menu.esd ] && vieux=$v
  done
  if [ -z "$C" ]; then
    if [ -n "$vieux" ]; then
      echo "La version sur la carte est trop ancienne pour ce bouton (avant la 1.6.3)."
      echo "Mets la derniere version sur la carte, ou passe par GreenMenu -> 'Copy custom...'."
    else
      echo "Carte SD avec RQL introuvable."
      echo "Decompresse le nouveau RQL-carte-SD a la RACINE d'une carte vide en FAT32,"
      echo "mets-la dans SD1 et recommence."
    fi
    echo
    echo "Rien n'a ete modifie."
    exit 1
  fi
  T=/dev/shmem/rql-maj.sh
  if ! cp $C/custom/greenmenu/scripts/rql_maj.sh $T ||
      [ "$(tail -1 $T)" != "# fin rql_maj" ] || ! ksh -n $T; then
    rm -f $T
    echo "La carte est abimee ou mal copiee : formate-la et decompresse le paquet a nouveau."
    echo "Rien n'a ete modifie."
    exit 1
  fi
  ksh $T $C
  r=$?
  rm -f $T
  exit $r
}
