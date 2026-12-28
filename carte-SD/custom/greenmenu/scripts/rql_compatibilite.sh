#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "$(dit "Verifier la compatibilite" "Check compatibility")"
dit "Rien n'est change : on compare seulement (quelques secondes)." "Nothing is changed: this only compares (a few seconds)."
echo
C=$(carte_rql) || { dit "Carte SD avec RQL introuvable : mets la carte et recommence." "No SD card with RQL found: insert the card and try again."; exit 1; }
T=$MEM/rql-compatibilite.txt
echo "Interface : $(version_hmi)"
if controler_type > $T && controler_systeme $C/custom/rql/systeme.txt > $T; then
  if navigation_double; then
    dit "PAS ENCORE :" "NOT YET:"
    dire_navigation_double
  else
    dit "COMPATIBLE : tu peux installer." "COMPATIBLE: you can install."
  fi
else
  sed 's/^/   /' < $T
  echo
  dit "PAS COMPATIBLE : n'installe pas, ce serait refuse de toute facon." "NOT COMPATIBLE: do not install, it would be refused anyway."
  dit "RQL_avance -> 'Enregistrer un diagnostic' copie les fichiers de ton autoradio sur la" "RQL_avance -> 'Save diagnostics' copies your radio's files to the card,"
  dit "carte, pour en faire une version adaptee." "to make a version that fits it."
fi
rm -f $T
