#!/bin/ksh
# Installe ou met à jour RQL depuis la carte $1. Toujours lancé depuis une copie de celui de la CARTE
# (par "MISE A JOUR", d'ici ou de la 1.7) : c'est la nouvelle version qui sait s'installer.
CARTE=$1
PAQUET=$CARTE/custom/rql
T=/dev/shmem/rql-maj.txt
if [ ! -s $CARTE/custom/greenmenu/scripts/rql_commun.sh ]; then
  echo "La carte est incomplete : formate-la et decompresse le paquet a nouveau."
  exit 1
fi
. $CARTE/custom/greenmenu/scripts/rql_commun.sh

refus() {
  rm -f $T
  echo
  echo "MISE A JOUR REFUSEE. Rien n'a ete modifie : ta version actuelle continue."
  exit 1
}

echo "Version sur la carte : $(cat $PAQUET/version.txt)"
echo "Version installee : $(cat $LIBS/version.txt 2>/dev/null || echo "aucune, ou plus ancienne")"
echo
echo "1. Controle de la carte (quelques secondes)"
if ! controler_carte $CARTE > $T; then
  sed 's/^/   /' < $T
  echo "   Carte abimee : formate-la et decompresse le paquet a nouveau."
  refus
fi
echo "   OK"

echo "2. Controle de l'autoradio (quelques secondes)"
if ! controler_type > $T || ! controler_systeme $PAQUET/systeme.txt > $T; then
  sed 's/^/   /' < $T
  echo "   PAS COMPATIBLE avec cette version."
  refus
fi
if navigation_double; then
  dire_navigation_double
  refus
fi
echo "   OK"

fichiers_menu() { sed -n 's#^[0-9a-f]* custom/greenmenu/##p' < $PAQUET/controle.txt; }
MODULES="librql_sal.so librql_dm.so librql_ipod.so rql.jar lancement.sh version.txt"

deja=1
inscrit || deja=0
for f in $MODULES; do cmp -s $PAQUET/$f $LIBS/$f || deja=0; done
if [ -e $PAQUET/sans-menu ]; then # une carte d'essai, sans notre menu tactile
  [ -e $GARDE/sans-menu ] || deja=0
elif [ -e $GARDE/sans-menu ]; then
  deja=0
fi
for p in $GARDE/garde-*; do # une partie coupee par la securite : reinstaller la remet
  c=
  [ -s $p ] && read q n c d < $p
  [ "$c" = 1 ] && deja=0
done
cmp -s $PAQUET/accueil.h264 $GARDE/accueil.h264 || deja=0
sed -n '/^# >>> RQL cockpit/,/^# <<< RQL cockpit/p' < $LANCEMENT > $T
cmp -s $PAQUET/runhmi.txt $T || deja=0
menu=0
for f in $(fichiers_menu); do cmp -s $CARTE/custom/greenmenu/$f $MENU/$f || menu=1; done

echo "3. Sauvegarde des fichiers d'origine"
if ! mkdir -p $GARDE/origine $CARTE/rql-origine; then
  echo "   impossible d'ecrire (carte protegee ou pleine ?)"
  refus
fi
sauver() { # fichier, fonction origine : dans l'autoradio et sur la carte, une fois
  n=${1##*/}
  $2 < $1 > $GARDE/origine/$n.neuf && [ -s $GARDE/origine/$n.neuf ] &&
    mv -f $GARDE/origine/$n.neuf $GARDE/origine/$n &&
    cp $GARDE/origine/$n $CARTE/rql-origine/$n && cmp -s $GARDE/origine/$n $CARTE/rql-origine/$n
}
if ! sauver $LANCEMENT origine_lancement || ! sauver $GREFFONS origine_greffons ||
    ! sauver $SERVICES origine_services; then
  echo "   copie impossible (carte pleine ou protegee ?)"
  refus
fi
echo "   OK (dossier rql-origine de la carte)"

echo "4. Reglages et records"
if [ ! -e $GARDE/reglages.txt ] && [ -d $A_GARDE ]; then
  ksh $CARTE/custom/greenmenu/scripts/rql_reprendre.sh $A_GARDE $GARDE || refus
  echo "   repris de la version d'avant"
elif [ ! -e $GARDE/reglages.txt ]; then
  RQL_DOSSIER=$GARDE ksh $CARTE/custom/greenmenu/scripts/rql_regler.sh cockpit oui telephones carplay || refus
  echo "   de depart, pour CarPlay ('Telephones' dans le menu pour changer)"
else
  echo "   gardes"
fi

poser() { # source, destination, droits : a cote, relu
  cp $1 $2.neuf && cmp -s $1 $2.neuf && chmod $3 $2.neuf
}
ouvrir_systeme
rm -f $MENU/*.esd.neuf $SCRIPTS/rql_*.neuf # restes d'une coupure
if [ $menu = 1 ]; then
  echo "5. Menu"
  bon=1
  for f in $(fichiers_menu); do
    [ $bon = 0 ] || poser $CARTE/custom/greenmenu/$f $MENU/$f 777 || bon=0
  done
  for f in $(fichiers_menu); do
    if [ $bon = 1 ]; then mv -f $MENU/$f.neuf $MENU/$f; else rm -f $MENU/$f.neuf; fi
  done
  if [ $bon = 0 ]; then
    fermer_systeme
    echo "   copie impossible (memoire de l'autoradio pleine ?)"
    refus
  fi
  for p in $SCRIPTS/rql_*.sh $SCRIPTS/mcn_*.sh; do # ceux d'une autre version
    case " $(echo $(fichiers_menu)) " in *" scripts/${p##*/} "*) ;; *) rm -f $p ;; esac
  done
  echo "   a jour"
