#!/bin/ksh
SCR=/tsd/etc/persistence/esd/scripts
GEM=${SCR%/scripts}
DATA=/tsd/var/mst2-cluster-nav
SET=$SCR/mcn_set.sh
HMI=/tsd/hmi/runHMI.sh

titre() {
  echo "----------------------------------------------"
  echo "  RQL // $*"
  echo "----------------------------------------------"
}

ok_installe() { [ -e $DATA/mst2-cluster-nav.jar ] && [ -x $SET ]; }

pas_installe() { echo "Rien d'installe. Fais d'abord '2. Installer en essai'."; }

coche() {
  case $1 in
    comptetours) [ -e $DATA/revbar -a ! -e $DATA/revbar-nobar ] ;;
    infos) [ -e $DATA/revbar -a ! -e $DATA/revbar-noinfo ] ;;
    image) [ ! -e $DATA/image-legere ] ;;
    carte) [ "$(cat $DATA/mode 2>/dev/null)" != arrows ] ;;
    fluidite) [ "$(cat $DATA/fps 2>/dev/null)" != 20 ] ;;
    zoom) [ -s $DATA/zoom ] ;;
    *) false ;;
  esac
}

ligne() { coche $1 && echo "[X] $2" || echo "[ ] $2"; }

couleur() {
  set -A noms rouge bleu blanc orange violet vert cyan
  _cl=$(cat $DATA/revbar-color 2>/dev/null)
  case "$_cl" in [0-6]) echo ${noms[$_cl]} ;; *) echo rouge ;; esac
}

liste_options() {
  ligne comptetours "Compte-tours en haut du cockpit"
  ligne infos "Infos moteur a gauche (huiles, eau, couple, turbo, batterie)"
  ligne image "Image nette (decoche si le bas de la carte se coupe)"
  ligne carte "Carte du telephone (sinon fleches d'origine)"
  ligne fluidite "Fluidite maxi, 25 images/s (sinon 20)"
  ligne zoom "Zoom arriere x1,25 (plus de carte, moins fluide)"
  echo "    Couleur : $(couleur)"
}

change() {
  ok_installe || { pas_installe; return 1; }
  case $1 in
    comptetours|infos)
      [ -e $DATA/revbar ] || touch $DATA/revbar-nobar $DATA/revbar-noinfo
      [ $1 = comptetours ] && _f=$DATA/revbar-nobar || _f=$DATA/revbar-noinfo
      [ -e $_f ] && rm -f $_f || touch $_f
      if [ -e $DATA/revbar-nobar -a -e $DATA/revbar-noinfo ]; then rm -f $DATA/revbar
      else [ -e $DATA/revbar ] || echo 7000 > $DATA/revbar
      fi ;;
    image) coche image && touch $DATA/image-legere || rm -f $DATA/image-legere ;;
    carte) coche carte && echo arrows > $DATA/mode || echo auto > $DATA/mode ;;
    fluidite) coche fluidite && echo 20 > $DATA/fps || echo 25 > $DATA/fps ;;
    zoom) coche zoom && rm -f $DATA/zoom || echo 1250 > $DATA/zoom ;;
    couleur)
      _cl=$(cat $DATA/revbar-color 2>/dev/null)
      case "$_cl" in [0-5]) _cl=$((_cl + 1)) ;; 6) _cl=0 ;; *) _cl=1 ;; esac
      echo $_cl > $DATA/revbar-color ;;
  esac
  sync
  echo "Options (au prochain demarrage) :"
  echo
  liste_options
}

etat() {
  ok_installe || { pas_installe; return; }
  echo "Options :"
  liste_options
  echo
  [ -e /dev/shmem/mst2-cluster-nav-on ] && _m="EN MARCHE" || _m="arrete"
  echo "En ce moment   : $_m"
  if [ -e $DATA/enabled ]; then echo "Au demarrage   : en definitif, a chaque demarrage"
  elif [ -e $DATA/trial ]; then echo "Au demarrage   : essai au prochain demarrage seulement"
  elif [ -e /dev/shmem/mst2-cluster-nav-on ]; then
    echo "Au demarrage   : ESSAI en cours -> si tout marche : '3. Mettre en definitif'"
  else echo "Au demarrage   : DESACTIVE ('2. Installer en essai' pour recommencer)"
  fi
  [ -s $DATA/off-reason ] && echo "Coupe par la securite : $(cat $DATA/off-reason)"
  if [ -s $DATA/history ]; then
    echo "Derniers evenements :"
    tail -5 $DATA/history | sed 's/^/  /'
  fi
  if [ -s /dev/shmem/mst2-cluster-nav-info ]; then
    read _n _e _h _r _b _g _c _t < /dev/shmem/mst2-cluster-nav-info
    echo "Recu de la voiture : eau $_e, huile $_h, boite $_g, couple $_c, turbo $_t, batt $_b"
    echo "  (-999 = la voiture ne l'envoie pas)"
  fi
}

regle() {
  ok_installe || { pas_installe; return 1; }
  $SET "$1" > /dev/null 2>&1
  etat
}

ou_carte() {
  for v in /media/mp00?; do [ -e $v/custom/greenmenu/0-rql-menu.esd ] && { echo $v; return 0; }; done
  for v in /media/mp00?; do [ -d $v ] && { echo $v; return 0; }; done
  return 1
}
