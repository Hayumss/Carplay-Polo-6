#!/bin/ksh
# Commun aux scripts du menu : les chemins, les contrôles, et la façon de changer les trois fichiers
# de l'autoradio. Seulement des commandes que l'autoradio a : ni tr, ni wc. Son awk plante sur un
# fichier absent : toujours lui donner son entrée avec <.
MENU=/tsd/etc/persistence/esd
SCRIPTS=$MENU/scripts
GARDE=/tsd/var/rql
LIBS=/tsd/lib/rql
MEM=/dev/shmem
LANCEMENT=/tsd/hmi/runHMI.sh
GREFFONS=/tsd/hmi/HMI/config/bundles.properties
SERVICES=/tsd/etc/system/cpu.conf
VERSIONS_HMI="H29.319.120 H29.319.93"

# les fichiers d'avant, qu'on retire
A_LIBS=/tsd/lib/mst2-cluster-nav
A_GARDE=/tsd/var/mst2-cluster-nav

LANGUE_PAQUET=fr # la langue de cette carte SD : fabriquer.py met en pour la carte anglaise
langue() { # celle des reglages, sinon celle de la carte
  _langue=$LANGUE_PAQUET
  [ -s $GARDE/reglages.txt ] && grep -q '^langue=fr$' < $GARDE/reglages.txt && _langue=fr
  [ -s $GARDE/reglages.txt ] && grep -q '^langue=en$' < $GARDE/reglages.txt && _langue=en
  return 0
}
dit() { if [ $_langue = en ]; then echo "$2"; else echo "$1"; fi; } # en francais, en anglais
langue

raison() { # pourquoi la securite a coupe, en anglais : lancement.sh l'ecrit en francais
  read _r < $GARDE/raison
  case "$_r" in
    "carte d'arret"*) _r="stop card" ;;
    "essai termine"*) _r="trial ended without 'Make permanent'" ;;
    *" manque ou est abime"*) _r="${_r%% manque*} is missing or damaged" ;;
    "l'interface est repartie"*) _r="the interface restarted by itself" ;;
    "l'interface n'a pas tenu"*) _r="the interface kept restarting" ;;
    "l'autoradio a redemarre"*) _r="the radio restarted several times in a row" ;;
    "le patch dual navigation"*) _r="the toolbox dual navigation patch is on" ;;
  esac
  echo "$_r"
}
titre() {
  echo "----------------------------------------------"
  echo "  RQL // $*"
  echo "----------------------------------------------"
}
noter() { echo "$(date -t) menu : $*" >> $GARDE/histoire; }
version_hmi() { sed -n 's/^VERSION=//p' < $LANCEMENT | head -1; }

ouvrir_systeme() { mount -t qnx6 -o remount,rw /dev/hd0t177 /; }
fermer_systeme() {
  sync
  mount -t qnx6 -o remount,ro /dev/hd0t177 /
}

somme() { # valeur de contrôle : la fin d'un gzip (CRC et taille), l'autoradio n'a ni cksum ni md5
  gzip -c "$1" 2>/dev/null | tail -c 8 | od -A n -t x1 |
    awk '{ for (i = 1; i <= NF; i++) s = s $i } END { print s }' 2>/dev/null
}

# ---- les trois fichiers de l'autoradio ----
# origine_x rend le fichier comme sans RQL (celui-ci ou d'avant), avec_x y met nos lignes. Tous
# lisent leur entrée. avec_x a besoin de PAQUET, le dossier custom/rql de la carte.

