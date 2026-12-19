#!/bin/sh
# kgen.sh: make the generated half of a kernel build directory (the part that precedes compiling the kernel
# objects) without make.  Daemonarchy 1.7 (BAZEL-001), sys/conf.
#
# It is the sequence sys/conf/kern.post.mk and the Makefile that config(8) writes run before the first
# object: config(8) itself (opt_*.h, config.c, env.c, hints.c), the awk header generators of
# $S/tools, vnode_if.[ch], the kobj interface files, genoffset/genassym (offset.inc, assym.inc), the
# machine/x86/i386 include views, and the machine dependent pieces (amd64: ia32_assym.h, the two vdso
# objects, acpi_wakecode; arm64: the Tegra firmware stub).  Each command below is the recipe of the
# corresponding make rule, read by hand.
#
# Environment (set by sys/conf/kernel.bzl): CONFIG, FILE2C, RPCGEN (tool paths), S (source tree, relative to
# the execution root), G (output directory, relative), CFRSP (response file with the kernel CFLAGS),
# MACHINE, MACHINE_ARCH, IDENT, MFILES (file with one kobj interface path per line, relative to S).
set -e

R=$(pwd -P)
# Paths from Bazel are relative to the execution root; a caller may also pass absolute ones.
abs() { case "$1" in /*) echo "$1" ;; *) echo "$R/$1" ;; esac; }
# Nothing absolute may end up in the generated files (they are cached and compared by content), so the
# tools are given paths relative to where they run: $S and $G from the execution root, $SG from $G.
SA=$(abs "$S")
GA=$(abs "$G")
SG=$(echo "$G" | sed -e 's|[^/][^/]*|..|g')/$S
CONFIG=$(abs "$CONFIG"); FILE2C=$(abs "$FILE2C"); RPCGEN=$(abs "$RPCGEN"); CFRSP=$(abs "$CFRSP"); MFILES=$(abs "$MFILES")
CC=${CC:-/usr/bin/cc}
AWK=/usr/bin/awk
NM=/usr/bin/nm
OBJCOPY=/usr/bin/objcopy
LD=${LD:-/usr/bin/ld}
ELFDUMP=/usr/bin/elfdump
CPP=/usr/bin/cpp
case "$MACHINE" in
amd64) CONFSUB=amd64 ;;
arm64) CONFSUB=arm64 ;;
esac

# 1. config(8): opt_*.h, config.c, env.c, hints.c, Makefile.  (The Makefile is only used by //sys:kplan_check.)
(cd "$S/$CONFSUB/conf" && "$CONFIG" -d "$GA" -I . -I . "$IDENT" > "$GA/config.log" 2>&1)

# 2. The include views kern.post.mk makes with ln -s: machine, x86 and (amd64) i386.
mkdir "$G/machine"
cp -RL "$S/$CONFSUB/include/." "$G/machine/"
case "$MACHINE" in
amd64)
	mkdir "$G/x86" "$G/i386"
	cp -RL "$S/x86/include/." "$G/x86/"
	cp -RL "$S/i386/include/." "$G/i386/"
	;;
esac

# Run an awk generator in the build directory (the scripts write their output files in the current directory).
gen() { (cd "$G" && "$@"); }

# 3. Header generators named in BEFORE_DEPEND (rules of the generated Makefile).
gen $AWK -f "$SG/tools/acpi_quirks2h.awk" "$SG/dev/acpica/acpi_quirks"
gen sh -c "$AWK -f '$SG/tools/sound/feeder_eq_mkfilter.awk' -- > feeder_eq_gen.h"
gen sh -c "$AWK -f '$SG/tools/sound/feeder_rate_mkfilter.awk' -- > feeder_rate_gen.h"
gen sh -c "$AWK -f '$SG/tools/sound/snd_fxdiv_gen.awk' -- > snd_fxdiv_gen.h"
gen $AWK -f "$SG/tools/miidevs2h.awk" "$SG/dev/mii/miidevs"
gen sh -c "$AWK -f '$SG/teken/gensequences' '$SG/teken/sequences' > teken_state.h"
gen $AWK -f "$SG/tools/usbdevs2h.awk" "$SG/dev/usb/usbdevs" -h
gen $AWK -f "$SG/tools/usbdevs2h.awk" "$SG/dev/usb/usbdevs" -d
for impl in 4bsd ule; do
	# The 4BSD scheduler is configured on amd64 only when the config asks for it; both are cheap.
	gen sh -c "$CPP -nostdinc -I. -I'$SG' -I'$SG/contrib/ck/include' -D_KERNEL -DHAVE_KERNEL_OPTION_HEADERS -include opt_global.h -DSCHED_IMPLEMENTATION=$impl '$SG/kern/sched_ns.h' | $AWK -f '$SG/tools/sched_impl_ns.awk' > sched_${impl}_ns.h"
done
for x in rpctlscd rpctlssd; do
	gen sh -c "RPCGEN_CPP=$CPP '$RPCGEN' -hM '$SG/rpc/rpcsec_tls/$x.x' | grep -v pthread.h > $x.h"
	gen sh -c "RPCGEN_CPP=$CPP '$RPCGEN' -c '$SG/rpc/rpcsec_tls/$x.x' -o ${x}_xdr.c"
	gen sh -c "RPCGEN_CPP=$CPP '$RPCGEN' -lM '$SG/rpc/rpcsec_tls/$x.x' | grep -v string.h > ${x}_clnt.c"
done

# 4. vnode_if.[ch] and the kobj interface (.m) files: kern.post.mk's rules.
for m in c h p q; do gen $AWK -f "$SG/tools/vnode_if.awk" "$SG/kern/vnode_if.src" -$m; done
while read m; do
	gen $AWK -f "$SG/tools/makeobjops.awk" "$SG/$m" -c
	gen $AWK -f "$SG/tools/makeobjops.awk" "$SG/$m" -h
done < "$MFILES"

# 5. genoffset -> offset.inc, genassym -> assym.inc (kern.post.mk).  NOSAN_CFLAGS:N-flto*:N-fno-common -fcommon.
CF="@$CFRSP"
$CC -c $CF -fcommon -o "$G/genoffset.o" "$S/kern/genoffset.c"
(cd "$G" && NM=$NM NMFLAGS= sh "$SG/kern/genoffset.sh" genoffset.o > offset.inc)
$CC -c $CF -fcommon -DOFFSET_TEST -o "$G/genoffset_test.o" "$S/kern/genoffset.c"
$CC -c $CF -fcommon -o "$G/genassym.o" "$S/$CONFSUB/$CONFSUB/genassym.c"
(cd "$G" && NM=$NM NMFLAGS= AWK=$AWK sh "$SG/kern/genassym.sh" genassym.o > assym.inc)

# 6. Machine dependent generated pieces.
case "$MACHINE" in
amd64)
	$CC -c $CF -fcommon -o "$G/ia32_genassym.o" "$S/compat/ia32/ia32_genassym.c"
	(cd "$G" && NM=$NM NMFLAGS= AWK=$AWK sh "$SG/kern/genassym.sh" ia32_genassym.o > ia32_assym.h)
	(cd "$G" && env AWK=$AWK NM=$NM LD=$LD CC="$CC" OBJCOPY=$OBJCOPY ELFDUMP=$ELFDUMP S="$SG" sh "$SG/tools/amd64_vdso.sh")
	(cd "$G" && env AWK=$AWK NM=$NM LD=$LD CC="$CC" OBJCOPY=$OBJCOPY ELFDUMP=$ELFDUMP S="$SG" sh "$SG/tools/amd64_ia32_vdso.sh")
	# acpi_wakecode: NORMAL_S, objcopy -S -O binary, file2c, nm
	$CC -c -x assembler-with-cpp -DLOCORE $CF -Werror -o "$G/acpi_wakecode.o" "$S/amd64/acpica/acpi_wakecode.S"
	$OBJCOPY -S -O binary "$G/acpi_wakecode.o" "$G/acpi_wakecode.bin"
	(cd "$G" && "$FILE2C" -sx 'static char wakecode[] = {' '};' < acpi_wakecode.bin > acpi_wakecode.h)
	(cd "$G" && $NM -n --defined-only acpi_wakecode.o | while read offset dummy what; do echo "#define	${what}	0x${offset}"; done > acpi_wakedata.h)
	;;
arm64)
	gen $AWK -f "$SG/tools/fw_stub.awk" tegra210_xusb.fw:tegra210_xusb_fw -mtegra210_xusb_fw -ctegra210_xusb_fw.c
	(cd "$G" && uudecode -o tegra210_xusb.fw "$SG/contrib/dev/nvidia/tegra210_xusb.bin.uu")
	$CC -c -x assembler-with-cpp -DLOCORE $CF -Werror -o "$G/tegra210_xusb.fwo" "$S/kern/firmw.S" \
	    -DFIRMW_FILE=\"tegra210_xusb.fw\" -DFIRMW_SYMBOL=tegra210_xusb_fw
	;;
esac

# 7. vers.c (the -r, reproducible form of sys/conf/newvers.sh, which would otherwise ask make(1) for KERN_IDENT).
(cd "$G" && sh "$SG/conf/kvers.sh" "$SG" "$IDENT" "$CC" "$MACHINE_ARCH")

# 8. Keep the output reproducible: drop scratch objects that carry the sandbox cwd in their debug info, and the
# absolute source path config(8) writes into the Makefile and its log.
rm -f "$G"/genoffset.o "$G"/genoffset_test.o "$G"/genassym.o "$G"/ia32_genassym.o "$G"/config.log
sed -e 's|^S=.*|S=/sys|' "$G/Makefile" > "$G/Makefile.new" && mv "$G/Makefile.new" "$G/Makefile"
