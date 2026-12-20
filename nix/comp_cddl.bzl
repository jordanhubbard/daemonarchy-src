"""Install layouts of the cddl/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "cddl/lib/libavl",
        "files": {
            "//cddl/lib/libavl:libavl.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libavl.so:../../lib/libavl.so.2",
        ],
    },
    {
        "dir": "cddl/lib/libctf",
        "files": {
            "//cddl/lib/libctf:libctf.so.2": "lib:444",
        },
        "man": [
            "//cddl/contrib/opensolaris:lib/libctf/common/ctf.5",
        ],
        "symlinks": [
            "usr/lib/libctf.so:../../lib/libctf.so.2",
        ],
    },
    # review: FILES token ${DSRCS}
    # review: INCS token ${SRCTOP}/cddl/contrib/opensolaris/lib/libdtrace/common/dtrace.h
    {
        "dir": "cddl/lib/libdtrace",
        "files": {
            "//cddl/lib/libdtrace:libdtrace.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libdtrace.so:../../lib/libdtrace.so.2",
        ],
    },
    {
        "dir": "cddl/lib/libicp",
        "files": {
            "//cddl/lib/libicp:libicp.so.3": "lib:444",
        },
        "symlinks": [
            "usr/lib/libicp.so:../../lib/libicp.so.3",
        ],
    },
    {
        "dir": "cddl/lib/libicp_rescue",
        "files": {
            "//cddl/lib/libicp_rescue:libicp_rescue.so.3": "lib:444",
        },
        "symlinks": [
            "usr/lib/libicp_rescue.so:../../lib/libicp_rescue.so.3",
        ],
    },
    # review: INCS libnvpair.h not found (generated?)
    {
        "dir": "cddl/lib/libnvpair",
        "files": {
            "//cddl/lib/libnvpair:libnvpair.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libnvpair.so:../../lib/libnvpair.so.2",
        ],
    },
    {
        "dir": "cddl/lib/libspl",
        "files": {
            "//cddl/lib/libspl:libspl.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libspl.so:../../lib/libspl.so.2",
        ],
    },
    {
        "dir": "cddl/lib/libumem",
        "files": {
            "//cddl/lib/libumem:libumem.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libumem.so:../../lib/libumem.so.2",
        ],
    },
    # review: INCS libzdb.h not found (generated?)
    {
        "dir": "cddl/lib/libzdb",
        "files": {
            "//cddl/lib/libzdb:libzdb.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzdb.so:../../lib/libzdb.so.2",
        ],
    },
    # review: INCS libzfs.h not found (generated?)
    {
        "dir": "cddl/lib/libzfs",
        "files": {
            "//cddl/lib/libzfs:libzfs.so.4": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzfs.so:../../lib/libzfs.so.4",
        ],
    },
    # review: INCS libzfs_core.h not found (generated?)
    {
        "dir": "cddl/lib/libzfs_core",
        "files": {
            "//cddl/lib/libzfs_core:libzfs_core.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzfs_core.so:../../lib/libzfs_core.so.2",
        ],
    },
    # review: INCS libzfsbootenv.h not found (generated?)
    {
        "dir": "cddl/lib/libzfsbootenv",
        "files": {
            "//cddl/lib/libzfsbootenv:libzfsbootenv.so.1": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzfsbootenv.so:../../lib/libzfsbootenv.so.1",
        ],
    },
    {
        "dir": "cddl/lib/libzpool",
        "files": {
            "//cddl/lib/libzpool:libzpool.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzpool.so:../../lib/libzpool.so.2",
        ],
    },
    # review: INCS zutil_import.h not found (generated?)
    {
        "dir": "cddl/lib/libzutil",
        "files": {
            "//cddl/lib/libzutil:libzutil.so.2": "lib:444",
        },
        "symlinks": [
            "usr/lib/libzutil.so:../../lib/libzutil.so.2",
        ],
    },
    # review: includes ../../lib/libpam/modules/Makefile.inc
    {
        "dir": "cddl/lib/pam_zfs_key",
        "files": {
            "//cddl/lib/pam_zfs_key:pam_zfs_key.so.6": "lib:444",
        },
        "symlinks": [
            "usr/lib/pam_zfs_key.so:../../lib/pam_zfs_key.so.6",
        ],
    },
    {
        "dir": "cddl/sbin/zfs",
        "files": {
            "//cddl/sbin/zfs:zfs": "sbin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man8/zfs.8",
            "//sys/contrib/openzfs:man/man8/zfs-allow.8",
            "//sys/contrib/openzfs:man/man8/zfs-bookmark.8",
            "//sys/contrib/openzfs:man/man8/zfs-clone.8",
            "//sys/contrib/openzfs:man/man8/zfs-create.8",
            "//sys/contrib/openzfs:man/man8/zfs-destroy.8",
            "//sys/contrib/openzfs:man/man8/zfs-diff.8",
            "//sys/contrib/openzfs:man/man8/zfs-hold.8",
            "//sys/contrib/openzfs:man/man8/zfs-jail.8",
            "//sys/contrib/openzfs:man/man8/zfs-list.8",
            "//sys/contrib/openzfs:man/man8/zfs-load-key.8",
            "//sys/contrib/openzfs:man/man8/zfs-mount.8",
            "//sys/contrib/openzfs:man/man8/zfs-program.8",
            "//sys/contrib/openzfs:man/man8/zfs-project.8",
            "//sys/contrib/openzfs:man/man8/zfs-promote.8",
            "//sys/contrib/openzfs:man/man8/zfs-receive.8",
            "//sys/contrib/openzfs:man/man8/zfs-rename.8",
            "//sys/contrib/openzfs:man/man8/zfs-rewrite.8",
            "//sys/contrib/openzfs:man/man8/zfs-rollback.8",
            "//sys/contrib/openzfs:man/man8/zfs-send.8",
            "//sys/contrib/openzfs:man/man8/zfs-set.8",
            "//sys/contrib/openzfs:man/man8/zfs-share.8",
            "//sys/contrib/openzfs:man/man8/zfs-snapshot.8",
            "//sys/contrib/openzfs:man/man8/zfs-upgrade.8",
            "//sys/contrib/openzfs:man/man8/zfs-userspace.8",
            "//sys/contrib/openzfs:man/man8/zfs-wait.8",
            "//sys/contrib/openzfs:man/man7/zfsconcepts.7",
            "//sys/contrib/openzfs:man/man7/zfsprops.7",
        ],
        "mlinks": [
            "zfs-allow.8 zfs-unallow.8",
            "zfs-hold.8 zfs-release.8",
            "zfs-jail.8 zfs-unjail.8",
            "zfs-load-key.8 zfs-change-key.8",
            "zfs-load-key.8 zfs-unload-key.8",
            "zfs-mount.8 zfs-unmount.8",
            "zfs-receive.8 zfs-recv.8",
            "zfs-send.8 zfs-redact.8",
            "zfs-set.8 zfs-get.8",
            "zfs-set.8 zfs-inherit.8",
            "zfs-userspace.8 zfs-groupspace.8",
            "zfs-userspace.8 zfs-projectspace.8",
        ],
    },
    {
        "dir": "cddl/sbin/zpool",
        "files": {
            "//cddl/sbin/zpool:zpool": "sbin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man4/spl.4",
            "//sys/contrib/openzfs:man/man7/vdevprops.7",
            "//sys/contrib/openzfs:man/man4/zfs.4",
            "//sys/contrib/openzfs:man/man8/zpool.8",
            "//sys/contrib/openzfs:man/man8/zpool-add.8",
            "//sys/contrib/openzfs:man/man8/zpool-attach.8",
            "//sys/contrib/openzfs:man/man8/zpool-checkpoint.8",
            "//sys/contrib/openzfs:man/man8/zpool-clear.8",
            "//sys/contrib/openzfs:man/man8/zpool-create.8",
            "//sys/contrib/openzfs:man/man8/zpool-destroy.8",
            "//sys/contrib/openzfs:man/man8/zpool-detach.8",
            "//sys/contrib/openzfs:man/man8/zpool-ddtprune.8",
            "//sys/contrib/openzfs:man/man8/zpool-events.8",
            "//sys/contrib/openzfs:man/man8/zpool-export.8",
            "//sys/contrib/openzfs:man/man7/zpool-features.7",
            "//sys/contrib/openzfs:man/man8/zpool-get.8",
            "//sys/contrib/openzfs:man/man8/zpool-history.8",
            "//sys/contrib/openzfs:man/man8/zpool-import.8",
            "//sys/contrib/openzfs:man/man8/zpool-initialize.8",
            "//sys/contrib/openzfs:man/man8/zpool-iostat.8",
            "//sys/contrib/openzfs:man/man8/zpool-labelclear.8",
            "//sys/contrib/openzfs:man/man8/zpool-list.8",
            "//sys/contrib/openzfs:man/man8/zpool-offline.8",
            "//sys/contrib/openzfs:man/man8/zpool-prefetch.8",
            "//sys/contrib/openzfs:man/man8/zpool-reguid.8",
            "//sys/contrib/openzfs:man/man8/zpool-remove.8",
            "//sys/contrib/openzfs:man/man8/zpool-reopen.8",
            "//sys/contrib/openzfs:man/man8/zpool-replace.8",
            "//sys/contrib/openzfs:man/man8/zpool-resilver.8",
            "//sys/contrib/openzfs:man/man8/zpool-scrub.8",
            "//sys/contrib/openzfs:man/man8/zpool-split.8",
            "//sys/contrib/openzfs:man/man8/zpool-status.8",
            "//sys/contrib/openzfs:man/man8/zpool-sync.8",
            "//sys/contrib/openzfs:man/man8/zpool-trim.8",
            "//sys/contrib/openzfs:man/man8/zpool-upgrade.8",
            "//sys/contrib/openzfs:man/man8/zpool-wait.8",
            "//sys/contrib/openzfs:man/man7/zpoolconcepts.7",
            "//sys/contrib/openzfs:man/man7/zpoolprops.7",
        ],
        "mlinks": [
            "zpool-offline.8 zpool-online.8",
            "zpool-get.8 zpool-set.8",
        ],
    },
    {
        "dir": "cddl/usr.bin/ctfconvert",
        "files": {
            "//cddl/usr.bin/ctfconvert:ctfconvert": "usr/bin:555",
        },
        "man": [
            "//cddl/usr.bin/ctfconvert:ctfconvert.1",
        ],
    },
    {
        "dir": "cddl/usr.bin/ctfdump",
        "files": {
            "//cddl/usr.bin/ctfdump:ctfdump": "usr/bin:555",
        },
        "man": [
            "//cddl/usr.bin/ctfdump:ctfdump.1",
        ],
    },
    {
        "dir": "cddl/usr.bin/ctfmerge",
        "files": {
            "//cddl/usr.bin/ctfmerge:ctfmerge": "usr/bin:555",
        },
        "man": [
            "//cddl/usr.bin/ctfmerge:ctfmerge.1",
        ],
    },
    # review: INCS zinject.h not found (generated?)
    {
        "dir": "cddl/usr.bin/zinject",
        "files": {
            "//cddl/usr.bin/zinject:zinject": "usr/bin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man8/zinject.8",
        ],
    },
    # review: INCS zstream.h not found (generated?)
    {
        "dir": "cddl/usr.bin/zstream",
        "files": {
            "//cddl/usr.bin/zstream:zstream": "usr/bin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man8/zstream.8",
        ],
        "mlinks": [
            "zstream.8 zstreamdump.8",
        ],
        "symlinks": [
            "usr/bin/zstreamdump:zstream",
        ],
    },
    {
        "dir": "cddl/usr.bin/ztest",
        "files": {
            "//cddl/usr.bin/ztest:ztest": "usr/bin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man1/ztest.1",
        ],
    },
    {
        "dir": "cddl/usr.libexec/zpool_influxdb",
        "files": {
            "//cddl/usr.libexec/zpool_influxdb:zpool_influxdb": "usr/libexec/zfs:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man8/zpool_influxdb.8",
        ],
    },
    {
        "dir": "cddl/usr.sbin/dtrace",
        "files": {
            "//cddl/usr.sbin/dtrace:dtrace": "usr/sbin:555",
        },
        "man": [
            "//cddl/contrib/opensolaris:cmd/dtrace/dtrace.1",
        ],
    },
    {
        "dir": "cddl/usr.sbin/lockstat",
        "files": {
            "//cddl/usr.sbin/lockstat:lockstat": "usr/sbin:555",
        },
        "man": [
            "//cddl/contrib/opensolaris:cmd/lockstat/lockstat.1",
        ],
    },
    {
        "dir": "cddl/usr.sbin/plockstat",
        "files": {
            "//cddl/usr.sbin/plockstat:plockstat": "usr/sbin:555",
        },
        "man": [
            "//cddl/usr.sbin/plockstat:plockstat.1",
        ],
    },
    # review: INCS zdb.h not found (generated?)
    {
        "dir": "cddl/usr.sbin/zdb",
        "files": {
            "//cddl/usr.sbin/zdb:zdb": "usr/sbin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man8/zdb.8",
        ],
    },
    {
        "dir": "cddl/usr.sbin/zfsd",
        "files": {
            "//cddl/usr.sbin/zfsd:zfsd": "usr/sbin:555",
        },
        "man": [
            "//cddl/usr.sbin/zfsd:zfsd.8",
        ],
    },
    {
        "dir": "cddl/usr.sbin/zhack",
        "files": {
            "//cddl/usr.sbin/zhack:zhack": "usr/sbin:555",
        },
        "man": [
            "//sys/contrib/openzfs:man/man1/zhack.1",
        ],
    },
    {
        "dir": "cddl/share/zfs/compatibility.d",
        "files": {
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/compat-2018": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/compat-2019": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/compat-2020": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/compat-2021": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/freebsd-11.0": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/freebsd-11.2": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/freebsd-11.3": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/freenas-9.10.2": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/grub2-2.06": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/grub2-2.12": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfsonosx-1.7.0": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfsonosx-1.8.1": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfsonosx-1.9.3": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.0-freebsd": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.0-linux": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.1-freebsd": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.1-linux": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.2": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.3": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/openzfs-2.4": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/zol-0.6.1": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/zol-0.6.4": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/zol-0.6.5": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/zol-0.7": "usr/share/zfs/compatibility.d:444",
            "//sys/contrib/openzfs:cmd/zpool/compatibility.d/zol-0.8": "usr/share/zfs/compatibility.d:444",
        },
        "links": [
            "usr/share/zfs/compatibility.d/2018:usr/share/zfs/compatibility.d/compat-2018",
            "usr/share/zfs/compatibility.d/2019:usr/share/zfs/compatibility.d/compat-2019",
            "usr/share/zfs/compatibility.d/2020:usr/share/zfs/compatibility.d/compat-2020",
            "usr/share/zfs/compatibility.d/2021:usr/share/zfs/compatibility.d/compat-2021",
            "usr/share/zfs/compatibility.d/freebsd-11.1:usr/share/zfs/compatibility.d/freebsd-11.0",
            "usr/share/zfs/compatibility.d/freenas-11.0:usr/share/zfs/compatibility.d/freebsd-11.0",
            "usr/share/zfs/compatibility.d/freenas-11.2:usr/share/zfs/compatibility.d/freebsd-11.2",
            "usr/share/zfs/compatibility.d/freebsd-11.4:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freebsd-12.0:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freebsd-12.1:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freebsd-12.2:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freebsd-12.3:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freebsd-12.4:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freenas-11.3:usr/share/zfs/compatibility.d/freebsd-11.3",
            "usr/share/zfs/compatibility.d/freenas-11.1:usr/share/zfs/compatibility.d/freenas-11.0",
            "usr/share/zfs/compatibility.d/grub2:usr/share/zfs/compatibility.d/grub2-2.12",
            "usr/share/zfs/compatibility.d/openzfsonosx-1.9.4:usr/share/zfs/compatibility.d/openzfsonosx-1.9.3",
            "usr/share/zfs/compatibility.d/truenas-12.0:usr/share/zfs/compatibility.d/openzfs-2.0-freebsd",
            "usr/share/zfs/compatibility.d/freebsd-13.0:usr/share/zfs/compatibility.d/openzfs-2.1-freebsd",
            "usr/share/zfs/compatibility.d/freebsd-13.1:usr/share/zfs/compatibility.d/openzfs-2.1-freebsd",
            "usr/share/zfs/compatibility.d/freebsd-13.2:usr/share/zfs/compatibility.d/openzfs-2.1-freebsd",
            "usr/share/zfs/compatibility.d/ubuntu-18.04:usr/share/zfs/compatibility.d/zol-0.7",
            "usr/share/zfs/compatibility.d/ubuntu-20.04:usr/share/zfs/compatibility.d/zol-0.8",
            "usr/share/zfs/compatibility.d/ubuntu-22.04:usr/share/zfs/compatibility.d/openzfs-2.1-linux",
            "usr/share/zfs/compatibility.d/openzfs-2.2-linux:usr/share/zfs/compatibility.d/openzfs-2.2",
            "usr/share/zfs/compatibility.d/openzfs-2.2-freebsd:usr/share/zfs/compatibility.d/openzfs-2.2",
            "usr/share/zfs/compatibility.d/openzfs-2.3-linux:usr/share/zfs/compatibility.d/openzfs-2.3",
            "usr/share/zfs/compatibility.d/openzfs-2.3-freebsd:usr/share/zfs/compatibility.d/openzfs-2.3",
            "usr/share/zfs/compatibility.d/openzfs-2.4-linux:usr/share/zfs/compatibility.d/openzfs-2.4",
            "usr/share/zfs/compatibility.d/openzfs-2.4-freebsd:usr/share/zfs/compatibility.d/openzfs-2.4",
        ],
    },
    {
        "dir": "cddl/usr.libexec/zfs_prepare_disk",
        "files": {
            "//cddl/usr.libexec/zfs_prepare_disk:zfs_prepare_disk": "usr/libexec/zfs:555",
        },
        "man": [
            "//cddl/usr.libexec/zfs_prepare_disk:zfs_prepare_disk.8",
        ],
    },
    {
        "dir": "cddl/usr.sbin/dwatch",
        "files": {
            "//cddl/usr.sbin/dwatch:dwatch": "usr/sbin:555",
        },
        "man": [
            "//cddl/usr.sbin/dwatch:dwatch.1",
        ],
    },
    {
        "dir": "cddl/usr.sbin/dwatch/examples",
        "files": {
            "//cddl/usr.sbin/dwatch/examples:profile_template": "usr/share/examples/dwatch:444",
        },
    },
    {
        "dir": "cddl/usr.sbin/dwatch/libexec",
        "files": {
            "//cddl/usr.sbin/dwatch/libexec:chmod": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:coredump": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:dtmalloc": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:errno": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:hang": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:io": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:ip": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:jail": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:kill": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:lock": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:mib": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:namei": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:nanosleep": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:open": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:priv": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:proc": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:rw": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:sched": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:sendrecv": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:slow": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:systop": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:tcp": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:udp": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:udplite": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:vop_create": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:vop_readdir": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:vop_rename": "usr/libexec/dwatch:444",
            "//cddl/usr.sbin/dwatch/libexec:vop_symlink": "usr/libexec/dwatch:444",
        },
        "links": [
            "usr/libexec/dwatch/fchmodat:usr/libexec/dwatch/chmod",
            "usr/libexec/dwatch/lchmod:usr/libexec/dwatch/chmod",
            "usr/libexec/dwatch/coredump-top:usr/libexec/dwatch/coredump",
            "usr/libexec/dwatch/dtmalloc-top:usr/libexec/dwatch/dtmalloc",
            "usr/libexec/dwatch/errno-EACCES:usr/libexec/dwatch/errno",
            "usr/libexec/dwatch/errno-ECAPMODE:usr/libexec/dwatch/errno",
            "usr/libexec/dwatch/errno-ENOENT:usr/libexec/dwatch/errno",
            "usr/libexec/dwatch/errno-ENOTCAPABLE:usr/libexec/dwatch/errno",
            "usr/libexec/dwatch/errno-EPERM:usr/libexec/dwatch/errno",
            "usr/libexec/dwatch/hang-top:usr/libexec/dwatch/hang",
            "usr/libexec/dwatch/io-done:usr/libexec/dwatch/io",
            "usr/libexec/dwatch/io-slow:usr/libexec/dwatch/io",
            "usr/libexec/dwatch/io-start:usr/libexec/dwatch/io",
            "usr/libexec/dwatch/ip-receive:usr/libexec/dwatch/ip",
            "usr/libexec/dwatch/ip-send:usr/libexec/dwatch/ip",
            "usr/libexec/dwatch/jail-attach:usr/libexec/dwatch/jail",
            "usr/libexec/dwatch/jail-get:usr/libexec/dwatch/jail",
            "usr/libexec/dwatch/jail-remove:usr/libexec/dwatch/jail",
            "usr/libexec/dwatch/jail-set:usr/libexec/dwatch/jail",
            "usr/libexec/dwatch/lock-adaptive:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-block:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-lockmgr:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-rw:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-spin:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-sx:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/lock-thread:usr/libexec/dwatch/lock",
            "usr/libexec/dwatch/tcp-retransmit:usr/libexec/dwatch/mib",
            "usr/libexec/dwatch/namei-enoent:usr/libexec/dwatch/namei",
            "usr/libexec/dwatch/namei-entry:usr/libexec/dwatch/namei",
            "usr/libexec/dwatch/namei-failure:usr/libexec/dwatch/namei",
            "usr/libexec/dwatch/openat:usr/libexec/dwatch/open",
            "usr/libexec/dwatch/priv-err:usr/libexec/dwatch/priv",
            "usr/libexec/dwatch/priv-ok:usr/libexec/dwatch/priv",
            "usr/libexec/dwatch/proc-create:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-exec:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-exec-failure:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-exec-success:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-exit:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-signal:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-signal-clear:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-signal-discard:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-signal-fatal:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-signal-send:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/proc-status:usr/libexec/dwatch/proc",
            "usr/libexec/dwatch/read:usr/libexec/dwatch/rw",
            "usr/libexec/dwatch/write:usr/libexec/dwatch/rw",
            "usr/libexec/dwatch/sched-change-pri:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-cpu:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-dequeue:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-enqueue:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-exec:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-latency:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-lend-pri:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-load-change:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-off-cpu:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-on-cpu:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-preempt:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-pri:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-queue:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-remain-cpu:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-sleep:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-surrender:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-tick:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/sched-wakeup:usr/libexec/dwatch/sched",
            "usr/libexec/dwatch/recv:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/recvfrom:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/recvmsg:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/send:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/sendmsg:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/sendto:usr/libexec/dwatch/sendrecv",
            "usr/libexec/dwatch/slow-fsync:usr/libexec/dwatch/slow",
            "usr/libexec/dwatch/slow-open:usr/libexec/dwatch/slow",
            "usr/libexec/dwatch/slow-read:usr/libexec/dwatch/slow",
            "usr/libexec/dwatch/slow-syscall:usr/libexec/dwatch/slow",
            "usr/libexec/dwatch/slow-write:usr/libexec/dwatch/slow",
            "usr/libexec/dwatch/tcp-accept:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-accept-established:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-accept-refused:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-connect:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-connect-established:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-connect-refused:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-connect-request:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-established:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-init:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-io:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-receive:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-refused:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-send:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-state-change:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/tcp-status:usr/libexec/dwatch/tcp",
            "usr/libexec/dwatch/udp-receive:usr/libexec/dwatch/udp",
            "usr/libexec/dwatch/udp-send:usr/libexec/dwatch/udp",
            "usr/libexec/dwatch/udplite-receive:usr/libexec/dwatch/udplite",
            "usr/libexec/dwatch/udplite-send:usr/libexec/dwatch/udplite",
            "usr/libexec/dwatch/vop_lookup:usr/libexec/dwatch/vop_create",
            "usr/libexec/dwatch/vop_mkdir:usr/libexec/dwatch/vop_create",
            "usr/libexec/dwatch/vop_mknod:usr/libexec/dwatch/vop_create",
            "usr/libexec/dwatch/vop_remove:usr/libexec/dwatch/vop_create",
            "usr/libexec/dwatch/vop_rmdir:usr/libexec/dwatch/vop_create",
        ],
    },
    {
        "dir": "cddl/lib/drti",
        "files": {
            "//cddl/lib/drti:drti.o": "usr/lib/dtrace:444",
        },
    },
]