sans_blocs() {
  sed -e '/^# >>> RQL cockpit/,/^# <<< RQL cockpit/d' \
      -e '/^# >>> mst2-cluster-nav/,/^# <<< mst2-cluster-nav/d'
}
origine_lancement() { sans_blocs; }
origine_greffons() {
  sans_blocs | sed -e '/^Bundle\.Startup\.Lateload = /s/,58$//' \
    -e '/^Bundle\.Startup\.Lateload = /s/,58,/,/' -e 's/^\(Bundle\.Startup\.Lateload = \)58,/\1/'
}
origine_services() {
  sed -e '\#^   envar LD_PRELOAD /tsd/lib/rql/[^:]*$#d' -e 's#:/tsd/lib/rql/[^: ]*##g' \
      -e '\#^   envar LD_PRELOAD /tsd/[a-z]*/mst2-cluster-nav/[^:]*$#d' \
      -e 's#:/tsd/[a-z]*/mst2-cluster-nav/[^: ]*##g'
}
avec_lancement() { sed '/^BOOTCLASSPATH="\$IFSDIR\/tsd\.mibstd2\.hmi\.v2\.jxe:/r '$PAQUET/runhmi.txt; }
avec_greffons() {
  sed 's/^\(Bundle\.Startup\.Lateload = .*\)$/\1,58/' && cat $PAQUET/greffon.txt
}
avec_services() {
  awk '
    function finir() { if (lib != "") print "   envar LD_PRELOAD " lib; lib = "" }
    /^service / {
      finir()
      if ($2 == "iMX6.SAL") lib = "/tsd/lib/rql/librql_sal.so"
      if ($2 == "iMX6.DispMg") lib = "/tsd/lib/rql/librql_dm.so"
    }
    lib != "" && $1 == "envar" && $2 == "LD_PRELOAD" { $0 = $0 ":" lib; lib = "" }
    { print }
    END { finir() }' 2>/dev/null
}

blocs_entiers() { # chaque début de bloc a sa fin : sinon le retirer mangerait la suite
  [ "$(grep -c '^# >>> ' < $1)" = "$(grep -c '^# <<< ' < $1)" ]
}
# fichier, fonction origine, fonction avec (ou "cat" pour rendre l'origine). Le nouveau est écrit à
# côté, relu, puis mis en place d'un coup.
changer() {
  _bon=1
  blocs_entiers $1 && cp -p $1 $1.rql && $2 < $1 > $MEM/rql-avant && [ -s $MEM/rql-avant ] &&
    $3 < $MEM/rql-avant > $1.rql && $2 < $1.rql > $MEM/rql-apres &&
    cmp -s $MEM/rql-avant $MEM/rql-apres && mv -f $1.rql $1 || _bon=0
  rm -f $1.rql $MEM/rql-avant $MEM/rql-apres
  [ $_bon = 1 ] || dit "$1 : pas change (il n'est pas comme prevu)" "$1: not changed (not as expected)"
  [ $_bon = 1 ]
}
rendre_origine() { # retire RQL des trois fichiers, et de la copie que la toolbox a faite
  _tout=0
  changer $SERVICES origine_services cat || _tout=1
  changer $GREFFONS origine_greffons cat || _tout=1
  changer $LANCEMENT origine_lancement cat || _tout=1
  if [ -e $LANCEMENT.bak ] && ! grep -q '^# >>> ' < $LANCEMENT.bak; then :
  elif [ -e $LANCEMENT.bak ]; then changer $LANCEMENT.bak origine_lancement cat || _tout=1
  fi
  return $_tout
}
traces() { # reste-t-il une ligne de RQL ?
  for _f in $LANCEMENT $LANCEMENT.bak $GREFFONS $SERVICES; do
    [ -e $_f ] && grep -q -e '/tsd/lib/rql/' -e 'RQL cockpit' -e 'mst2-cluster-nav' < $_f && return 0
  done
  return 1
}
inscrit() { # nos lignes sont dans les trois
  grep -q '^# >>> RQL cockpit' < $LANCEMENT &&
    grep -q '^Bundle\.Activator\.58 = rql\.Depart' < $GREFFONS &&
    grep -q '^Bundle\.Startup\.Lateload = .*,58$' < $GREFFONS &&
    grep -q ':*/tsd/lib/rql/librql_sal\.so$' < $SERVICES &&
    grep -q ':*/tsd/lib/rql/librql_dm\.so$' < $SERVICES
}
installe() { # pendant l'essai, cpu.conf est déjà remis d'origine (lancement.sh)
  [ -s $LIBS/rql.jar ] && { inscrit || [ -e $MEM/rql-marche ]; }
}

retirer_ancienne() { # les fichiers d'avant ; leurs copies d'origine sont gardées
  [ -e $A_LIBS ] || [ -e $A_GARDE ] || return 0
  if [ -d $A_GARDE/backup ] && [ ! -e $GARDE/origine-1.7 ]; then
    cp -rp $A_GARDE/backup $GARDE/origine-1.7 || return 1
  fi
  ouvrir_systeme
  rm -rf $A_LIBS
  fermer_systeme
  rm -rf $A_GARDE
  noter "anciens fichiers retires"
}