fi

if [ $deja = 1 ] && [ -e $GARDE/definitif ]; then
  fermer_systeme
  rm -f $T
  echo
  if [ $menu = 1 ]; then echo "MISE A JOUR FINIE : seul le menu changeait. Ferme et rouvre le Green Menu."
  else echo "TU ES DEJA A JOUR : rien a faire."
  fi
  exit 0
fi

echo "6. Cockpit"
bon=1
mkdir -p $LIBS || bon=0
for f in $MODULES; do
  [ $bon = 0 ] || poser $PAQUET/$f $LIBS/$f 755 || bon=0
done
[ $bon = 0 ] || poser $PAQUET/accueil.h264 $GARDE/accueil.h264 644 || bon=0
if [ $bon = 0 ]; then
  for f in $LIBS/*.neuf $GARDE/accueil.h264.neuf; do rm -f $f; done
  fermer_systeme
  rm -f $T
  echo "   copie impossible (memoire de l'autoradio pleine ?)"
  echo
  echo "Le menu est a jour, mais PAS le cockpit : ce qui marchait avant continue."
  exit 1
fi
# plus d'essai ni de definitif tant que tout n'est pas en place : une coupure ici rend l'origine
rm -f $GARDE/definitif $GARDE/essai
sync
for f in $MODULES; do mv -f $LIBS/$f.neuf $LIBS/$f; done
mv -f $GARDE/accueil.h264.neuf $GARDE/accueil.h264
{
  changer $LANCEMENT origine_lancement avec_lancement &&
    changer $GREFFONS origine_greffons avec_greffons &&
    changer $SERVICES origine_services avec_services && inscrit
} > $T
bon=$?
if [ $bon = 0 ] && [ -e $LANCEMENT.bak ] && grep -q '^# >>> ' < $LANCEMENT.bak; then
  changer $LANCEMENT.bak origine_lancement cat >> $T
fi
if [ $bon != 0 ]; then
  rendre_origine >> $T
  fermer_systeme
  sed 's/^/   /' < $T
  rm -f $T
  noter "installation ratee"
  echo
  if traces; then
    echo "INSTALLATION RATEE, et des lignes n'ont pas pu etre retirees. Fais 'Enregistrer un"
    echo "diagnostic' dans RQL_avance. Les fichiers d'origine sont dans rql-origine, sur la carte."
  else
    echo "INSTALLATION RATEE : l'autoradio est revenu a ses fichiers d'origine."
  fi
  exit 1
fi
fermer_systeme
rm -f $T $GARDE/garde-* $GARDE/raison $GARDE/interface-en-cours $GARDE/demarrage \
  $GARDE/*.neuf $GARDE/origine/*.neuf
if [ -e $PAQUET/sans-menu ]; then : > $GARDE/sans-menu; else rm -f $GARDE/sans-menu; fi
: > $MEM/rql-arme
: > $GARDE/essai
noter "version $(cat $PAQUET/version.txt) installee, essai au prochain demarrage"
sync
echo "   installe en essai"
echo
echo "INSTALLE EN ESSAI. Il reste :"
echo " 1. 'Redemarrer l'autoradio' ;"
echo " 2. branche le telephone et verifie que tout marche ;"
echo " 3. attends 1 minute, puis 'Mettre en definitif'."
echo "Si quelque chose ne va pas, redemarre encore : l'autoradio revient d'origine."
echo "(Ferme et rouvre le Green Menu pour voir le nouveau menu.)"
exit 0
# fin rql_maj
