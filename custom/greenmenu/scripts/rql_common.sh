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

telephones() {
  if [ -e $DATA/sans-androidauto ]; then echo carplay
  elif [ -e $DATA/sans-carplay ]; then echo android
  else echo deux
  fi
}
telephones_nom() {
  case $(telephones) in
    carplay) echo "CarPlay seulement (iPhone)" ;;
    android) echo "Android Auto seulement" ;;
    *) echo "les deux (CarPlay et Android Auto)" ;;
  esac
}
choisir_telephones() {
  rm -f $DATA/sans-carplay $DATA/sans-androidauto
  case $1 in
    carplay) touch $DATA/sans-androidauto ;;
    android) touch $DATA/sans-carplay ;;
  esac
}

coche() {
  case $1 in
    comptetours) [ -e $DATA/revbar -a ! -e $DATA/revbar-nobar ] ;;
    infos) [ -e $DATA/revbar -a ! -e $DATA/revbar-noinfo ] ;;
    musique) [ -e $DATA/revbar -a ! -e $DATA/revbar-nomusic ] ;;
    sport) [ -e $DATA/revbar -a -e $DATA/revbar-sport ] ;;
    trajet) [ -e $DATA/revbar -a ! -e $DATA/revbar-notrajet ] ;;
    fleches) [ -e $DATA/revbar -a ! -e $DATA/revbar-nofleches ] ;;
    zonerouge) [ ! -e $DATA/revbar-nowarm ] ;;
    image) [ ! -e $DATA/image-legere ] ;;
    resume) [ -e $DATA/revbar -a ! -e $DATA/revbar-nostats ] ;;
    records) [ ! -e $DATA/revbar-norecords ] ;;
    boite) [ ! -e $DATA/revbar-noboite ] ;;
    turbo) [ ! -e $DATA/revbar-noturbo ] ;;
    carte) [ "$(cat $DATA/mode 2>/dev/null)" != arrows ] ;;
    fluidite) [ "$(cat $DATA/fps 2>/dev/null)" != 20 ] ;;
    zoom) [ -s $DATA/zoom ] ;;
    accueil) [ -s $DATA/accueil.h264 -a ! -e $DATA/accueil-non ] ;;
    *) false ;;
  esac
}

ligne() { coche $1 && echo "[X] $2" || echo "[ ] $2"; }
boite_seuil() { _b=$(cat $DATA/boite-seuil 2>/dev/null); case "$_b" in 90|95|100|105|110) echo $_b ;; *) echo 95 ;; esac; }
boite_delai() { _b=$(cat $DATA/boite-delai 2>/dev/null); case "$_b" in 10|20|30|60) echo $_b ;; *) echo 20 ;; esac; }
couleur() {
  set -A noms rouge bleu blanc orange violet vert cyan
  _cl=$(cat $DATA/revbar-color 2>/dev/null)
  case "$_cl" in [0-6]) echo ${noms[$_cl]} ;; *) echo rouge ;; esac
}

liste_options() {
  echo "    Telephones : $(telephones_nom)"
  ligne comptetours "Compte-tours en haut du cockpit"
  ligne infos "Infos moteur a gauche (huiles, eau, couple, turbo, batterie)"
  ligne musique "Musique a droite (pochette, titre, artiste)"
  ligne trajet "Trajet en bas (km, arrivee, temps restant, avec CarPlay)"
  ligne fleches "Fleches de direction a droite, par-dessus la musique (CarPlay)"
  ligne sport "Mode sport (puissance, chronos 0-100 / 100-200, G, temperatures)"
  ligne zonerouge "Zone rouge plus basse tant que l'huile est froide"
  ligne resume "Resume du trajet quand tu passes sur P"
  ligne records "Mes records a cote du resume (vitesse, 0 a 100, eco)"
  ligne boite "Alerte boite chaude a l'arret (DQ200)"
  echo "    Boite chaude : des $(boite_seuil) C, apres $(boite_delai) s arrete en D"
  ligne turbo "Turbo a refroidir avant de couper (compte a rebours sur P)"
  ligne image "Image nette (decoche si le bas de la carte se coupe)"
  ligne carte "Carte du telephone (sinon fleches d'origine)"
  ligne fluidite "Fluidite maxi, 25 images/s (sinon 20)"
  ligne zoom "Zoom arriere x1,25 (plus de carte, moins fluide)"
  ligne accueil "Accueil anime quand CarPlay demarre"
  echo "    Couleur : $(couleur)"
}

