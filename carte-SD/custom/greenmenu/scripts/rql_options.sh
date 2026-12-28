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
  r_image_nette=oui r_capteurs=non r_langue=$_langue
  [ -s $GARDE/reglages.txt ] || return 0
  while read -r _l || [ -n "$_l" ]; do
    _k=${_l%%=*} _v=${_l#*=}
    case "$_k" in
      cockpit|affichage|couleur|boite_seuil|boite_delai|telephones|images_par_seconde|zoom|\
      compte_tours|infos|musique|fleches|resume|records|alerte_boite|alerte_turbo|\
      zone_rouge_froide|accueil|carte|image_nette|capteurs|langue) ;;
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
ligne() { # option, puis son texte dans les deux langues
  _t=$(dit "$2" "$3")
  if coche $1; then echo "[X] $_t"; else echo "[ ] $_t"; fi
}
nom_couleur() { # en anglais
  case $r_couleur in
    rouge) echo red ;;
    bleu) echo blue ;;
    blanc) echo white ;;
    violet) echo purple ;;
    vert) echo green ;;
    *) echo $r_couleur ;;
  esac
}
nom_profil() { # en anglais
  case $1 in
    quotidien) echo daily ;;
    circuit) echo track ;;
    *) echo $1 ;;
  esac
}
nom_telephone() {
  case $r_telephones in
    android) _nom="Android Auto" ;;
    *) _nom="CarPlay (iPhone)" ;;
  esac
}
liste() {
  nom_telephone
  dit "Options :" "Options:"
  dit "    Telephone : $_nom" "    Phone: $_nom"
  ligne compte_tours "Compte-tours en haut du cockpit" "Rev counter at the top of the cockpit"
  ligne infos "Infos moteur a gauche" "Engine info on the left"
  ligne musique "Musique a droite" "Music on the right"
  ligne fleches "Fleches de direction a droite" "Direction arrows on the right"
  ligne run "Mode sport" "Sport mode"
  ligne circuit "Mode circuit" "Track mode"
  ligne zone_rouge_froide "Zone rouge plus basse tant que l'huile est froide" "Lower red zone while the oil is cold"
  ligne resume "Resume du trajet sur P" "Trip summary in P"
  ligne records "Mes records a cote du resume" "My records next to the summary"
  ligne capteurs "Capteurs de parking (a l'essai)" "Parking sensors (on trial)"
  ligne alerte_boite "Alerte boite chaude : des $r_boite_seuil C, apres $r_boite_delai s arrete en D" "Gearbox hot alert: from $r_boite_seuil C, after $r_boite_delai s stopped in D"
  ligne alerte_turbo "Turbo a refroidir avant de couper" "Turbo cool-down before switching off"
  ligne accueil "Accueil anime quand CarPlay demarre" "Animated welcome when CarPlay starts"
  ligne image_nette "Image nette" "Sharp picture"
  ligne carte "Carte du telephone (sinon fleches d'origine)" "Phone map (otherwise original arrows)"
  ligne fluidite "Fluidite maxi, 25 images/s (sinon 20)" "Smoothest, 25 frames/s (otherwise 20)"
  ligne zoom "Zoom arriere x1,25" "Zoom out x1.25"
  dit "    Couleur : $r_couleur" "    Colour: $(nom_couleur)"
  dit "    Langue : francais" "    Language: English"
}

