#!/bin/ksh
# Mise a jour depuis la carte $1 : lance par rql_mise_a_jour.sh, jamais depuis le menu.
C=$1
M=$C/custom/greenmenu
SRC=$C/custom/mst2-cluster-nav
SCR=/tsd/etc/persistence/esd/scripts
GEM=${SCR%/scripts}
T=/dev/shmem/rql-maj.txt

refus() {
  rm -f $T
  echo
  echo "MISE A JOUR REFUSEE. Rien n'a ete modifie : ta version actuelle continue."
  exit 1
}

if [ ! -s $M/scripts/mcn_common.sh ]; then
  echo "La carte est incomplete : formate-la et decompresse le paquet a nouveau."
  refus
fi
. $M/scripts/mcn_common.sh

if [ "$(mcn_card)" != "$C" ]; then
  echo "Il y a deux cartes avec RQL : retire l'ancienne et recommence."
  refus
fi
vieille=$(sed -n 's/.* gem: installed //p' $MCN/history 2>/dev/null | tail -1)
echo "Version installee : ${vieille:-aucune ou inconnue}"
echo "Version sur la carte : $(sed -n '1s/^# //p' $SRC/MANIFEST)"
echo

echo "1. Controle de la carte (patiente quelques secondes)"
bon=1
[ -s $SRC/menu.sums ] || bon=0
grep -q '^menu\.sums ' $SRC/MANIFEST || bon=0
mcn_verify_card $SRC > $T 2>&1 || bon=0
if [ $bon = 1 ]; then
  while read f s; do
    case "$f" in ''|'#'*) continue ;; esac
    if [ ! -s $M/$f ] || [ "$(mcn_sum $M/$f)" != "$s" ]; then
      echo "$f" >> $T
      bon=0
    fi
  done < $SRC/menu.sums
fi
if [ $bon != 1 ]; then
  sed 's/^/   /' < $T
  echo "   Carte incomplete ou abimee : formate-la et decompresse le paquet a nouveau."
  refus
fi
echo "   OK"

echo "2. Controle de l'autoradio (patiente quelques secondes)"
if ! mcn_check_version > $T 2>&1 || ! mcn_check_unit $SRC/preload.list > $T 2>&1 ||
    ! mcn_check_firmware $SRC/firmware.list > $T 2>&1; then
  echo "   PAS COMPATIBLE avec cette version (details : '1. Verifier la compatibilite')."
  refus
fi
if mcn_navignore_lines > /dev/null 2>&1; then
  echo "   'dual navigation' est active. Desactive-le d'abord : Customization -> Navigation"
  echo "   -> Disable dual navigation, redemarre, puis recommence."
  refus
fi
echo "   OK"

# Ce qui est installe est-il deja, octet pour octet, celui de la carte ?
bloc() { sed -n '/^# >>> mst2-cluster-nav/,/^# <<< mst2-cluster-nav/p' "$1"; }
pareil() {
  mcn_installed || return 1
  cmp -s $SRC/mst2-cluster-nav.jar $MCN/mst2-cluster-nav.jar || return 1
  if [ -s $SRC/accueil.h264 ]; then
    cmp -s $SRC/accueil.h264 $MCN/accueil.h264 || return 1
  fi
  for lib in $(awk '!/^#/ && NF == 2 { print $2 }' < $SRC/preload.list); do
    cmp -s $SRC/$lib $LIBDIR/$lib && grep -q "$LIBDIR/$lib" $CPU_CONF || return 1
  done
  bloc $HMI_SH > $T && cmp -s $T $SRC/runHMI.block || return 1
  bloc $BUNDLES > $T && cmp -s $T $SRC/bundles.block
}

echo "3. Menu RQL"
change=0
while read f s; do
  case "$f" in ''|'#'*) continue ;; esac
  cmp -s $M/$f $GEM/$f || change=1
done < $SRC/menu.sums
if [ $change = 0 ]; then
  echo "   deja a jour"
else
  . $SCR/util_mount.sh > /dev/null 2>&1
  bon=1
  # tout est copie et relu a cote avant de remplacer quoi que ce soit
  while read f s; do
    case "$f" in ''|'#'*) continue ;; esac
    [ $bon = 1 ] || continue
    cp $M/$f $GEM/$f.new && cmp -s $M/$f $GEM/$f.new && chmod 777 $GEM/$f.new || bon=0
  done < $SRC/menu.sums
  while read f s; do
    case "$f" in ''|'#'*) continue ;; esac
    if [ $bon = 1 ]; then
      mv -f $GEM/$f.new $GEM/$f
    else
      rm -f $GEM/$f.new
    fi
  done < $SRC/menu.sums
  if [ $bon = 1 ]; then
    for p in $SCR/rql_*.sh $SCR/mcn_*.sh; do
      grep -q "^scripts/${p##*/} " $SRC/menu.sums || rm -f $p
    done
  fi
  sync
  . $SCR/util_mount_ro.sh > /dev/null 2>&1
  if [ $bon != 1 ]; then
    echo "   copie impossible (memoire de l'autoradio pleine ?)"
    refus
  fi
  echo "   mis a jour"
fi

echo "4. Cockpit RQL"
if pareil && [ -e $MCN/enabled ]; then
  rm -f $T
  echo "   deja a jour, toujours en definitif"
  echo
  if [ $change = 0 ]; then
    echo "TU ES DEJA A JOUR : rien a faire."
  else
    echo "MISE A JOUR FINIE : seul le menu changeait."
    echo "Ferme et rouvre le Green Menu. Pas besoin de redemarrer ni de remettre en definitif."
  fi
  exit 0
fi
if pareil && [ -e /dev/shmem/mst2-cluster-nav-on ] && [ ! -e $MCN/trial ]; then
  rm -f $T
  echo "   deja a jour, essai en cours"
  echo
  echo "Si tout marche, il reste juste '3. Mettre en definitif'."
  exit 0
fi
rm -f $T
if ! ksh $SCR/rql_tout_installer.sh > $T 2>&1; then
  tail -10 $T
  rm -f $T
  echo
  echo "Le menu est a jour, mais PAS le cockpit RQL (raison au-dessus)."
  exit 1
fi
rm -f $T
echo "   installe en essai, tes options et tes records sont gardes"
if [ -e $MCN/sans-androidauto ]; then echo "   telephones : CarPlay seulement"
elif [ -e $MCN/sans-carplay ]; then echo "   telephones : Android Auto seulement"
else echo "   telephones : CarPlay et Android Auto"
fi
echo "   (pour changer : 'Telephones : choix suivant', dans les options du menu)"
echo
echo "MISE A JOUR INSTALLEE EN ESSAI. Il reste :"
echo " 1. 'Redemarrer l'autoradio' (juste sous Mise a jour) ;"
echo " 2. branche le telephone et verifie que tout marche ;"
echo " 3. attends 1 minute, puis '3. Mettre en definitif'."
echo "Si quelque chose ne va pas, redemarre encore : l'autoradio revient d'origine."
exit 0
# fin rql_maj
