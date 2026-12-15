#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Diagnostic"
c=$(ou_carte) || { echo "Aucune carte SD trouvee. Mets la carte et recommence."; exit 1; }
[ -e $SCR/mcn_common.sh ] && . $SCR/mcn_common.sh
d=$c/rql-diagnostic-$(date +%Y%m%d-%H%M)
out=$d/diagnostic.txt
F=$d/fichiers
mkdir -p $F 2>/dev/null
: > $out 2>/dev/null || { echo "Impossible d'ecrire sur la carte ($c). Est-elle protegee en ecriture ?"; exit 1; }
echo "Patiente, ca prend jusqu'a une minute (environ 80 Mo sur la carte)..."

SRC=
v=$(mcn_card 2>/dev/null) && SRC=$v/custom/mst2-cluster-nav
LISTE=/dev/shmem/rql-diag-liste
{
  [ -n "$SRC" -a -s "$SRC/firmware.list" ] && awk '!/^#/ && NF >= 2 { print $1 }' < $SRC/firmware.list
  for f in /tsd/bin/displaymanager/tsd.mibstd2.system.displaymanager /usr/lib/libOpenMAXAL.so.1 \
      /tsd/lib/common/libtsd.common.so /tsd/lib/connectivitycommon/libtsd.connectivity.common.so \
      /tsd/bin/sal/tsd.mibstd2.sal.main /tsd/lib/sal/carplay/libext.apple.carplay.airplay.so \
      /tsd/lib/sal/carplay/libext.apple.carplay.support.so /tsd/lib/sal/gal/libext.google.gal.receiver.so \
      /usr/lib/libmxcvpu.so.1 /usr/lib/libiap2client.so.1 /usr/sbin/mm-ipod /lib/dll/ipod-drvr-iap2.so \
      /tsd/etc/system/cpu.conf /tsd/hmi/runHMI.sh /tsd/hmi/HMI/config/bundles.properties \
      /tsd/hmi/ifs/MIBHMI.jxe /tsd/hmi/ifs/tsd.mibstd2.hmi.v2.jxe; do
    echo $f
  done
} | awk '!vu[$0]++' > $LISTE

CT=/dev/shmem/rql-diag-compat
: > $CT
if [ ! -e $SCR/mcn_common.sh ]; then
  compat=inconnu
  echo "(scripts RQL absents de l'autoradio : refais 'Copy custom ... to unit')" >> $CT
elif [ -z "$SRC" ]; then
  compat=inconnu
  echo "(module RQL absent de la carte : pas de comparaison)" >> $CT
else
  compat=oui
  mcn_check_version >> $CT 2>&1 && echo "Version HMI : OK" >> $CT ||
    { echo "Version HMI : $(mcn_hmi_version) pas prevue (testees : $HMI_VERSIONS)" >> $CT; compat=non; }
  mcn_check_unit $SRC/preload.list >> $CT 2>&1 && echo "Type d'autoradio : OK" >> $CT || compat=non
  mcn_check_firmware $SRC/firmware.list >> $CT 2>&1 && echo "Fichiers du systeme : tous identiques" >> $CT ||
    compat=non
  mcn_navignore_lines > /dev/null 2>&1 &&
    { echo "Patch toolbox 'dual navigation' : ACTIVE, a desactiver avant d'installer RQL" >> $CT; navig=1; }
fi

