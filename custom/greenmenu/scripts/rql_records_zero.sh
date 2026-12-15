#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Records a zero"
ok_installe || { pas_installe; exit 1; }
if [ ! -s $DATA/records -a ! -s $DATA/sport-best -a ! -s $DATA/dyno-best ]; then
  echo "Pas de record a effacer."
  exit 0
fi
[ -s $DATA/records ] && mv -f $DATA/records $DATA/records.old
[ -s $DATA/sport-best ] && mv -f $DATA/sport-best $DATA/sport-best.old
[ -s $DATA/dyno-best ] && mv -f $DATA/dyno-best $DATA/dyno-best.old
sync
echo "Records remis a zero (les anciens sont gardes dans records.old)."
echo "C'est pris en compte tout de suite, sans redemarrer."
