#!/bin/ksh
# A chaque départ de l'interface : RQL marche-t-il ? Oui : écrit le chemin de son jar dans
# /dev/shmem/rql-jar. Non : ne l'écrit pas. Appelé par nos lignes de runHMI.sh, dans un programme à
# part : une panne ici n'empêche pas l'interface de partir. Les mêmes marques sont lues par
# liaison/accroche/marche.c.
PATH=/bin:/usr/bin:/sbin:/usr/sbin:/proc/boot:$PATH
GARDE=/tsd/var/rql
LIBS=/tsd/lib/rql
MEM=/dev/shmem
[ "$1" = surveiller ] || rm -f $MEM/rql-jar
SERVICES=/tsd/etc/system/cpu.conf
CALME_S=120   # debout aussi longtemps : ce démarrage est bon
BOUCLE_S=600  # un démarrage plus vieux que ça ne compte plus
FRAIS_S=180   # une interface repartie avant : la précédente est tombée
PAUSES=3      # autant de pauses sans un seul bon démarrage entre elles : ce n'est plus un hasard

entier() { # le nombre, ou $2
  case "$1" in ""|*[!0-9]*) echo "$2" ;; *) echo "$1" ;; esac
}
maintenant=$(entier "$(date -t)" 0)
sans_heure= # au tout debut d'un demarrage l'autoradio se croit parfois en 2013
[ $maintenant -lt 1577836800 ] && sans_heure=1
noter() { echo "$(entier "$(date -t)" 0) interface : $*" >> $GARDE/histoire; }
age() { # secondes depuis $1, -1 si on ne sait pas
  if [ "$1" -gt 0 ] && [ $maintenant -ge "$1" ]; then echo $((maintenant - $1)); else echo -1; fi
}
inscrit() { grep -q '/tsd/lib/rql/' $SERVICES; }

sans_nous() {
  sed -e '\#^   envar LD_PRELOAD /tsd/lib/rql/[^:]*$#d' -e 's#:/tsd/lib/rql/[^: ]*##g' < $SERVICES
}
sortir() { # nos bibliothèques du démarrage des programmes : les prochains sont d'origine
  inscrit || return
  if mount -t qnx6 -o remount,rw /dev/hd0t177 /; then
    cp -p $SERVICES $SERVICES.rql && sans_nous > $SERVICES.rql && sans_nous > $MEM/rql-services &&
      [ -s $SERVICES.rql ] && cmp -s $SERVICES.rql $MEM/rql-services && mv -f $SERVICES.rql $SERVICES
    rm -f $SERVICES.rql $MEM/rql-services
    sync
    mount -t qnx6 -o remount,ro /dev/hd0t177 /
  fi
  if inscrit; then noter "cpu.conf : retrait impossible"; else noter "retire de cpu.conf"; fi
}
detacher() { # pour de bon : il faudra réinstaller
  rm -f $GARDE/definitif $GARDE/essai $GARDE/demarrage $GARDE/pauses
  sortir
}
# Un RQL confirmé ("Mettre en definitif") a déjà bien marché, et des contacts courts ressemblent à des
# pannes : le 25/12/2026 il a été retiré pour ça. Il ne saute donc que ce démarrage ; seulement
# après plusieurs pauses de suite il est retiré. Faux : à retirer maintenant.
confirme() { [ -e $GARDE/definitif ] && [ ! -e $GARDE/essai ] && [ ! -e $MEM/rql-essai ]; }
pause() {
  refus="$1"
  confirme || return 1
  _p=
  [ -s $GARDE/pauses ] && read _p < $GARDE/pauses
  _p=$(($(entier "$_p" 0) + 1))
  [ $_p -lt $PAUSES ] || return 1
  echo $_p > $GARDE/pauses
  rm -f $GARDE/demarrage
  refus="$1 : RQL saute ce demarrage et revient au prochain"
}
carte_arret() {
  for _c in /media/mp00?; do [ -e $_c/rql-arret ] && return 0; done
  return 1
}
surveiller() { # la carte SD n'est pas encore là quand l'interface part : la guetter
  rm -f $MEM/rql-surveiller
  _t=0
  while [ $_t -lt $CALME_S ]; do
    if carte_arret; then
      : > $MEM/rql-arret
      echo "carte d'arret" > $GARDE/raison
      noter "arret : carte d'arret"
      detacher
      return
    fi
    [ -e $MEM/rql-essai ] && sync # si l'essai plante, ses traces restent
    /usr/bin/sleep 2
    _t=$((_t + 2))
  done
  rm -f $GARDE/demarrage
  [ -e $MEM/rql-marche ] && rm -f $GARDE/pauses
  [ -e $MEM/rql-essai ] && noter "essai : debout depuis $CALME_S s"
  sync
}
if [ "$1" = surveiller ]; then # lancé à part par runHMI.sh, pendant que l'interface démarre
  surveiller
  exit 0
fi

compte=    # premier départ de ce démarrage
refus=     # pourquoi RQL ne marche pas cette fois
grave=     # en plus, le sortir de cpu.conf