{
  echo "RQL - diagnostic du $(date)"
  echo
  echo "== Autoradio"
  if [ -f /tsd/var/persistence/.persistence.vault ]; then
    echo "Train : $(awk '/46924065 401 25/ { print $4 }' < /tsd/var/persistence/.persistence.vault | sed 's/[^[:print:]]//g' | head -1)"
  else
    echo "Train : (introuvable)"
  fi
  echo "HMI : $(sed -n 's/^VERSION=//p' < $HMI | head -1)"
  echo "Systeme : $(uname -a 2>/dev/null)"
  echo "Module sur la carte : $(head -1 < $SRC/MANIFEST 2>/dev/null || echo absent)"
  echo
  echo "== Compatibilite : $compat"
  cat < $CT
  echo
  echo "== Fichiers de l'autoradio copies dans fichiers/"
  while read f; do
    n=$(echo "$f" | sed 's#^/##; s#/#_#g')
    if [ ! -f "$f" ]; then
      echo "absent  $f"
    elif cp "$f" "$F/$n" 2>/dev/null; then
      case "$f" in
        *.jxe) echo "copie   $f" ;;
        *) echo "copie   $f $(mcn_sum "$f" 2>/dev/null)" ;;
      esac
    else
      echo "ECHEC   $f (carte pleine ?)"
      rm -f "$F/$n"
    fi
  done < $LISTE
  echo
  echo "== Ou sont les bibliotheques CarPlay / Android Auto"
  ls -l /tsd/bin/sal /tsd/lib/sal/carplay /tsd/lib/sal/gal /tsd/hmi/ifs 2>&1
  echo
  echo "== Etat RQL"
  etat
  echo
  echo "== Historique"
  [ -s $DATA/history ] && tail -20 < $DATA/history || echo "(vide)"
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
  echo "== Vue du cockpit"
  echo "vue (n vue preset) : $(cat /dev/shmem/mst2-cluster-nav-view 2>/dev/null || echo absent)"
  for l in $DATA/log.1 $DATA/log /dev/shmem/mst2-cluster-nav.log; do
    [ -f $l ] || continue
    echo "-- $l"
    grep -E -i 'cockpit view|data ?rate|cluster map|cluster stream|transcode' < $l | tail -80
  done
  echo

  echo "== Pochette et alertes"
  echo "alerte (n type valeur seuil) : $(cat /dev/shmem/mst2-cluster-nav-alert 2>/dev/null || echo absent)"
  for l in $DATA/log.1 $DATA/log /dev/shmem/mst2-cluster-nav.log; do
    [ -f $l ] || continue
    echo "-- $l"
    grep -E -i 'cover|now playing|cluster media|alert' < $l | tail -40
  done
  echo
  echo "== Marques en memoire"
  ls -l /dev/shmem 2>/dev/null | grep -E 'mst2|rql' | grep -v rql-diag
  echo
  echo "== Demarrage des modules"
  grep '^Bundle\.Startup\.Lateload' < /tsd/hmi/HMI/config/bundles.properties
  grep -n '^# >>> ' < $HMI
  echo
  echo "== Espace"
  df -k /tsd/var $c 2>/dev/null
} > $out 2>&1
rm -f $LISTE $CT
grep -v ':SignalAction:' < $out > $d/diag.tmp && mv -f $d/diag.tmp $out
sync

if [ ! -s $out ]; then
  echo "Impossible d'ecrire sur la carte ($c). Est-elle protegee en ecriture ?"
  exit 1
fi
case $compat in
  oui)
    echo "COMPATIBLE : ton autoradio a la bonne version."
    if [ "$navig" = 1 ]; then
      echo "   Le patch 'dual navigation' de la toolbox est active : RQL ne peut pas"
      echo "   s'installer par-dessus. Desactive-le d'abord :"
      echo "   GreenMenu -> Customization -> Navigation -> Disable dual navigation,"
      echo "   puis redemarre l'autoradio (bouton marche appuye 10 s) et recommence."
    else
      echo "Tu peux installer RQL."
    fi ;;
  non)
    echo "PAS COMPATIBLE : ton autoradio n'a pas la version prevue, n'installe pas RQL."
    echo "C'est normal et sans risque : rien n'a ete installe ni modifie."
    echo "Les fichiers de ton autoradio sont enregistres sur la carte"
    echo "pour qu'on puisse faire une version compatible avec la tienne." ;;
  *) echo "Compatibilite non verifiee (voir le fichier). Les fichiers sont quand meme enregistres." ;;
esac
echo
echo "Dossier : $d"
echo "$(ls $F | wc -l | tr -d ' ') fichiers de l'autoradio copies."
if grep -q '^ECHEC' < $out; then
  echo "ATTENTION, certains fichiers n'ont pas pu etre copies (carte pleine ?) :"
  grep '^ECHEC' < $out
fi
echo
echo "Envoie TOUT le dossier ${d##*/} (zippe-le sur le PC)."
echo "Pas de donnees personnelles dedans (ni numero de serie, ni telephone)."