changer_option() { # sans rien montrer : pour le menu tactile, qui se redessine
  case $1 in
    telephones) suivant telephones $r_telephones carplay android ;;
    langue) suivant langue $r_langue fr en && langue ;;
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
  esac || { dit "Impossible d'enregistrer (memoire pleine ?)." "Cannot save (memory full?)."; exit 1; }
}
option() {
  changer_option $1
  sync
  case $1 in
    telephones) nom_telephone; dit "RQL pour : $_nom. Redemarre l'autoradio pour l'appliquer." "RQL for: $_nom. Restart the radio to apply it." ;;
    carte|fluidite|zoom|image_nette|accueil)
      dit "Enregistre. S'applique quand tu rebranches le telephone." "Saved. Applies when you reconnect the phone." ;;
    *) dit "Enregistre, actif dans 1 a 2 secondes." "Saved, active in 1 to 2 seconds." ;;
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
  esac || { dit "Impossible d'enregistrer (memoire pleine ?)." "Cannot save (memory full?)."; exit 1; }
  sync
  dit "Profil $1 : actif dans 1 a 2 secondes. Tu peux encore changer chaque option." "Profile $(nom_profil $1): active in 1 to 2 seconds. You can still change each option."
  [ $1 = minimal ] && dit "(les alertes boite et turbo restent, par securite)" "(the gearbox and turbo alerts stay, for safety)"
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
  if [ ! -e $MEM/rql-marche ]; then dit "En ce moment : arrete" "Right now: stopped"
  elif [ -n "$_coupe" ]; then dit "En ce moment : menu en marche, COCKPIT COUPE par la securite" "Right now: menu running, COCKPIT CUT by the safety"
  else dit "En ce moment : EN MARCHE" "Right now: RUNNING"
  fi
  if [ -e $GARDE/definitif ]; then dit "Au demarrage : toujours (definitif)" "At startup: always (permanent)"
  elif [ -e $GARDE/essai ]; then dit "Au demarrage : essai, au prochain seulement" "At startup: trial, next start only"
  elif [ -e $MEM/rql-marche ]; then dit "Au demarrage : ESSAI en cours -> si tout marche, 'Mettre en definitif'" "At startup: TRIAL running -> if everything works, 'Make permanent'"
  else dit "Au demarrage : non ('MISE A JOUR depuis la carte SD' pour recommencer)" "At startup: no ('UPDATE from the SD card' to try again)"
  fi
  [ -s $GARDE/raison ] && dit "Coupe par la securite : $(cat $GARDE/raison)" "Cut by the safety: $(raison)"
  for p in sal dm ipod; do
    q= n= c=0 d=
    [ -s $GARDE/garde-$p ] && read q n c d < $GARDE/garde-$p
    [ "$c" = 1 ] && dit "Partie $p coupee apres trop d'arrets brusques : refais la mise a jour" "Part $p cut after too many sudden stops: do the update again"
  done
  if [ -e $A_LIBS ] || [ -e $A_GARDE ]; then
    dit "Fichiers de la version d'avant : retires avec 'Mettre en definitif'" "Files of the previous version: removed by 'Make permanent'"
  fi
  echo
  liste
  if [ -s $GARDE/histoire ]; then
    echo
    dit "Derniers evenements :" "Latest events (log in French):"
    tail -5 $GARDE/histoire | sed 's/^/  /'
  fi
}

records_zero() {
  if [ ! -s $GARDE/records.txt ]; then
    dit "Pas de record a effacer." "No record to erase."
    return
  fi
  mv -f $GARDE/records.txt $GARDE/records-avant.txt
  sync
  dit "Records remis a zero (les anciens sont gardes dans l'autoradio)." "Records reset (the old ones are kept in the radio)."
}

lire_reglages
case $1 in
  changer_option) ;;
  etat) titre "$(dit "Etat" "Status")" ;;
  profil) titre "$(dit "Profil" "Profile")" ;;
  records_zero) titre "$(dit "Records" "Records")" ;;
  *) titre "$(dit "Options" "Options")" ;;
esac
if ! installe; then
  dit "RQL n'est pas installe : 'MISE A JOUR depuis la carte SD'." "RQL is not installed: 'UPDATE from the SD card'."
  [ -s $GARDE/raison ] && dit "Coupe par la securite : $(cat $GARDE/raison)" "Cut by the safety: $(raison)"
  exit 1
fi
"$@"
