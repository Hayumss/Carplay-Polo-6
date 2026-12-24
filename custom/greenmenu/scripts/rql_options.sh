#!/bin/ksh
# Les options du menu : option <nom> (changer_option pour le menu tactile), profil <nom>, etat,
# records_zero.
# Une option change une clé de reglages.txt (liste : donnees/reglages.txt).
. /tsd/etc/persistence/esd/scripts/rql_commun.sh

# Le fichier est lu une fois, sans lancer de programme : cocher une case doit etre immediat.
lire_reglages() {
  r_cockpit=non r_affichage=route r_couleur=rouge r_boite_seuil=95 r_boite_delai=20
  r_telephones=carplay r_images_par_seconde=25 r_zoom=1000
  r_compte_tours=oui r_infos=oui r_musique=oui r_fleches=oui r_resume=oui r_records=oui
  r_alerte_boite=oui r_alerte_turbo=oui r_zone_rouge_froide=oui r_accueil=oui r_carte=oui
  r_image_nette=oui r_capteurs=non
  [ -s $GARDE/reglages.txt ] || return 0
  while read -r _l || [ -n "$_l" ]; do
    _k=${_l%%=*} _v=${_l#*=}
    case "$_k" in
      cockpit|affichage|couleur|boite_seuil|boite_delai|telephones|images_par_seconde|zoom|\
      compte_tours|infos|musique|fleches|resume|records|alerte_boite|alerte_turbo|\
      zone_rouge_froide|accueil|carte|image_nette|capteurs) ;;
      *) continue ;;
    esac
    case "$_v" in ""|*[!a-z0-9_]*) continue ;; esac
    eval "r_$_k=$_v"
  done < $GARDE/reglages.txt
  [ $r_telephones = deux ] && r_telephones=carplay
  return 0
}
regler() { RQL_DOSSIER=$GARDE ksh $SCRIPTS/rql_regler.sh "$@" && lire_reglages; }
suivant() { # cle, valeur d'ici, puis toutes les valeurs : enregistre celle d'apres, en rond
  _cle=$1 _ici=$2
  shift 2
  _apres=$1
  while [ $# -gt 1 ]; do
    [ "$1" = "$_ici" ] && { _apres=$2; break; }
    shift
  done
  regler $_cle $_apres
}

coche() {
  eval "_v=\${r_$1:-}"
  case $1 in
    compte_tours|infos|musique|fleches|resume|capteurs) [ $r_cockpit = oui ] && [ "$_v" = oui ] ;;
    run|circuit) [ $r_cockpit = oui ] && [ $r_affichage = $1 ] ;;
    fluidite) [ $r_images_par_seconde -gt 20 ] ;;
    zoom) [ $r_zoom -gt 1000 ] ;;
    *) [ "$_v" = oui ] ;;
  esac
}
ligne() { if coche $1; then echo "[X] $2"; else echo "[ ] $2"; fi; }
nom_telephone() {
  case $r_telephones in
    android) _nom="Android Auto" ;;
    *) _nom="CarPlay (iPhone)" ;;
  esac
}
liste() {
  nom_telephone
  echo "Options :"
  echo "    Telephone : $_nom"
  ligne compte_tours "Compte-tours en haut du cockpit"
  ligne infos "Infos moteur a gauche"
  ligne musique "Musique a droite"
  ligne fleches "Fleches de direction a droite"
  ligne run "Mode sport"
  ligne circuit "Mode circuit"
  ligne zone_rouge_froide "Zone rouge plus basse tant que l'huile est froide"
  ligne resume "Resume du trajet sur P"
  ligne records "Mes records a cote du resume"
  ligne capteurs "Capteurs de parking (a l'essai)"
  ligne alerte_boite "Alerte boite chaude : des $r_boite_seuil C, apres $r_boite_delai s arrete en D"
  ligne alerte_turbo "Turbo a refroidir avant de couper"
  ligne accueil "Accueil anime quand CarPlay demarre"
  ligne image_nette "Image nette"
  ligne carte "Carte du telephone (sinon fleches d'origine)"
  ligne fluidite "Fluidite maxi, 25 images/s (sinon 20)"
  ligne zoom "Zoom arriere x1,25"
  echo "    Couleur : $r_couleur"
}

