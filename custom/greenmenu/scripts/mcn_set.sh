#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/mcn_common.sh

if [ ! -e $MCN/mst2-cluster-nav.jar ]; then
  echo "mst2-cluster-nav is not installed."
  exit 1
fi
NEXT="from the next phone connection"
case "$1" in
  enable)
    if grep -q "$LIBDIR/" $CPU_CONF && mcn_installed; then
      touch $MCN/enabled
      rm -f $MCN/off-reason $MCN/hmi-busy $MCN/hmi-strikes
      mcn_history "enabled permanently"
      echo "ENABLED PERMANENTLY: the mod loads on EVERY boot from now on."
    else
      echo "The mod is no longer registered in the stock files ($(cat $MCN/off-reason 2>/dev/null)). Use Install."
    fi
    ;;
  disable)
    rm -f $MCN/enabled $MCN/trial
    mcn_history "disabled"
    echo "Not loaded from the next boot."
    ;;
  trial)
    rm -f $MCN/off-reason $MCN/hmi-busy $MCN/hmi-strikes
    touch /dev/shmem/mst2-cluster-nav-armed $MCN/trial
    mcn_history "trial boot armed"
    echo "TRIAL BOOT armed: the NEXT boot loads the mod ONCE; then press 'ENABLE PERMANENTLY'."
    ;;
  arrows|auto) echo $1 > $MCN/mode; echo "Cluster mode: $1 ($NEXT)" ;;
  fps10|fps20|fps25|fps30) echo ${1#fps} > $MCN/fps; echo "Cluster video: ${1#fps} fps ($NEXT)" ;;
  keyframe0) rm -f $MCN/keyframe; echo "Cluster video: a key frame only when needed ($NEXT)" ;;
  keyframe1|keyframe2) echo ${1#keyframe} > $MCN/keyframe; echo "Cluster video: a key frame every ${1#keyframe} s ($NEXT)" ;;
  scene-map) rm -f $MCN/scene; echo "Cluster: phone map only ($NEXT)" ;;
  scene-app) echo app > $MCN/scene; echo "Cluster: phone map with its maneuver card, experimental ($NEXT)" ;;
  display)
    card=$(mcn_card) || { echo "Toolbox SD card not found."; exit 1; }
    if [ -s $card/mst2-cluster-nav-display.txt ]; then
      cp $card/mst2-cluster-nav-display.txt $MCN/display
      echo "Cluster geometry: $(cat $MCN/display) ($NEXT)"
    else
      echo "Put mst2-cluster-nav-display.txt on the card, e.g. 244 91 377 56 257 250"
    fi
    ;;
  display-reset) rm -f $MCN/display; echo "Cluster geometry: default (244 91 377 56 257 250)" ;;
  zoom-off) rm -f $MCN/zoom; echo "CarPlay cluster map zoom-out off ($NEXT)" ;;
  zoom1250|zoom1500) echo ${1#zoom} > $MCN/zoom; echo "CarPlay cluster map zoom-out x${1#zoom} / 1000 ($NEXT)" ;;
  status) ;;
  diag)
    card=$(mcn_card) || { echo "Toolbox SD card not found."; exit 1; }
    out=$card/mst2-cluster-nav-diag.txt
    {
      for c in "pfctl -s info" "pfctl -s rules" "pfctl -a port_rules -s rules" \
        "cat /tsd/var/networking/port_rules.conf" "ifconfig -a" "netstat -an" "ls -l /dev/shmem" \
        "cat /dev/shmem/mst2-cluster-nav.log" "cat /tsd/var/sal/carplay/iap2.cfg" \
        "cat /dev/shmem/mst2-cluster-nav-iap2.cfg" \
        "ls -l /dev/shmem/mst2-cluster-nav-rg-ready" \
        "ls -l $MCN $LIBDIR" "date -t" "grep LD_PRELOAD $CPU_CONF" \
        "ls -l $HMI_SH* /tsd/hmi/HMI/jar" "grep -n BOOTCLASSPATH $HMI_SH" "pidin" \
        "cat $MCN/log.old.1" "cat $MCN/log.old" "cat $MCN/log.1" "cat $MCN/log"; do
        echo "### $c"
        $c 2>&1
      done
      for f in sans-carplay sans-androidauto mode fps keyframe scene display kbps zoom enabled \
        trial off-reason history history.old hmi-busy hmi-strikes boot-up boot-loops \
        off-sal off-dm off-ipod \
        strikes-sal strikes-dm strikes-ipod busy-sal busy-dm busy-ipod; do
        [ -e $MCN/$f ] && echo "### $f: $(cat $MCN/$f)"
      done
      echo "### runHMI.sh block: $(mcn_installed && echo yes || echo no)"
      echo "### firmware files against $card/custom/mst2-cluster-nav/firmware.list"
      mcn_check_firmware $card/custom/mst2-cluster-nav/firmware.list 2>&1 &&
        echo "all as the mod was made and tested for"
      echo "### bundles.properties"
      cat $BUNDLES 2>&1
      echo "### DSI car interfaces in the HMI jars (park / assist / radar / distance / vehicle)"
      for j in /tsd/hmi/HMI/jar/*.jar; do
        [ -e "$j" ] || continue
        strings "$j" 2>/dev/null | grep -oE 'org/dsi/ifc/[A-Za-z0-9/_]+' |
          grep -iE 'park|pdc|pla|assist|radar|acc|umfeld|umgebung|distance|abstand|front|collision|vehicle|kombi|drive|travel|proximit'
      done 2>/dev/null | sort -u 2>/dev/null
      echo "### all DSI interfaces seen in the HMI jars"
      for j in /tsd/hmi/HMI/jar/*.jar; do
        [ -e "$j" ] || continue
        strings "$j" 2>/dev/null | grep -oE 'org/dsi/ifc/[A-Za-z0-9/_]+'
      done 2>/dev/null | sort -u 2>/dev/null
      echo "### persistence / datapool listing"
      ls -l /tsd/etc/persistence 2>&1
      ls -l /tsd/var/datapool 2>&1
    } > $out
    cp /dev/shmem/iap2_carplay.log $card/mst2-cluster-nav-iap2.log 2>/dev/null
    echo "Saved $out"
    ;;
  *) echo "unknown setting $1"; exit 1 ;;
esac
if [ -e $MCN/enabled ]; then
  echo "STATE: ENABLED PERMANENTLY (loads on every boot)"
elif [ -e /dev/shmem/mst2-cluster-nav-trial ] || { [ -e /dev/shmem/mst2-cluster-nav-on ] &&
    [ ! -e $MCN/trial ]; }; then
  echo "STATE: TRIAL BOOT RUNNING NOW - after the next reboot the mod is OFF."
  echo "       All good? -> press 'ENABLE PERMANENTLY' now."
elif [ -e $MCN/trial ]; then
  echo "STATE: TRIAL BOOT ARMED - the NEXT boot loads the mod ONCE."
else
  echo "STATE: OFF (not loaded at boot). 'Arm another trial boot' or 'ENABLE PERMANENTLY'."
fi
echo "HMI $(mcn_hmi_version); registered: $(mcn_installed && echo yes || echo no)"
[ -e $MCN/off-reason ] && echo "turned itself off: $(cat $MCN/off-reason)"
for c in sal dm ipod; do
  [ -e $MCN/off-$c ] && echo "$c hooks off after repeated crashes (Install turns them on again)"
done
[ -e $MCN/hmi-busy ] && echo "HMI with the mod not settled yet (or went down before settling)"
[ -s $MCN/hmi-strikes ] && echo "HMI starts that did not settle: $(cat $MCN/hmi-strikes) (3 in a row turn the mod off)"
if [ -s $MCN/history ]; then
  echo "recent events (seconds since 1970):"
  awk '{ l[NR] = $0 } END { for (i = NR > 4 ? NR - 4 : 1; i <= NR; i++) print "  " l[i] }' \
    < $MCN/history
fi
echo "permanent: $([ -e $MCN/enabled ] && echo yes || echo no);" \
  "trial armed: $([ -e $MCN/trial ] && echo yes || echo no);" \
  "mode: $(sed 's/^map$/auto/' $MCN/mode 2>/dev/null); fps: $(cat $MCN/fps 2>/dev/null || echo 25);" \
  "key frame: $([ -e $MCN/keyframe ] && echo "every $(cat $MCN/keyframe) s" || echo "when needed");" \
  "scene: $([ -e $MCN/scene ] && echo map+card || echo map);" \
  "geometry: $(cat $MCN/display 2>/dev/null || echo default);" \
  "kbps: $(cat $MCN/kbps 2>/dev/null || echo default); zoom: $(cat $MCN/zoom 2>/dev/null || echo off)"
