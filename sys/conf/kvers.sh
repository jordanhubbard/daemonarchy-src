#!/bin/sh
# kvers.sh SYSDIR IDENT CC MACHINE_ARCH: write vers.c and ctf.version in the current directory, the way `sh sys/conf/newvers.sh -r IDENT`
# does, but without asking make(1) for KERN_IDENT and CC (newvers.sh runs `make -V`).  Reproducible: no
# date, user, host, build directory or version counter, so the same sources give the same vers.c.
# TYPE, REVISION and BRANCH are read from newvers.sh itself, so a version bump there is followed here.
set -e
SYSDIR=$1
IDENT=$2
CC=$3
MACHINE_ARCH=$4
LC_ALL=C; export LC_ALL
eval "$(sed -n '/^TYPE=/p;/^REVISION=/p;/^BRANCH=/p' "$SYSDIR/conf/newvers.sh")"
RELEASE="${REVISION}-${BRANCH}"
VERSION="${TYPE} ${RELEASE}"
RELDATE=$(awk '/^#define[[:space:]]*__FreeBSD_version/ {print $3}' "$SYSDIR/sys/param.h")
year=$(sed -Ee '/^Copyright .* The FreeBSD Project/!d;s/^.*1992-([0-9]*) .*$/\1/g' "$SYSDIR/../COPYRIGHT" 2>/dev/null || true)
[ -n "$year" ] || year=2026
compiler_v=$($CC -v 2>&1 | grep -w 'version')
# The label ctfconvert/ctfmerge embed (-L VERSION), as Makefile.inc1 sets VERSION for the make build.
echo "${TYPE} ${REVISION}-${BRANCH} ${MACHINE_ARCH} ${RELDATE}" > ctf.version
VERINFO="${VERSION} ${IDENT}"
VERSTR="${VERINFO}\\n"
cat > vers.c <<EOF
/*-
 * Copyright (c) 1992-$year The FreeBSD Project.
 *
 */

/*
 * The SCCS stuff is a marker that by convention identifies the kernel.  While
 * the convention originated with SCCS, the current use is more generic and is
 * used by different organizations to identify the kernel, the crash dump,
 * etc. The what(1) utility prints these markers. Better methods exist, so this
 * method is deprecated and will be removed in a future version of FreeBSD. Orgs
 * that use it are encouraged to migrate before then.
 */
#define SCCSSTR "@(#)${VERINFO}"
#define VERSTR "${VERSTR}"
#define RELSTR "${RELEASE}"

const char sccs[sizeof(SCCSSTR) > 128 ? sizeof(SCCSSTR) : 128] = SCCSSTR;
const char version[sizeof(VERSTR) > 256 ? sizeof(VERSTR) : 256] = VERSTR;
const char compiler_version[] = "${compiler_v}";
const char ostype[] = "${TYPE}";
const char osrelease[sizeof(RELSTR) > 32 ? sizeof(RELSTR) : 32] = RELSTR;
const int osreldate = ${RELDATE};
const char kern_ident[] = "${IDENT}";
EOF
