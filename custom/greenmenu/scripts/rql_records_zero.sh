#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Records a zero"
ok_installe || { pas_installe; exit 1; }
if [ ! -s $DATA/records ]; then
  echo "Pas de record a effacer."
  exit 0
fi
mv -f $DATA/records $DATA/records.old
sync
echo "Records remis a zero (les anciens sont gardes dans records.old)."
echo "Redemarre l'autoradio pour repartir de zero."
