#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "$(dit "Desactiver" "Disable")"
if ! installe; then
  dit "RQL n'est pas installe." "RQL is not installed."
  exit 1
fi
rm -f $GARDE/definitif $GARDE/essai
ouvrir_systeme
changer $SERVICES origine_services cat
fermer_systeme
noter "desactive"
sync
dit "RQL ne se lancera plus, des le prochain demarrage. Tes reglages sont gardes." "RQL will no longer run, from the next start. Your settings are kept."
dit "Pour le remettre : 'MISE A JOUR depuis la carte SD'." "To put it back: 'UPDATE from the SD card'."
