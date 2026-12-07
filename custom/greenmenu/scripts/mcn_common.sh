#!/bin/ksh

MCN=/tsd/var/mst2-cluster-nav
LIBDIR=/tsd/lib/mst2-cluster-nav
HMI_SH=/tsd/hmi/runHMI.sh
BUNDLES=/tsd/hmi/HMI/config/bundles.properties
CPU_CONF=/tsd/etc/system/cpu.conf
BUNDLE_ID=58
MCN_TMP=/dev/shmem
HMI_VERSIONS="H29.319.120 H29.319.93"

mcn_card() {
  for f in MANIFEST .; do
    for v in /media/mp00?; do
      if [ -e $v/custom/mst2-cluster-nav/$f ]; then
        echo $v
        return 0
      fi
    done
  done
  return 1
}

mcn_history() {
  echo "$(/bin/date -t) gem: $*" >> $MCN/history
}

mcn_hmi_version() {
  sed -n 's/^VERSION=//p' $HMI_SH | head -1
}

mcn_check_version() {
  v=$(mcn_hmi_version)
  for ok in $HMI_VERSIONS; do
    [ "$v" = "$ok" ] && return 0
  done
  if [ -e $MCN/force-version ]; then
    echo "HMI $v is not verified; continuing because $MCN/force-version exists."
    return 0
  fi
  echo "Aborted: HMI version $v is not verified for this mod (verified: $HMI_VERSIONS)."
  return 1
}

mcn_check_unit() {
  if [ ! -x /tsd/bin/sal/tsd.mibstd2.sal.main ]; then
    echo "Aborted: this unit has no /tsd/bin/sal/tsd.mibstd2.sal.main. The mod needs the navigation"
    echo "build of MIB2 Standard (e.g. Amundsen); radio units (Bolero) are not supported."
    return 1
  fi
  for svc in $(awk '!/^#/ && NF == 2 && $1 !~ /:/ { print $1 }' < "$1"); do
    if ! grep -q "^service $svc\$" $CPU_CONF; then
      echo "Aborted: $CPU_CONF has no service $svc; this unit is not supported."
      return 1
    fi
  done
  if grep -q "$(print -n '\r')" $CPU_CONF ||
      grep 'LD_PRELOAD' $CPU_CONF | grep -v '^   envar LD_PRELOAD [^ 	]*$' > /dev/null; then
    echo "Aborted: $CPU_CONF is not as the firmware has it (line ends or LD_PRELOAD lines were"
    echo "edited by another tool); nothing was changed."
    return 1
  fi
  return 0
}

NAVIGNORE_JAR=/tsd/hmi/HMI/jar/NavActiveIgnore.jar
mcn_navignore_lines() {
  [ -e $NAVIGNORE_JAR ] || return 1
  mcn_strip_block $HMI_SH | grep -v '^[ 	]*#' | grep 'NavActiveIgnore.jar'
}

HMI_BAK=$HMI_SH.bak
mcn_bak_with_block() {
  [ -e $HMI_BAK ] || return 0
  mcn_rewrite $HMI_BAK mcn_strip_block mcn_hmi_with_block "$1" $HMI_BAK &&
    grep -q '^# >>> mst2-cluster-nav' $HMI_BAK && return 0
  echo "$HMI_BAK (the dual navigation patch's copy of runHMI.sh, put back when it is"
  echo "disabled) could not take the mod's block."
  return 1
}

mcn_traces() {
  grep -q 'mst2-cluster-nav' $HMI_SH $BUNDLES $CPU_CONF && return 0
  [ -e $HMI_BAK ] && grep -q 'mst2-cluster-nav' $HMI_BAK
}

mcn_installed() {
  grep -q '>>> mst2-cluster-nav' $HMI_SH
}

mcn_mount_rw() {
  . /tsd/etc/persistence/esd/scripts/util_mount.sh
}

mcn_mount_ro() {
  sync
  . /tsd/etc/persistence/esd/scripts/util_mount_ro.sh
}

mcn_preload_conf() {
  awk -v list="$1" -v dir="$LIBDIR" '
    BEGIN { while ((getline l < list) > 0) if (l !~ /^#/ && split(l, f) == 2) lib[f[1]] = dir "/" f[2] }
    function flush() { if (svc != "" && (svc in lib) && !done) print "   envar LD_PRELOAD " lib[svc] }
    /^service / { flush(); svc = $2; done = 0; print; next }
    (svc in lib) && $1 == "envar" && $2 == "LD_PRELOAD" && !done { print $0 ":" lib[svc]; done = 1; next }
    { print }
    END { flush() }' < ${2:-$CPU_CONF}
}

mcn_unpreload_conf() {
  sed -e '\#^   envar LD_PRELOAD /tsd/[a-z]*/mst2-cluster-nav/[^:]*$#d' \
      -e 's#:/tsd/[a-z]*/mst2-cluster-nav/[^: ]*##g' "${1:-$CPU_CONF}"
}

mcn_sum() {
  gzip -c "$1" | tail -c 8 | od -A n -t x1 | awk '{ for (i = 1; i <= NF; i++) s = s $i } END { print s }'
}

mcn_arm_so() {
  case $(od -A n -t x1 -N 20 "$1" | awk '{ for (i = 1; i <= NF; i++) s = s $i } END { print s }') in
    7f454c460101????????????????????03002800) return 0 ;;
  esac
  return 1
}

mcn_verify_card() {
  if [ ! -s "$1/MANIFEST" ]; then
    echo "$1/MANIFEST is missing. The folder holds:"
    ls "$1"
    if [ ! -e "$1/libmcn_sal.so" ]; then
      echo "No libraries either: this is the source code, not the package."
      echo "Download mst2-cluster-nav-<version>.zip from the release's"
      echo "Assets (not 'Source code') and unzip it onto the card."
    else
      echo "Copy the whole package to the card again."
    fi
    return 1
  fi
  bad=0
  while read f sum; do
    case "$f" in ''|'#'*) continue ;; esac
    if [ ! -s "$1/$f" ]; then
      echo "$f is missing or empty on the card."
      bad=1
    elif [ "$(mcn_sum "$1/$f")" != "$sum" ]; then
      echo "$f on the card is damaged (check value differs from MANIFEST)."
      bad=1
    fi
  done < "$1/MANIFEST"
  for lib in $(awk '!/^#/ && NF == 2 { print $2 }' < "$1/preload.list"); do
    if ! grep -q "^$lib " "$1/MANIFEST"; then
      echo "$lib is not in MANIFEST."
      bad=1
    elif [ -s "$1/$lib" ] && ! mcn_arm_so "$1/$lib"; then
      echo "$lib is not an ARM shared library."
      bad=1
    fi
  done
  return $bad
}

