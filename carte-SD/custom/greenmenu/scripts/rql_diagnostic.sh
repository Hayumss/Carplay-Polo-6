#!/bin/ksh
# Copie sur la carte de quoi comprendre un problème. Ni numéro de série, ni téléphone, ni trajet.
. /tsd/etc/persistence/esd/scripts/rql_commun.sh
titre "$(dit "Diagnostic" "Diagnostics")"
C=$(carte_sd) || { dit "Aucune carte SD. Mets la carte et recommence." "No SD card. Insert the card and try again."; exit 1; }
D=$C/rql-diagnostic-$(date +%Y%m%d-%H%M)
if ! mkdir -p $D/fichiers || ! : > $D/diagnostic.txt; then
  dit "Impossible d'ecrire sur la carte. Est-elle protegee ?" "Cannot write to the card. Is it locked?"
  exit 1
fi
dit "Patiente, jusqu'a une minute..." "Please wait, up to a minute..."
copier() { # chemin de l'autoradio, vers fichiers/ avec des _ a la place des /
  cp $1 $D/fichiers/$(echo ${1#/} | sed 's#/#_#g') 2>/dev/null || echo "copie ratee : $1"
}
{
  echo "RQL, diagnostic du $(date)"
  echo "RQL installe : $(cat $LIBS/version.txt 2>/dev/null || echo non)"
  echo "Interface : $(version_hmi)"
  echo "Systeme : $(uname -a)"
  echo
  echo "== Compatibilite"
  controler_type && echo "type : OK"
  navigation_double && echo "dual navigation : active"
  if P=$(carte_rql); then
    PAQUET=$P/custom/rql
    if controler_systeme $PAQUET/systeme.txt; then
      echo "fichiers du systeme : tous connus"
    else # une version inconnue : la prendre en entier
      while read f v; do
        case "$f" in ""|"#"*) ;; *) [ -f $f ] && copier $f ;; esac
      done < $PAQUET/systeme.txt
      for f in /tsd/hmi/ifs/*.jxe; do copier $f; done
    fi
  else
    echo "(paquet RQL absent de la carte : pas de comparaison)"
  fi
  for f in $LANCEMENT $GREFFONS $SERVICES; do copier $f; done
  echo
  echo "== Etat"
  ksh $SCRIPTS/rql_options.sh etat
  echo
  echo "== Fichiers"
  ls -l $GARDE $LIBS $MEM 2>&1
  for f in $LIBS/*; do [ -f $f ] && echo "$(somme $f) $f"; done
  for f in histoire raison demarrage pauses interface-en-cours garde-sal garde-dm garde-ipod reglages.txt \
      records.txt; do
    [ -s $GARDE/$f ] && { echo; echo "== $f"; cat $GARDE/$f; }
  done
  echo
  echo "== Position donnee a l'iPhone (des nombres de messages, aucune position)"
  if [ -s $MEM/iap2_carplay.log ]; then
    for m in StartLocationInformation StopLocationInformation "not accepting Location" "Timed out"; do
      echo "$m : $(grep -c "$m" $MEM/iap2_carplay.log)"
    done
    echo
    echo "== Musique et guidage de l'iPhone (des nombres de messages, aucun titre)"
    for m in "Nowplaying feature enabled" "Created PPS object" IdentificationAccepted \
        IdentificationRejected NowPlayingUpdate "msgid=5200" "msgid=5201" "msgid=5202"; do
      echo "$m : $(grep -c "$m" $MEM/iap2_carplay.log)"
    done
    f=/pps/services/multimedia/iap2/nowplaying
    if [ -e $f ]; then
      echo "fichier de la musique, seulement les noms des valeurs :"
      sed -n 's/^\([a-zA-Z0-9_]*\):.*/\1/p' $f
    else
      echo "fichier de la musique : absent"
    fi
  else
    echo "pas de journal de l'iPhone"
  fi
  echo
  echo "== Espace"
  df -k
  echo
  echo "== Programmes"
  pidin 2>&1
} > $D/diagnostic.txt 2>&1
for f in $GARDE/journal*; do [ -s $f ] && cp $f $D/; done
for f in rql.log rql-voiture; do [ -s $MEM/$f ] && cp $MEM/$f $D/; done
sync
dit "Fini. Dossier sur la carte : ${D##*/}" "Done. Folder on the card: ${D##*/}"
dit "Envoie TOUT le dossier (zippe-le sur le PC). Il n'y a rien de personnel dedans." "Send the WHOLE folder (zip it on the PC). There is nothing personal in it."
