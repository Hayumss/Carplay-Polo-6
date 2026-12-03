#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Retirer le module d'essai RQL"
B=/tsd/hmi/HMI/config/bundles.properties
D=/tsd/var/rql
T=/dev/shmem
if ! grep -q '>>> rql' $HMI && ! grep -q 'rql\.Activator' $B; then
  echo "Le module de test n'est pas installe : rien a faire."
  rm -rf $D
  exit 0
fi
mkdir -p $D
touch $D/off
sed '/^# >>> rql/,/^# <<< rql/d' $HMI > $T/rql-runHMI.new
sed '/^# >>> rql/,/^# <<< rql/d' $B > $T/rql-bundles.tmp
awk '/^Bundle\.Startup\.Lateload = /{
    p = index($0, " = "); n = split(substr($0, p + 3), a, ","); s = ""
    for (i = 1; i <= n; i++) if (a[i] != "77") s = s (s == "" ? "" : ",") a[i]
    print substr($0, 1, p + 2) s; next
} { print }' < $T/rql-bundles.tmp > $T/rql-bundles.new
rm -f $T/rql-bundles.tmp
if [ ! -s $T/rql-runHMI.new -o ! -s $T/rql-bundles.new ]; then
  echo "ERREUR : resultat vide. Rien n'a ete modifie (le module est seulement coupe)."
elif grep -q '>>> rql' $T/rql-runHMI.new || grep -q 'rql\.Activator' $T/rql-bundles.new ||
    awk -F' = ' '/^Bundle\.Startup\.Lateload = /{n=split($2,a,",");for(i=1;i<=n;i++)if(a[i]=="77")f=1}END{exit !f}' < $T/rql-bundles.new; then
  echo "ERREUR : des lignes RQL restent. Rien n'a ete modifie (le module est seulement coupe)."
elif ! sh -n $T/rql-runHMI.new || ! grep -q 'de.vw.mib.MIBMain' $T/rql-runHMI.new; then
  echo "ERREUR : runHMI.sh obtenu invalide. Rien n'a ete modifie (le module est seulement coupe)."
else
  . $SCR/util_mount.sh
  cp $T/rql-runHMI.new $HMI
  cp $T/rql-bundles.new $B
  sync
  if cmp -s $T/rql-runHMI.new $HMI && cmp -s $T/rql-bundles.new $B; then
    rm -rf $D
    echo "Module de test retire. Redemarre l'autoradio pour finir."
    grep '^Bundle\.Startup\.Lateload = ' $B
  else
    echo "ERREUR : ecriture incomplete. Envoie une photo de cet ecran."
  fi
  sync
  . $SCR/util_mount_ro.sh
fi
rm -f $T/rql-runHMI.new $T/rql-bundles.new