mcn_check_firmware() {
  if [ ! -s "$1" ]; then
    echo "$1 is missing."
    return 1
  fi
  bad=0
  while read f sums; do
    case "$f" in ''|'#'*) continue ;; esac
    if [ ! -f "$f" ]; then
      echo "$f is not on this unit."
      bad=1
    else
      have=$(mcn_sum "$f")
      case " $sums " in
        *" $have "*) [ -n "$have" ] || { echo "$f could not be read."; bad=1; } ;;
        *) echo "$f is another build."; bad=1 ;;
      esac
    fi
  done < "$1"
  return $bad
}

mcn_backup() {
  cp -p $2 $MCN/backup/$1.new && $3 $2 > $MCN/backup/$1.new && [ -s $MCN/backup/$1.new ] &&
    mv -f $MCN/backup/$1.new $MCN/backup/$1
  rc=$?
  rm -f $MCN/backup/$1.new
  return $rc
}

mcn_backup_card() {
  mkdir -p $1 || return 1
  for f in runHMI.sh bundles.properties cpu.conf; do
    [ -s $MCN/backup/$f ] && cp -p $MCN/backup/$f $1/ && cmp -s $MCN/backup/$f $1/$f || return 1
  done
  return 0
}

mcn_put() {
  cp $1 $2.new && cmp -s $1 $2.new && chmod $3 $2.new
}

mcn_put_commit() {
  mv -f $1.new $1
}

mcn_strip_block() {
  sed '/^# >>> mst2-cluster-nav/,/^# <<< mst2-cluster-nav/d' "$1"
}

mcn_bundles_remove() {
  mcn_strip_block "${1:-$BUNDLES}" | sed \
    -e 's/^\(Bundle\.Startup\.Lateload = \)'$BUNDLE_ID',/\1/' \
    -e 's/^\(Bundle\.Startup\.Lateload = .*\),'$BUNDLE_ID',/\1,/' \
    -e 's/^\(Bundle\.Startup\.Lateload = .*\),'$BUNDLE_ID'$/\1/'
}

mcn_hmi_with_block() {
  mcn_strip_block ${2:-$HMI_SH} | sed '/^BOOTCLASSPATH="\$IFSDIR\/tsd.mibstd2.hmi.v2.jxe:/r '"$1"
}

mcn_bundles_with_block() {
  mcn_bundles_remove | sed 's/^\(Bundle\.Startup\.Lateload = .*\)$/\1,'$BUNDLE_ID'/' && cat "$1"
}

mcn_conf_with_preload() {
  mcn_unpreload_conf > $MCN/cpu.conf.mcn && mcn_preload_conf "$1" $MCN/cpu.conf.mcn
  rc=$?
  rm -f $MCN/cpu.conf.mcn
  return $rc
}

mcn_rewrite() {
  f=$1
  strip=$2
  shift 2
  cp -p "$f" "$f.mcn" && "$@" > "$f.mcn" && [ -s "$f.mcn" ] &&
    $strip "$f" > $MCN_TMP/mcn-old && $strip "$f.mcn" > $MCN_TMP/mcn-new &&
    cmp -s $MCN_TMP/mcn-old $MCN_TMP/mcn-new && mv -f "$f.mcn" "$f"
  rc=$?
  rm -f "$f.mcn" $MCN_TMP/mcn-old $MCN_TMP/mcn-new
  [ $rc = 0 ] || echo "$f: not changed (the new content would not keep the stock lines intact)."
  return $rc
}

mcn_remove_all() {
  all=0
  mcn_rewrite $HMI_SH mcn_strip_block mcn_strip_block $HMI_SH || all=1
  if [ -e $HMI_BAK ]; then
    mcn_rewrite $HMI_BAK mcn_strip_block mcn_strip_block $HMI_BAK || all=1
  fi
  mcn_rewrite $BUNDLES mcn_bundles_remove mcn_bundles_remove || all=1
  mcn_rewrite $CPU_CONF mcn_unpreload_conf mcn_unpreload_conf || all=1
  return $all
}
