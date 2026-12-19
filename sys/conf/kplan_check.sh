#!/bin/sh
# kplan_check.sh CONFIG MACHINE IDENT PLAN OUT SYSROOT: fail when the checked-in compile plan (kplan_<arch>.bzl) is not
# what sys/conf/kplan.py makes from the Makefile config(8) writes for MACHINE/IDENT now.  Regenerate with
#   config -d DIR -I sys/MACHINE/conf sys/MACHINE/conf/IDENT && python3 sys/conf/kplan.py DIR sys sys/conf/kplan_MACHINE.bzl
set -e
R=$(pwd -P)
abs() { case "$1" in /*) echo "$1" ;; *) echo "$R/$1" ;; esac; }
CONFIG=$(abs "$1"); M=$2; IDENT=$3; PLAN=$(abs "$4"); OUT=$(abs "$5"); SA=$(abs "$6")
T="$OUT.d"
rm -rf "$T" && mkdir -p "$T"
(cd "$SA/$M/conf" && "$CONFIG" -d "$T" -I "$SA/$M/conf" -I "$SA/$M/conf" "$SA/$M/conf/$IDENT" > "$T/config.log" 2>&1)
/usr/local/bin/python3.12 -I "$SA/conf/kplan.py" "$T" "$SA" "$OUT.new" 2> /dev/null
if ! cmp -s "$OUT.new" "$PLAN"; then
	echo "sys/conf/kplan_$M.bzl is out of date; regenerate it with sys/conf/kplan.py (see sys/conf/README.bazel.md)" >&2
	diff "$PLAN" "$OUT.new" | head -20 >&2 || true
	exit 1
fi
rm -rf "$T" "$OUT.new"
echo ok > "$OUT"
