#!/bin/sh
# Change un ou plusieurs réglages : rql_regler.sh cle valeur [cle valeur ...]
# Les clés et leurs valeurs sont dans donnees/reglages.txt. Le fichier est remplacé d'un coup : une
# coupure laisse l'ancien ou le nouveau. Seulement des commandes que l'autoradio a.
DOSSIER=${RQL_DOSSIER:-/tsd/var/rql}
FICHIER=$DOSSIER/reglages.txt
NEUF=$FICHIER.neuf

if [ $# -eq 0 ] || [ $(($# % 2)) -ne 0 ]; then
  echo "usage : rql_regler.sh cle valeur [cle valeur ...]" >&2
  exit 1
fi
mkdir -p "$DOSSIER" || exit 1

donnee() { # cle, puis des cles et leurs valeurs : est-elle dedans ?
  _k=$1
  shift
  while [ $# -gt 0 ]; do
    [ "$1" = "$_k" ] && return 0
    shift 2
  done
  return 1
}
# Tout en une fois : un profil ne passe jamais par un mélange de l'ancien et du nouveau.
{
  if [ -f "$FICHIER" ]; then
    while read -r ligne || [ -n "$ligne" ]; do
      [ -z "$ligne" ] || donnee "${ligne%%=*}" "$@" || echo "$ligne"
    done < "$FICHIER"
  fi
  while [ $# -gt 0 ]; do
    cle=$1 valeur=$2
    shift 2
    donnee "$cle" "$@" || echo "$cle=$valeur" # donnée deux fois : la dernière compte
  done
} > "$NEUF" && mv -f "$NEUF" "$FICHIER"
