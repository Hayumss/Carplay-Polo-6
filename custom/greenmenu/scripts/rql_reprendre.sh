#!/bin/sh
# Reprend les réglages et les records d'une version 1.7 dans les deux fichiers de RQL.
#   rql_reprendre.sh [ancien dossier] [nouveau dossier]
# L'ancien dossier n'est pas touché, et ce qui existe déjà dans le nouveau n'est pas écrasé.
# Seulement des commandes que l'autoradio a.
A=${1:-/tsd/var/mst2-cluster-nav}
N=${2:-/tsd/var/rql}
mkdir -p "$N" || exit 1

premier() { # premier mot de la première ligne d'un ancien fichier
  _m=
  [ -f "$A/$1" ] && read -r _m _reste < "$A/$1"
  echo "$_m"
}
nombre() { # cle, ancien fichier : seulement si c'est un nombre
  _n=$(premier "$2")
  case "$_n" in
    ""|*[!0-9]*) ;;
    *) echo "$1=$_n" ;;
  esac
}
non() { # cle, ancien fichier dont la présence voulait dire non
  [ -e "$A/$2" ] && echo "$1=non"
}

reglages() {
  if [ -e "$A/revbar" ]; then
    echo "cockpit=oui"
    tours= style= x= y= l= h=
    read -r tours style x y l h reste < "$A/revbar"
    case "$style" in
      [0-9]*) h=$l; l=$y; y=$x; x=$style; style= ;; # pas de lettre : la place suit
    esac
    case "$tours" in
      ""|*[!0-9]*) ;;
      *) echo "regime_max=$tours" ;;
    esac
    case "$style" in
      r) echo "style=r_line" ;;
      g) echo "style=golf_r" ;;
      c) echo "style=cadre" ;;
      a) echo "style=arc" ;;
      f) echo "style=fer_a_cheval" ;;
      l) echo "style=regle" ;;
      t) echo "style=languette" ;;
    esac
    if [ -n "$h" ]; then
      echo "place_x=$x"
      echo "place_y=$y"
      echo "place_largeur=$l"
      echo "place_hauteur=$h"
    fi
  fi
  if [ -e "$A/revbar-sport" ]; then
    if [ -e "$A/revbar-circuit" ]; then echo "affichage=circuit"; else echo "affichage=run"; fi
  fi
  non compte_tours revbar-nobar
  non infos revbar-noinfo
  non musique revbar-nomusic
  non resume revbar-nostats
  non fleches revbar-nofleches
  non zone_rouge_froide revbar-nowarm
  non records revbar-norecords
  non alerte_boite revbar-noboite
  non alerte_turbo revbar-noturbo
  non accueil accueil-non
  non image_nette image-legere
  nombre boite_seuil boite-seuil
  nombre boite_delai boite-delai
  nombre zoom zoom
  nombre images_par_seconde fps
  [ "$(premier mode)" = arrows ] && echo "carte=non"
  case "$(premier revbar-color)" in
    1) echo "couleur=bleu" ;;
    2) echo "couleur=blanc" ;;
    3) echo "couleur=orange" ;;
    4) echo "couleur=violet" ;;
    5) echo "couleur=vert" ;;
    6) echo "couleur=cyan" ;;
  esac
  if [ -e "$A/sans-carplay" ] && [ ! -e "$A/sans-androidauto" ]; then echo "telephones=android"
  else echo "telephones=carplay"
  fi
}

records() {
  if [ -f "$A/records" ]; then
    while read -r nom reste; do
      case "$nom" in
        vmax) echo "vitesse $reste" ;;
        t100) echo "0_100 $reste" ;;
        eco) echo "eco $reste" ;;
      esac
    done < "$A/records"
  fi
  if [ -f "$A/sport-best" ]; then
    while read -r nom reste; do
      case "$nom" in
        t0100) echo "run_0_100 $reste" ;;
        t80120) echo "run_80_120 $reste" ;;
        t100200) echo "run_100_200 $reste" ;;
        pkw10) echo "puissance $reste" ;;
      esac
    done < "$A/sport-best"
  fi
  if [ -f "$A/dyno-best" ]; then # 61 puissances puis 61 couples, sur une ligne
    read -r courbe < "$A/dyno-best"
    set -- $courbe
    if [ $# -eq 122 ]; then
      i=0 ligne=courbe_puissance
      for v in "$@"; do
        if [ $i -eq 61 ]; then
          echo "$ligne"
          ligne=courbe_couple
        fi
        ligne="$ligne $v"
        i=$((i + 1))
      done
      echo "$ligne"
    fi
  fi
}

poser() { # fichier, fonction qui l'écrit
  [ -e "$N/$1" ] && return
  $2 > "$N/$1.neuf"
  mv -f "$N/$1.neuf" "$N/$1"
}
poser reglages.txt reglages
poser records.txt records
[ -s "$N/records.txt" ] || rm -f "$N/records.txt"
[ -f "$N/reglages.txt" ]