change() {
  ok_installe || { pas_installe; return 1; }
  case $1 in
    comptetours|infos|musique|resume)
      [ -e $DATA/revbar ] ||
        touch $DATA/revbar-nobar $DATA/revbar-noinfo $DATA/revbar-nomusic $DATA/revbar-nostats
      case $1 in
        comptetours) _f=$DATA/revbar-nobar ;;
        infos) _f=$DATA/revbar-noinfo ;;
        musique) _f=$DATA/revbar-nomusic ;;
        *) _f=$DATA/revbar-nostats ;;
      esac
      [ -e $_f ] && rm -f $_f || touch $_f
      if [ -e $DATA/revbar-nobar -a -e $DATA/revbar-noinfo -a -e $DATA/revbar-nomusic \
           -a -e $DATA/revbar-nostats ]; then
        rm -f $DATA/revbar
      else [ -e $DATA/revbar ] || echo 7000 > $DATA/revbar
      fi ;;
    sport)
      if coche sport; then rm -f $DATA/revbar-sport
      else touch $DATA/revbar-sport; [ -e $DATA/revbar ] || echo 7000 > $DATA/revbar
      fi ;;
    trajet|fleches)
      if coche $1; then touch $DATA/revbar-no$1
      else rm -f $DATA/revbar-no$1; [ -e $DATA/revbar ] || echo 7000 > $DATA/revbar
      fi ;;
    telephones)
      case $(telephones) in carplay) choisir_telephones android ;; android) choisir_telephones deux ;;
        *) choisir_telephones carplay ;; esac ;;
    zonerouge) coche zonerouge && touch $DATA/revbar-nowarm || rm -f $DATA/revbar-nowarm ;;
    records) coche records && touch $DATA/revbar-norecords || rm -f $DATA/revbar-norecords ;;
    boite) coche boite && touch $DATA/revbar-noboite || rm -f $DATA/revbar-noboite ;;
    turbo) coche turbo && touch $DATA/revbar-noturbo || rm -f $DATA/revbar-noturbo ;;
    boiteseuil)
      case $(boite_seuil) in 90) _b=95 ;; 95) _b=100 ;; 100) _b=105 ;; 105) _b=110 ;; *) _b=90 ;; esac
      echo $_b > $DATA/boite-seuil ;;
    boitedelai)
      case $(boite_delai) in 10) _b=20 ;; 20) _b=30 ;; 30) _b=60 ;; *) _b=10 ;; esac
      echo $_b > $DATA/boite-delai ;;
    image) coche image && touch $DATA/image-legere || rm -f $DATA/image-legere ;;
    carte) coche carte && echo arrows > $DATA/mode || echo auto > $DATA/mode ;;
    fluidite) coche fluidite && echo 20 > $DATA/fps || echo 25 > $DATA/fps ;;
    accueil) coche accueil && touch $DATA/accueil-non || rm -f $DATA/accueil-non ;;
    zoom) coche zoom && rm -f $DATA/zoom || echo 1250 > $DATA/zoom ;;
    couleur)
      _cl=$(cat $DATA/revbar-color 2>/dev/null)
      case "$_cl" in [0-5]) _cl=$((_cl + 1)) ;; 6) _cl=0 ;; *) _cl=1 ;; esac
      echo $_cl > $DATA/revbar-color ;;
  esac
  sync
  case $1 in
    telephones)
      echo "Cockpit RQL pour : $(telephones_nom)"
      echo "Enregistre. Redemarre l'autoradio pour que ce soit pris en compte." ;;
    carte|fluidite|zoom|image|accueil)
      echo "Enregistre. S'applique au prochain branchement du telephone"
      echo "(debranche / rebranche), pas besoin de redemarrer l'autoradio." ;;
    *)
      echo "Enregistre et actif tout de suite (1 a 2 secondes), sans redemarrer."
      echo "(si tout etait decoche avant : rebranche le telephone une fois)" ;;
  esac
  echo "Garde en memoire a chaque demarrage."
  echo
  echo "Options :"
  echo
  liste_options
}

profil() {
  ok_installe || { pas_installe; return 1; }
  [ -e $DATA/revbar ] || echo 7000 > $DATA/revbar
  rm -f $DATA/revbar-nobar $DATA/revbar-noinfo $DATA/revbar-nomusic $DATA/revbar-nostats \
        $DATA/revbar-sport $DATA/revbar-nowarm $DATA/revbar-norecords \
        $DATA/revbar-noboite $DATA/revbar-noturbo $DATA/revbar-notrajet \
        $DATA/revbar-nofleches
  case $1 in
    quotidien)
      _t="Quotidien : compte-tours, infos moteur, musique, resume, records, alertes" ;;
    run)
      touch $DATA/revbar-sport $DATA/revbar-noinfo $DATA/revbar-nomusic
      _t="Run : compte-tours, mode sport (puissance, chronos, courbe), resume, records, alertes" ;;
    minimal)
      touch $DATA/revbar-nobar $DATA/revbar-noinfo $DATA/revbar-nomusic $DATA/revbar-nostats \
            $DATA/revbar-norecords $DATA/revbar-notrajet $DATA/revbar-nofleches
      _t="Minimal : juste la carte (les alertes boite et turbo restent, par securite)" ;;
  esac
  echo $1 > $DATA/profil
  sync
  echo "Profil $_t"
  echo "Actif tout de suite (1 a 2 secondes), sans redemarrer. Garde en memoire."
  echo "Tu peux ensuite cocher / decocher chaque option a la main."
  echo
  echo "Options :"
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
