#!/bin/sh
# One share/i18n/esdb/<ESUBDIR> directory, written from share/i18n/esdb/Makefile.part, the directory's Makefile and
# Makefile.inc (the rules are followed by hand, no make): for every entry of CODE.part, <EPREFIX><part>.esdb is made with
# `mkesdb -o`, from <EPREFIX><part>.src when that file exists and otherwise from CODE.src through the directory's sed
# expression; esdb.dir.<ESUBDIR> and esdb.alias.<ESUBDIR> are written the way the Makefile.part recipes do.
#
# usage: esdb_dir.sh MKESDB OUTDIR SRCDIR CODE ESUBDIR
set -e
MKESDB=$1
OUT=$2
SRC=$3
CODE=$4
ESUBDIR=$5

# Per-directory variables of the Makefiles: SEP (NO_SEP leaves it empty), NO_EPREFIX, NO_PREPROC.
SEP=-
EPREFIX_ON=yes
PREPROC=yes
case $CODE in
MAC | CP | DEC | KOI | GB) SEP= ;;
esac
case $CODE in
KAZAKH | MISC | TCVN) EPREFIX_ON=no ;;
esac
case $CODE in
Big5 | EUC | GB | ISO-2022 | KAZAKH | MISC | TCVN | UTF) PREPROC=no ;;
esac
if [ $EPREFIX_ON = yes ]; then EPREFIX=$CODE$SEP; else EPREFIX=; fi

PARTFILE=$SRC/$CODE.part
ALIASFILE=$SRC/$CODE.alias
PART=$(sed '/^#/d;/^ *$/d' "$PARTFILE")

mkdir -p "$OUT"
WORK=$OUT/work.$$
mkdir -p "$WORK"

# Parts and file names: i:S/:/@/ replaces the first colon of each word.
for i in $PART; do
	n=$(printf '%s' "$i" | sed 's/:/@/')
	base=$EPREFIX$n
	if [ -f "$SRC/$base.src" ]; then
		cp "$SRC/$base.src" "$WORK/$base.src"
	elif [ $CODE = Big5 ]; then
		var=$(sed '/^#/d;/^ *$/d;/^'"$(printf '%s' "$n" | sed 's/@/:/')"'[ 	]/!d;s/^[^ 	]*[ 	]*//' "$SRC/Big5.variable")
		sed -e "s/encoding/Big5-$i/" -e "s/variable/$var/" "$SRC/Big5.src" >"$WORK/$base.src"
	elif [ $CODE = UTF ]; then
		case $i in
		16 | 16BE | 16LE | 16-INTERNAL | 16-SWAPPED | 32 | 32BE | 32LE | 32-INTERNAL | 32-SWAPPED) mod=UTF1632 ;;
		8) mod=UTF8 ;;
		7) mod=UTF7 ;;
		esac
		case $i in
		16) v=utf16 ;;
		16BE) v=utf16,big,force ;;
		16LE) v=utf16,little,force ;;
		16-INTERNAL) v=utf16,internal,force ;;
		16-SWAPPED) v=utf16,swapped,force ;;
		32) v=utf32 ;;
		32BE) v=utf32,big,force ;;
		32LE) v=utf32,little,force ;;
		32-INTERNAL) v=utf32,internal,force ;;
		32-SWAPPED) v=utf32,swapped,force ;;
		8) v=utf8 ;;
		7) v=utf7 ;;
		esac
		sed -e "s/UTF-x/UTF-$i/" -e "s/UTF-mod/$mod/" -e "s/UTF-var/$v/" "$SRC/UTF.src" >"$WORK/$base.src"
	elif [ $PREPROC = yes ]; then
		case $CODE in
		MAC) sed "s/changeme/$i/" "$SRC/$CODE.src" ;;
		ARMSCII) sed "s/ARMSCII-x/ARMSCII-$i/" "$SRC/$CODE.src" ;;
		CP) sed "s/CPx/CP$i/" "$SRC/$CODE.src" ;;
		DEC) sed "s/DECx/DEC$i/" "$SRC/$CODE.src" ;;
		EBCDIC) sed "s/EBCDIC-x/EBCDIC-$i/" "$SRC/$CODE.src" ;;
		GEORGIAN) sed -e "s/GEORGIANx/GEORGIAN-$i/" -e "s/GEORGIANy/GEORGIAN-$(echo "$i" | sed 's|-|:|')/" "$SRC/$CODE.src" ;;
		ISO-8859) sed "s/ISO-8859-x/ISO-8859-$i/" "$SRC/$CODE.src" ;;
		ISO646) sed "s/ISO646-x/ISO646-$i/" "$SRC/$CODE.src" ;;
		KOI) sed "s/KOIx/KOI$i/" "$SRC/$CODE.src" ;;
		*) echo "esdb_dir.sh: no sed expression for $CODE" >&2; exit 1 ;;
		esac >"$WORK/$base.src"
	else
		echo "esdb_dir.sh: $SRC/$base.src is missing" >&2
		exit 1
	fi
	"$MKESDB" -o "$OUT/$base.esdb" "$WORK/$base.src"
done

# esdb.dir.<ESUBDIR>
{
	echo "# $CODE"
	for i in $PART; do
		n=$(printf '%s' "$i" | sed 's/:/@/')
		printf '%-32s%s\n' "$EPREFIX$i" "$ESUBDIR/$EPREFIX$n.esdb"
	done
	echo
} >"$OUT/esdb.dir.$ESUBDIR"

# esdb.alias.<ESUBDIR>: the words after the part name on each matching line of CODE.alias.
{
	echo "# $CODE"
	for i in $PART; do
		n=$(printf '%s' "$i" | sed 's/:/@/')
		orig=$(printf '%s' "$n" | sed 's/@/:/')
		aliases=$(echo $(sed '/^#/d;/^ *$/d;/^'"$orig"'[ 	]/!d;s/^[^ 	]*[ 	]*//' "$ALIASFILE"))
		for j in $aliases; do
			printf '%-32s%s\n' "$j" "$EPREFIX$orig"
		done
	done
	echo
} >"$OUT/esdb.alias.$ESUBDIR"
rm -f "$WORK"/*.src
rmdir "$WORK"
