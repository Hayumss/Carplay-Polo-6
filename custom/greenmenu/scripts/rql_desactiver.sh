#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "Desactiver"
if ! installe; then
  echo "RQL n'est pas installe."
  exit 1
fi
rm -f $GARDE/definitif $GARDE/essai
ouvrir_systeme
changer $SERVICES origine_services cat
fermer_systeme
noter "desactive"
sync
echo "RQL ne se lancera plus, des le prochain demarrage. Tes reglages sont gardes."
echo "Pour le remettre : 'MISE A JOUR depuis la carte SD'."