# 1. L'autoradio redémarre-t-il en boucle ?
if [ ! -e $MEM/rql-demarre ] && inscrit; then
  : > $MEM/rql-demarre
  quand=0 fois=0
  [ -s $GARDE/demarrage ] && read quand fois < $GARDE/demarrage
  quand=$(entier "$quand" 0) fois=$(entier "$fois" 0)
  [ $(age $quand) -ge $BOUCLE_S ] && fois=0
  fois=$((fois + 1))
  echo "$maintenant $fois" > $GARDE/demarrage
  sync
  trop=4
  confirme && trop=6
  [ -n "$sans_heure" ] && trop=$((trop + 2)) # leur age est inconnu
  if [ $fois -ge $trop ]; then
    pause "l'autoradio a redemarre $fois fois de suite" || grave=1
  fi
  compte=1
fi

# 2. Une carte d'arrêt ?
carte_arret && { refus="carte d'arret"; grave=1; }

# Un essai est passé sans "Mettre en definitif" : plus rien de nous ne doit rester au démarrage.
if [ -z "$refus" ] && inscrit && [ ! -e $GARDE/definitif ] && [ ! -e $GARDE/essai ] &&
    [ ! -e $MEM/rql-essai ] && [ ! -e $MEM/rql-arme ]; then
  refus="essai termine sans 'Mettre en definitif'"
  [ -s $GARDE/raison ] && read refus < $GARDE/raison
  grave=1
fi

# 3. Nos bibliothèques sont-elles entières ? Sinon les programmes qui les chargent ne partent plus.
for f in $(sed -n 's#^   envar LD_PRELOAD .*\(/tsd/lib/rql/[^: ]*\).*#\1#p' < $SERVICES); do
  case $(od -A n -t x1 -N 20 $f 2>/dev/null |
      awk '{ for (i = 1; i <= NF; i++) s = s $i } END { print s }') in
    7f454c460101????????????????????03002800*) ;;
    *) refus="$f manque ou est abime"; grave=1 ;;
  esac
done

# 4. L'interface est-elle repartie sur ce même démarrage avant d'être restée calme une minute ?
if [ -z "$refus" ] && [ -e $MEM/rql-marche ] && [ ! -e $MEM/rql-interface-calme ]; then
  pause "l'interface est repartie toute seule" || rm -f $GARDE/definitif $GARDE/essai $GARDE/pauses
fi

# 5. Et d'un démarrage à l'autre ? interface-en-cours est retiré par Depart.java au bout d'une minute.
chutes=0
if [ -s $GARDE/interface-en-cours ]; then
  read quand chutes < $GARDE/interface-en-cours
  quand=$(entier "$quand" 0) chutes=$(entier "$chutes" 0)
  a=$(age $quand)
  if [ -z "$sans_heure" ] && [ $a -ge 0 ] && [ $a -lt $FRAIS_S ]; then
    chutes=$((chutes + 1))
    noter "depart $a s apres un qui n'a pas tenu ($chutes de suite)"
  else
    chutes=0
  fi
  trop=3
  confirme && trop=5
  if [ $chutes -ge $trop ] && [ -z "$refus" ]; then
    pause "l'interface n'a pas tenu $chutes fois de suite" ||
      rm -f $GARDE/definitif $GARDE/essai $GARDE/pauses
  fi
  rm -f $GARDE/interface-en-cours
fi

# 6. Le patch "dual navigation" de la toolbox remplace des classes dont RQL a besoin.
if [ -z "$refus" ] && [ -e /tsd/hmi/HMI/jar/NavActiveIgnore.jar ] &&
    grep -v '^[ 	]*#' < /tsd/hmi/runHMI.sh | grep -q 'NavActiveIgnore.jar'; then
  refus="le patch dual navigation de la toolbox est actif"
fi

if [ -n "$refus" ]; then
  : > $MEM/rql-arret
  rm -f $MEM/rql-marche $MEM/rql-essai
  echo "$refus" > $GARDE/raison
  noter "arret : $refus"
  [ -n "$grave" ] && detacher
  sync
elif [ -s $LIBS/rql.jar ] && { [ -e $GARDE/definitif ] ||
    { [ -e $GARDE/essai ] && [ ! -e $MEM/rql-arme ]; } || [ -e $MEM/rql-essai ]; }; then
  if [ -e $GARDE/essai ] && [ ! -e $MEM/rql-arme ]; then # l'essai ne sert qu'une fois
    : > $MEM/rql-essai
    rm -f $GARDE/essai
  fi
  : > $MEM/rql-marche
  rm -f $MEM/rql-arret
  [ -e $GARDE/definitif ] && rm -f $GARDE/raison # une pause finie
  echo "$maintenant $chutes" > $GARDE/interface-en-cours
  echo $LIBS/rql.jar > $MEM/rql-jar
  # Pendant l'essai, le démarrage suivant est déjà remis d'origine : même si tout plante ici, il
  # suffit de redémarrer. "Mettre en definitif" nous y remet.
  if [ ! -e $GARDE/definitif ]; then
    noter "essai : l'interface part avec RQL"
    inscrit && [ ! -e $MEM/rql-arme ] && sortir # tout juste reinstalle : ne pas le defaire
  fi
  sync
fi
# Le compte des démarrages se vide aussi quand RQL refuse sans se retirer. Rien ne part d'ici en
# arrière-plan : écran noir le 22/12/2026, sans doute parce que l'interface l'attendait.
[ -n "$compte" ] && [ -z "$grave" ] && : > $MEM/rql-surveiller

if [ -s $GARDE/histoire ] && [ $(awk 'END { print NR }' < $GARDE/histoire) -gt 80 ]; then
  tail -40 $GARDE/histoire > $GARDE/histoire.neuf && mv -f $GARDE/histoire.neuf $GARDE/histoire
fi
exit 0
