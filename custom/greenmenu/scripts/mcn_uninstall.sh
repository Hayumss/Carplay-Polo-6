#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/mcn_common.sh

echo "mst2-cluster-nav: uninstall"
mcn_mount_rw
mcn_remove_all
grep -q 'mst2-cluster-nav/' $CPU_CONF || rm -rf $LIBDIR
mcn_mount_ro
if mcn_traces; then
  echo "Not every trace could be removed; the stock copies stay in $MCN/backup."
  exit 1
fi
rm -rf $MCN
echo "Removed. Reboot the unit."
