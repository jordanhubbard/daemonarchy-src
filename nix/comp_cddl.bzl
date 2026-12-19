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
    # review: man page zfs.8 not found (generated?)
    # review: man page zfs-allow.8 not found (generated?)
    # review: man page zfs-bookmark.8 not found (generated?)
    # review: man page zfs-clone.8 not found (generated?)
    # review: man page zfs-create.8 not found (generated?)
    # review: man page zfs-destroy.8 not found (generated?)
    # review: man page zfs-diff.8 not found (generated?)
    # review: man page zfs-hold.8 not found (generated?)
    # review: man page zfs-jail.8 not found (generated?)
    # review: man page zfs-list.8 not found (generated?)
    # review: man page zfs-load-key.8 not found (generated?)
    # review: man page zfs-mount.8 not found (generated?)
    # review: man page zfs-program.8 not found (generated?)
    # review: man page zfs-project.8 not found (generated?)
    # review: man page zfs-promote.8 not found (generated?)
    # review: man page zfs-receive.8 not found (generated?)
    # review: man page zfs-rename.8 not found (generated?)
    # review: man page zfs-rewrite.8 not found (generated?)
    # review: man page zfs-rollback.8 not found (generated?)
    # review: man page zfs-send.8 not found (generated?)
    # review: man page zfs-set.8 not found (generated?)
    # review: man page zfs-share.8 not found (generated?)
    # review: man page zfs-snapshot.8 not found (generated?)
    # review: man page zfs-upgrade.8 not found (generated?)
    # review: man page zfs-userspace.8 not found (generated?)
    # review: man page zfs-wait.8 not found (generated?)
    # review: man page zfsconcepts.7 not found (generated?)
    # review: man page zfsprops.7 not found (generated?)
    {
        "dir": "cddl/sbin/zfs",
        "files": {
            "//cddl/sbin/zfs:zfs": "sbin:555",
        },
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
    # review: man page spl.4 not found (generated?)
    # review: man page vdevprops.7 not found (generated?)
    # review: man page zfs.4 not found (generated?)
    # review: man page zpool.8 not found (generated?)
    # review: man page zpool-add.8 not found (generated?)
    # review: man page zpool-attach.8 not found (generated?)
    # review: man page zpool-checkpoint.8 not found (generated?)
    # review: man page zpool-clear.8 not found (generated?)
    # review: man page zpool-create.8 not found (generated?)
    # review: man page zpool-destroy.8 not found (generated?)
    # review: man page zpool-detach.8 not found (generated?)
    # review: man page zpool-ddtprune.8 not found (generated?)
    # review: man page zpool-events.8 not found (generated?)
    # review: man page zpool-export.8 not found (generated?)
    # review: man page zpool-features.7 not found (generated?)
    # review: man page zpool-get.8 not found (generated?)
    # review: man page zpool-history.8 not found (generated?)
    # review: man page zpool-import.8 not found (generated?)
    # review: man page zpool-initialize.8 not found (generated?)
    # review: man page zpool-iostat.8 not found (generated?)
    # review: man page zpool-labelclear.8 not found (generated?)
    # review: man page zpool-list.8 not found (generated?)
    # review: man page zpool-offline.8 not found (generated?)
    # review: man page zpool-prefetch.8 not found (generated?)
    # review: man page zpool-reguid.8 not found (generated?)
    # review: man page zpool-remove.8 not found (generated?)
    # review: man page zpool-reopen.8 not found (generated?)
    # review: man page zpool-replace.8 not found (generated?)
    # review: man page zpool-resilver.8 not found (generated?)
    # review: man page zpool-scrub.8 not found (generated?)
    # review: man page zpool-split.8 not found (generated?)
    # review: man page zpool-status.8 not found (generated?)
    # review: man page zpool-sync.8 not found (generated?)
    # review: man page zpool-trim.8 not found (generated?)
    # review: man page zpool-upgrade.8 not found (generated?)
    # review: man page zpool-wait.8 not found (generated?)
    # review: man page zpoolconcepts.7 not found (generated?)
    # review: man page zpoolprops.7 not found (generated?)
    {
        "dir": "cddl/sbin/zpool",
        "files": {
            "//cddl/sbin/zpool:zpool": "sbin:555",
        },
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
    # review: man page zinject.8 not found (generated?)
    # review: INCS zinject.h not found (generated?)
    {
        "dir": "cddl/usr.bin/zinject",
        "files": {
            "//cddl/usr.bin/zinject:zinject": "usr/bin:555",
        },
    },
    # review: man page zstream.8 not found (generated?)
    # review: INCS zstream.h not found (generated?)
    {
        "dir": "cddl/usr.bin/zstream",
        "files": {
            "//cddl/usr.bin/zstream:zstream": "usr/bin:555",
        },
        "mlinks": [
            "zstream.8 zstreamdump.8",
        ],
        "symlinks": [
            "usr/bin/zstreamdump:zstream",
        ],
    },
    # review: man page ztest.1 not found (generated?)
    {
        "dir": "cddl/usr.bin/ztest",
        "files": {
            "//cddl/usr.bin/ztest:ztest": "usr/bin:555",
        },
    },
    # review: man page zpool_influxdb.8 not found (generated?)
    {
        "dir": "cddl/usr.libexec/zpool_influxdb",
        "files": {
            "//cddl/usr.libexec/zpool_influxdb:zpool_influxdb": "usr/libexec/zfs:555",
        },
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
    # review: man page zdb.8 not found (generated?)
    # review: INCS zdb.h not found (generated?)
    {
        "dir": "cddl/usr.sbin/zdb",
        "files": {
            "//cddl/usr.sbin/zdb:zdb": "usr/sbin:555",
        },
    },
    # review: man page zhack.1 not found (generated?)
    {
        "dir": "cddl/usr.sbin/zhack",
        "files": {
            "//cddl/usr.sbin/zhack:zhack": "usr/sbin:555",
        },
    },
]
