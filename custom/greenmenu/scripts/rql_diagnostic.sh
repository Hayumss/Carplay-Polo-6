#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Diagnostic"
c=$(ou_carte) || { echo "Aucune carte SD trouvee. Mets la carte et recommence."; exit 1; }
out=$c/rql-diagnostic-$(date +%Y%m%d-%H%M).txt
{
  echo "RQL - diagnostic du $(date)"
  echo
  echo "== Etat"
  echo "HMI : $(sed -n 's/^VERSION=//p' $HMI | head -1)"
  echo "Module : $(head -1 $c/custom/mst2-cluster-nav/MANIFEST 2>/dev/null)"
  etat
  echo
  echo "== Historique"
  [ -s $DATA/history ] && tail -20 $DATA/history || echo "(vide)"
  echo
  echo "== Compte-tours"
  echo "reglage : $(cat $DATA/revbar 2>/dev/null || echo absent)"
  echo "regime : $(cat /dev/shmem/mst2-cluster-nav-rpm 2>/dev/null || echo absent)"
  echo "infos (n eau huile rapport batterie*10 boite couple turbo*10) : $(cat /dev/shmem/mst2-cluster-nav-info 2>/dev/null || echo absent)"
  echo
  echo "== Compte-tours et donnees moteur (journal)"
  for l in $DATA/log.1 $DATA/log /dev/shmem/mst2-cluster-nav.log; do
    [ -f $l ] || continue
    grep -E 'rev bar' < $l | tail -40
  done
  echo
  echo "== Video (journal)"
  for l in /dev/shmem/mst2-cluster-nav.log $DATA/log.1 $DATA/log; do
    [ -f $l ] || continue
    echo "-- $l"
    grep -E 'transcode|cluster stream|zoom|started|settled|start failed' < $l | tail -50
  done
  echo
  echo "== Marques en memoire"
  ls -l /dev/shmem 2>/dev/null | grep -E 'mst2|rql'
  echo
  echo "== Demarrage des modules"
  grep '^Bundle\.Startup\.Lateload' /tsd/hmi/HMI/config/bundles.properties
  grep -n '^# >>> ' $HMI
  echo
  echo "== Espace"
  df -k /tsd/var 2>/dev/null
} > $out 2>&1
if [ -s $out ]; then
  echo "Diagnostic enregistre : $out"
  echo "Il ne contient pas de donnees personnelles."
else
  echo "Impossible d'ecrire sur la carte ($c). Est-elle protegee en ecriture ?"
fi
