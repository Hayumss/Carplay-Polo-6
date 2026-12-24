#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "Verifier la compatibilite"
echo "Rien n'est change : on compare seulement (quelques secondes)."
echo
C=$(carte_rql) || { echo "Carte SD avec RQL introuvable : mets la carte et recommence."; exit 1; }
T=$MEM/rql-compatibilite.txt
echo "Interface : $(version_hmi)"
if controler_type > $T && controler_systeme $C/custom/rql/systeme.txt > $T; then
  if navigation_double; then
    echo "PAS ENCORE :"
    dire_navigation_double
  else
    echo "COMPATIBLE : tu peux installer."
  fi
else
  sed 's/^/   /' < $T
  echo
  echo "PAS COMPATIBLE : n'installe pas, ce serait refuse de toute facon."
  echo "RQL_avance -> 'Enregistrer un diagnostic' copie les fichiers de ton autoradio sur la"
  echo "carte, pour en faire une version adaptee."
fi
rm -f $T
