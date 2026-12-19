#!/bin/sh
# One share/i18n/csmapper/<ESUBDIR> directory, written from share/i18n/csmapper/Makefile.part, the directory's Makefile and
# Makefile.inc (the rules are followed by hand, no make): every X.src (but the mapper.dir.* and charset.pivot.* inputs) is
# compiled to X.mps with `mkcsmapper -o X.mps X.src`, and mapper.dir.<ESUBDIR> and charset.pivot.<ESUBDIR> are written the
# way the directory's recipe writes them. Files named X.646 (ISO646) are installed as they are and are not outputs.
#
# usage: csmapper_dir.sh MKCSMAPPER OUTDIR SRCDIR CODE ESUBDIR
set -e
MKCSMAPPER=$1
OUT=$2
SRC=$3
CODE=$4
D=$5
mkdir -p "$OUT"

for f in "$SRC"/*.src; do
	[ -f "$f" ] || continue
	b=$(basename "$f" .src)
	case $b in
	mapper.dir.* | charset.pivot.*) continue ;;
	esac
	"$MKCSMAPPER" -o "$OUT/$b.mps" "$f"
done

part() { sed '/^#/d;/^$/d;' "$1"; }

# Defaults of Makefile.part: ENCID=CODE%%PART%%, TABLENAME=CODE-%%PART%%%UCS, RTABLENAME=UCS%CODE-%%PART%%, MAPPER=mapper_std,
# ENCEXT=.mps, REVSYMBOL empty; substitute %%PART%% (the first colon of a table name becomes @).
gen_mapper_dir() { # PART... with ENCID_T TABLE_T RTABLE_T MAPPER ENCEXT REVSYMBOL set
	echo "# $D"
	for i in $PART; do
		enc=$(printf '%s' "$ENCID_T" | sed "s@%%PART%%@$i@")
		tab=$(printf '%s' "$TABLE_T" | sed "s@%%PART%%@$i@;s/:/@/")
		rtab=$(printf '%s' "$RTABLE_T" | sed "s@%%PART%%@$i@;s/:/@/")
		printf "%-32s%-32s%s\n" "$enc/UCS" "$MAPPER" "$D/$tab$ENCEXT"
		printf "%-32s%-32s%s\n" "UCS/$enc" "$MAPPER" "$REVSYMBOL$D/$rtab$ENCEXT"
	done
	echo
}
gen_pivot() {
	echo "# $D"
	for i in $PART; do
		enc=$(printf '%s' "$ENCID_T" | sed "s@%%PART%%@$i@")
		printf "%-32s%-32s%d\n" "$enc" UCS 1
		printf "%-32s%-32s%d\n" UCS "$enc" 1
	done
	echo
}

MD=$OUT/mapper.dir.$D
CP_=$OUT/charset.pivot.$D
case $D in
CP)
	PART=$(part "$SRC/CP.part")
	{
		echo "# CP"
		for i in $PART; do
			f=$(echo "$i" | sed 's/:/@/')
			printf '%-32s%-16s%s\n' CP"$i"'/UCS' mapper_std CP/CP"$f"'%UCS.mps'
			printf '%-32s%-16s%s\n' UCS/CP"$i" mapper_std CP/UCS%CP"$f"'.mps'
		done
		cat "$SRC/mapper.dir.CP.src"
		echo
	} >"$MD"
	{
		echo "# CP"
		for i in $PART; do
			printf "%-32s%-32s%d\n" CP"$i" UCS 1
			printf "%-32s%-32s%d\n" UCS CP"$i" 1
		done
		cat "$SRC/charset.pivot.CP.src"
		echo
	} >"$CP_"
	;;
ISO-8859)
	PART=$(part "$SRC/ISO-8859.part")
	{
		echo "# ISO-8859"
		printf '%-32s%-16s\n' ISO-8859-1/UCS mapper_none
		printf '%-32s%-16s%s\n' UCS/ISO-8859-1 mapper_zone 0x00-0xFF
		for i in $PART; do
			printf '%-32s%-16s%s\n' ISO-8859-$i'/UCS' mapper_std ISO-8859/ISO-8859-$i'%UCS.mps'
			printf '%-32s%-16s%s\n' UCS/ISO-8859-$i mapper_std 'ISO-8859/UCS%ISO-8859-'$i'.mps'
			printf '%-32s%-16s%s\n' ISO-8859-$i':GR/ISO-8859-'$i mapper_zone '0x00 - 0x7F : +0x80'
			printf '%-32s%-16s%s\n' ISO-8859-$i'/ISO-8859-'$i':GR' mapper_zone '0x80 - 0xFF : -0x80'
			printf '%-32s%-16s%s\n' ISO-8859-$i':GR/UCS' mapper_serial ISO-8859-$i':GR/ISO-8859-'$i',ISO-8859-'$i'/UCS'
			printf '%-32s%-16s%s\n' UCS/ISO-8859-$i':GR' mapper_serial UCS/ISO-8859-$i',ISO-8859-'$i'/ISO-8859-'$i':GR'
		done
		echo
	} >"$MD"
	{
		echo "# ISO-8859"
		for i in $PART; do
			printf "%-32s%-32s%d\n" ISO-8859-$i UCS 1
			printf "%-32s%-32s%d\n" UCS ISO-8859-$i 1
			printf "%-32s%-32s%d\n" ISO-8859-$i':GR' UCS 1
			printf "%-32s%-32s%d\n" UCS ISO-8859-$i':GR' 1
		done
		echo
	} >"$CP_"
	;;
KOI)
	PART=$(part "$SRC/KOI8.part")
	{
		cat "$SRC/mapper.dir.KOI.src"
		for i in $PART; do
			printf "%-31s %-31s %s\n" KOI$i"EXT/UCS" mapper_std KOI/KOI$i"%UCS.mps"
			printf "%-31s %-31s %s\n" UCS/KOI$i"EXT" mapper_std KOI/UCS%KOI$i".mps"
		done
		for i in $PART; do
			printf "%-31s %-31s %s\n" KOI$i"/UCS" mapper_parallel GOST19768-74/UCS,KOI$i"EXT/UCS"
			printf "%-31s %-31s %s\n" UCS/KOI$i mapper_parallel UCS/GOST19768-74,UCS/KOI$i"EXT"
		done
		echo
	} >"$MD"
	{
		cat "$SRC/charset.pivot.KOI.src"
		for i in $PART; do
			printf "%-31s %-31s%d\n" KOI$i UCS 1
			printf "%-31s %-31s%d\n" UCS KOI$i 1
		done
		echo
	} >"$CP_"
	;;
*)
	# Makefile.part: with a mapper.dir.<D>.src / charset.pivot.<D>.src the file is "# D", the .src, an empty line;
	# otherwise it is generated from CODE.part with the directory's ENCID, TABLENAME, RTABLENAME, MAPPER, ENCEXT, REVSYMBOL.
	MAPPER=mapper_std
	ENCEXT=.mps
	REVSYMBOL=
	case $CODE in
	MAC)
		ENCID_T='%%PART%%'
		TABLE_T='%%PART%%%UCS'
		RTABLE_T='UCS%%%PART%%'
		;;
	ISO646)
		ENCID_T="$CODE-%%PART%%"
		TABLE_T="$CODE-%%PART%%%UCS"
		RTABLE_T=$TABLE_T
		ENCEXT=.646
		REVSYMBOL='!'
		MAPPER=mapper_646
		;;
	*)
		ENCID_T="$CODE-%%PART%%"
		TABLE_T="$CODE-%%PART%%%UCS"
		RTABLE_T="UCS%$CODE-%%PART%%"
		;;
	esac
	if [ -f "$SRC/mapper.dir.$D.src" ]; then
		{
			echo "# $D"
			cat "$SRC/mapper.dir.$D.src"
			echo
		} >"$MD"
	else
		PART=$(part "$SRC/$CODE.part")
		gen_mapper_dir >"$MD"
	fi
	if [ -f "$SRC/charset.pivot.$D.src" ]; then
		{
			echo "# $D"
			cat "$SRC/charset.pivot.$D.src"
			echo
		} >"$CP_"
	else
		PART=$(part "$SRC/$CODE.part")
		gen_pivot >"$CP_"
	fi
	;;
esac
