#!/bin/ksh
. /tsd/etc/persistence/esd/scripts/rql_common.sh
titre "Verifier la compatibilite"
if [ ! -e $SCR/mcn_common.sh ]; then
  echo "Scripts absents de l'autoradio."
  echo "Refais : GreenMenu -> 'Copy custom Green Engineering Menu screens and scripts to unit'."
  exit 1
fi
. $SCR/mcn_common.sh
c=$(mcn_card) || { echo "Carte SD avec RQL introuvable : mets la carte et recommence."; exit 1; }
SRC=$c/custom/mst2-cluster-nav
T=/dev/shmem/rql-compat.txt
compat=1
echo "Rien n'est installe ni modifie : on compare seulement."
echo

echo "1. Version de l'interface : $(mcn_hmi_version)"
if mcn_check_version > $T 2>&1; then
  echo "   OK"
else
  echo "   PAS PREVUE (versions testees : $HMI_VERSIONS)"
  compat=0
fi

echo "2. Type d'autoradio (navigation, CarPlay)"
if mcn_check_unit $SRC/preload.list > $T 2>&1; then
  echo "   OK"
else
  echo "   PAS COMPATIBLE :"
  sed 's/^/   /' < $T
  compat=0
fi

echo "3. Fichiers du systeme compares a la version RQL (patiente quelques secondes)"
if mcn_check_firmware $SRC/firmware.list > $T 2>&1; then
  echo "   OK, tous identiques"
else
  sed -e 's/ is another build\./ : version differente/' -e 's/ is not on this unit\./ : absent/' \
    -e 's/^/   /' < $T
  compat=0
fi
rm -f $T

echo "4. Autres patchs de la toolbox"
navig=0
if mcn_navignore_lines > /dev/null 2>&1; then
  echo "   PAS OK :"
  echo "   Le patch 'dual navigation' de la toolbox est active : RQL ne peut pas"
  echo "   s'installer par-dessus. Desactive-le d'abord :"
  echo "   GreenMenu -> Customization -> Navigation -> Disable dual navigation,"
  echo "   puis redemarre l'autoradio (bouton marche appuye 10 s) et recommence."
  navig=1
else
  echo "   OK"
fi

echo
if [ $compat = 1 -a $navig = 1 ]; then
  echo "PAS ENCORE : ton autoradio est compatible, mais desactive d'abord"
  echo "'dual navigation' (voir le point 4), puis fais '2. Installer en essai'."
elif [ $compat = 1 ]; then
  echo "COMPATIBLE : tu peux faire '2. Installer en essai'."
else
  echo "PAS COMPATIBLE : n'installe pas. Ton autoradio n'a pas exactement la version"
  echo "pour laquelle RQL est fait ; l'installation serait de toute facon refusee."
  echo "RQL_avance -> 'Enregistrer un diagnostic' : il copie aussi les fichiers de ton"
  echo "autoradio sur la carte. Envoie tout le dossier rql-diagnostic-... pour une version adaptee."
fi