changer_option() { # sans rien montrer : pour le menu tactile, qui se redessine
  case $1 in
    telephones) suivant telephones $r_telephones carplay android ;;
    couleur) suivant couleur $r_couleur rouge bleu blanc orange violet vert cyan ;;
    boite_seuil) suivant boite_seuil $r_boite_seuil 90 95 100 105 110 ;;
    boite_delai) suivant boite_delai $r_boite_delai 10 20 30 60 ;;
    fluidite) if coche fluidite; then regler images_par_seconde 20; else regler images_par_seconde 25; fi ;;
    zoom) if coche zoom; then regler zoom 1000; else regler zoom 1250; fi ;;
    *)
      _vers=oui
      coche $1 && _vers=non
      case $1 in
        compte_tours|infos|musique|fleches|resume|capteurs|run|circuit)
          # tout etait eteint : n'allumer que ce qui est demande
          [ $r_cockpit = oui ] || regler cockpit oui affichage route compte_tours non infos non \
            musique non fleches non resume non capteurs non ;;
      esac
      case $1$_vers in
        runoui|circuitoui) regler affichage $1 ;;
        runnon|circuitnon) regler affichage route ;;
        *) regler $1 $_vers ;;
      esac ;;
  esac || { echo "Impossible d'enregistrer (memoire pleine ?)."; exit 1; }
}
option() {
  changer_option $1
  sync
  case $1 in
    telephones) nom_telephone; echo "RQL pour : $_nom. Redemarre l'autoradio pour l'appliquer." ;;
    carte|fluidite|zoom|image_nette|accueil)
      echo "Enregistre. S'applique quand tu rebranches le telephone." ;;
    *) echo "Enregistre, actif dans 1 a 2 secondes." ;;
  esac
  echo
  liste
}

profil() {
  _tout="cockpit oui affichage route compte_tours oui infos oui musique oui fleches oui resume oui
    records oui zone_rouge_froide oui alerte_boite oui alerte_turbo oui"
  case $1 in
    quotidien) regler $_tout ;;
    run|circuit) regler $_tout affichage $1 infos non musique non ;;
    minimal) regler $_tout compte_tours non infos non musique non fleches non resume non records non ;;
  esac || { echo "Impossible d'enregistrer (memoire pleine ?)."; exit 1; }
  sync
  echo "Profil $1 : actif dans 1 a 2 secondes. Tu peux encore changer chaque option."
  [ $1 = minimal ] && echo "(les alertes boite et turbo restent, par securite)"
  echo
  liste
}

etat() {
  echo "Version : $(cat $LIBS/version.txt)"
  _coupe=
  for p in sal dm; do
    q= n= c=0 d=
    [ -s $GARDE/garde-$p ] && read q n c d < $GARDE/garde-$p
    [ "$c" = 1 ] && _coupe=1
  done
  if [ ! -e $MEM/rql-marche ]; then echo "En ce moment : arrete"
  elif [ -n "$_coupe" ]; then echo "En ce moment : menu en marche, COCKPIT COUPE par la securite"
  else echo "En ce moment : EN MARCHE"
  fi
  if [ -e $GARDE/definitif ]; then echo "Au demarrage : toujours (definitif)"
  elif [ -e $GARDE/essai ]; then echo "Au demarrage : essai, au prochain seulement"
  elif [ -e $MEM/rql-marche ]; then echo "Au demarrage : ESSAI en cours -> si tout marche, 'Mettre en definitif'"
  else echo "Au demarrage : non ('MISE A JOUR depuis la carte SD' pour recommencer)"
  fi
  [ -s $GARDE/raison ] && echo "Coupe par la securite : $(cat $GARDE/raison)"
  for p in sal dm ipod; do
    q= n= c=0 d=
    [ -s $GARDE/garde-$p ] && read q n c d < $GARDE/garde-$p
    [ "$c" = 1 ] && echo "Partie $p coupee apres trop d'arrets brusques : refais la mise a jour"
  done
  if [ -e $A_LIBS ] || [ -e $A_GARDE ]; then
    echo "Fichiers de la version d'avant : retires avec 'Mettre en definitif'"
  fi
  echo
  liste
  if [ -s $GARDE/histoire ]; then
    echo
    echo "Derniers evenements :"
    tail -5 $GARDE/histoire | sed 's/^/  /'
  fi
}

records_zero() {
  if [ ! -s $GARDE/records.txt ]; then
    echo "Pas de record a effacer."
    return
  fi
  mv -f $GARDE/records.txt $GARDE/records-avant.txt
  sync
  echo "Records remis a zero (les anciens sont gardes dans l'autoradio)."
}

lire_reglages
case $1 in
  changer_option) ;;
  etat) titre "Etat" ;;
  profil) titre "Profil" ;;
  records_zero) titre "Records" ;;
  *) titre "Options" ;;
esac
if ! installe; then
  echo "RQL n'est pas installe : 'MISE A JOUR depuis la carte SD'."
  [ -s $GARDE/raison ] && echo "Coupe par la securite : $(cat $GARDE/raison)"
  exit 1
fi
"$@"