# ---- les contrôles : disent ce qui ne va pas, et rendent 1 ----

controler_carte() { # carte
  _bon=0
  if [ ! -s $1/custom/rql/controle.txt ]; then
    dit "custom/rql/controle.txt manque sur la carte" "custom/rql/controle.txt is missing on the card"
    return 1
  fi
  while read _s _f; do
    case "$_s" in ""|"#"*) continue ;; esac
    if [ ! -s "$1/$_f" ]; then dit "$_f manque" "$_f is missing"; _bon=1
    elif [ "$(somme "$1/$_f")" != "$_s" ]; then dit "$_f est abime" "$_f is damaged"; _bon=1
    fi
  done < $1/custom/rql/controle.txt
  return $_bon
}
controler_type() {
  case " $VERSIONS_HMI " in
    *" $(version_hmi) "*) ;;
    *) dit "interface $(version_hmi) : pas prevue (prevues : $VERSIONS_HMI)" "interface $(version_hmi): not supported (supported: $VERSIONS_HMI)"; return 1 ;;
  esac
  if [ ! -x /tsd/bin/sal/tsd.mibstd2.sal.main ]; then
    dit "autoradio sans CarPlay ni navigation" "radio without CarPlay or navigation"
    return 1
  fi
  if grep -q "$(print -n '\r')" < $SERVICES ||
      grep 'LD_PRELOAD' < $SERVICES | grep -q -v '^   envar LD_PRELOAD [^ 	]*$'; then
    dit "cpu.conf a ete modifie par un autre outil" "cpu.conf was changed by another tool"
    return 1
  fi
  for _s in iMX6.SAL iMX6.DispMg; do
    grep -q "^service $_s\$" < $SERVICES || { dit "cpu.conf : pas de service $_s" "cpu.conf: no service $_s"; return 1; }
  done
  if ! blocs_entiers $LANCEMENT || ! blocs_entiers $GREFFONS ||
      [ $(grep -c '^BOOTCLASSPATH="\$IFSDIR/tsd\.mibstd2\.hmi\.v2\.jxe:' < $LANCEMENT) -ne 1 ] ||
      [ $(grep -c '^Bundle\.Startup\.Lateload = ' < $GREFFONS) -ne 1 ] ||
      sans_blocs < $GREFFONS | grep -q '^Bundle\.Name\.58 '; then
    dit "le lancement de l'interface a ete modifie par un autre outil" "the interface startup was changed by another tool"
    return 1
  fi
}
controler_systeme() { # systeme.txt : chemin, puis les valeurs acceptées
  _bon=0
  [ -s $1 ] || { dit "systeme.txt manque" "systeme.txt is missing"; return 1; }
  while read _f _v; do
    case "$_f" in ""|"#"*) continue ;; esac
    if [ ! -f $_f ]; then dit "$_f : absent" "$_f: missing"; _bon=1; continue; fi
    _s=$(somme $_f)
    case " $_v " in
      *" ${_s:-illisible} "*) ;;
      *) dit "$_f : version differente" "$_f: different version"; _bon=1 ;;
    esac
  done < $1
  return $_bon
}
navigation_double() { # le patch de la toolbox qui remplace des classes dont RQL a besoin
  [ -e /tsd/hmi/HMI/jar/NavActiveIgnore.jar ] &&
    sans_blocs < $LANCEMENT | grep -v '^[ 	]*#' | grep -q 'NavActiveIgnore.jar'
}
dire_navigation_double() {
  dit "Le patch 'dual navigation' de la toolbox est active. Desactive-le d'abord :" "The toolbox 'dual navigation' patch is on. Turn it off first:"
  dit "GreenMenu -> Customization -> Navigation -> Disable dual navigation," "GreenMenu -> Customization -> Navigation -> Disable dual navigation,"
  dit "redemarre l'autoradio, puis recommence." "restart the radio, then try again."
}

carte_rql() { # la carte SD qui a le paquet
  for _v in /media/mp00?; do
    [ -s $_v/custom/rql/controle.txt ] && { echo $_v; return 0; }
  done
  return 1
}
carte_sd() { # n'importe laquelle, celle du paquet d'abord
  carte_rql && return 0
  for _v in /media/mp00?; do [ -d $_v ] && { echo $_v; return 0; }; done
  return 1
}
