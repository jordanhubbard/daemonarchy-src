"""Install layouts of the krb5/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    # review: INCS profile.h not found (generated?)
    {
        "dir": "krb5/include",
        "files": {
            "//crypto/krb5:src/include/gssapi.h": "usr/include:444",
            "//crypto/krb5:src/include/kdb.h": "usr/include:444",
            "//crypto/krb5:src/include/krad.h": "usr/include:444",
            "//crypto/krb5:src/include/krb5.h": "usr/include:444",
        },
    },
    {
        "dir": "krb5/lib/crypto",
        "files": {
            "//krb5/lib/crypto:libk5crypto.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libk5crypto.so:libk5crypto.so.122",
        ],
    },
    # review: INCS token ${GENI}
    {
        "dir": "krb5/lib/gssapi",
        "files": {
            "//krb5/lib/gssapi:libgssapi_krb5.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libgssapi_krb5.so:libgssapi_krb5.so.122",
        ],
    },
    # review: INCS token ${GENI}
    {
        "dir": "krb5/lib/kadm5clnt",
        "files": {
            "//crypto/krb5:src/lib/kadm5/admin.h": "usr/include/kadm5:444",
            "//krb5/lib/kadm5clnt:libkadm5clnt_mit.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkadm5clnt_mit.so:libkadm5clnt_mit.so.122",
        ],
    },
    {
        "dir": "krb5/lib/kadm5srv",
        "files": {
            "//krb5/lib/kadm5srv:libkadm5srv_mit.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkadm5srv_mit.so:libkadm5srv_mit.so.122",
        ],
    },
    {
        "dir": "krb5/lib/kdb",
        "files": {
            "//krb5/lib/kdb:libkdb5.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkdb5.so:libkdb5.so.122",
        ],
    },
    {
        "dir": "krb5/lib/krad",
        "files": {
            "//krb5/lib/krad:libkrad.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkrad.so:libkrad.so.122",
        ],
    },
    {
        "dir": "krb5/lib/krb5",
        "files": {
            "//krb5/lib/krb5:libkrb5.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkrb5.so:libkrb5.so.122",
        ],
    },
    {
        "dir": "krb5/lib/rpc",
        "files": {
            "//krb5/lib/rpc:libgssrpc.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libgssrpc.so:libgssrpc.so.122",
        ],
    },
    {
        "dir": "krb5/libexec/kadmind",
        "files": {
            "//krb5/libexec/kadmind:kadmind": "usr/libexec:555",
        },
        "man": [
            "//crypto/heimdal:kadmin/kadmind.8",
        ],
    },
    # review: man page krb5kdc.8 not found (generated?)
    {
        "dir": "krb5/libexec/kdc",
        "files": {
            "//krb5/libexec/kdc:krb5kdc": "usr/libexec:555",
        },
    },
    # review: man page kprop.8 not found (generated?)
    {
        "dir": "krb5/libexec/kprop",
        "files": {
            "//krb5/libexec/kprop:kprop": "usr/libexec:555",
        },
    },
    # review: man page kpropd.8 not found (generated?)
    {
        "dir": "krb5/libexec/kpropd",
        "files": {
            "//krb5/libexec/kpropd:kpropd": "usr/libexec:555",
        },
    },
    # review: man page kproplog.8 not found (generated?)
    {
        "dir": "krb5/libexec/kproplog",
        "files": {
            "//krb5/libexec/kproplog:kproplog": "usr/libexec:555",
        },
    },
    {
        "dir": "krb5/plugins/audit",
        "files": {
            "//krb5/plugins/audit:kdc_j_encode.so.122": "usr/lib/krb5/plugins/audit:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/audit/kdc_j_encode.so:kdc_j_encode.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/k5tls",
        "files": {
            "//krb5/plugins/k5tls:k5tls.so.122": "usr/lib/krb5/plugins/tls:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/tls/k5tls.so:k5tls.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/kdb/db2",
        "files": {
            "//krb5/plugins/kdb/db2:db2.so.122": "usr/lib/krb5/plugins/kdb:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/kdb/db2.so:db2.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/preauth/otp",
        "files": {
            "//krb5/plugins/preauth/otp:otp.so.122": "usr/lib/krb5/plugins/preauth:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/preauth/otp.so:otp.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/preauth/pkinit",
        "files": {
            "//krb5/plugins/preauth/pkinit:pkinit.so.122": "usr/lib/krb5/plugins/preauth:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/preauth/pkinit.so:pkinit.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/preauth/spake",
        "files": {
            "//krb5/plugins/preauth/spake:spake.so.122": "usr/lib/krb5/plugins/preauth:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/preauth/spake.so:spake.so.122",
        ],
    },
    {
        "dir": "krb5/plugins/preauth/test",
        "files": {
            "//krb5/plugins/preauth/test:test.so.122": "usr/lib/krb5/plugins/preauth:444",
        },
        "symlinks": [
            "usr/lib/krb5/plugins/preauth/test.so:test.so.122",
        ],
    },
    {
        "dir": "krb5/usr.bin/gss-client",
        "files": {
            "//krb5/usr.bin/gss-client:gss-client": "usr/bin:555",
        },
    },
    # review: script k5srvutil.sh not found
    # review: man page kadmin.1 not found (generated?)
    # review: man page k5srvutil.1 not found (generated?)
    {
        "dir": "krb5/usr.bin/kadmin",
        "files": {
            "//krb5/usr.bin/kadmin:kadmin": "usr/bin:555",
        },
        "mlinks": [
            "kadmin.1 kadmin.local.8",
        ],
    },
    {
        "dir": "krb5/usr.bin/kdestroy",
        "files": {
            "//krb5/usr.bin/kdestroy:kdestroy": "usr/bin:555",
        },
        "man": [
            "//crypto/heimdal:kuser/kdestroy.1",
        ],
    },
    {
        "dir": "krb5/usr.bin/kinit",
        "files": {
            "//krb5/usr.bin/kinit:kinit": "usr/bin:555",
        },
        "man": [
            "//crypto/heimdal:kuser/kinit.1",
        ],
    },
    {
        "dir": "krb5/usr.bin/klist",
        "files": {
            "//krb5/usr.bin/klist:klist": "usr/bin:555",
        },
        "man": [
            "//crypto/heimdal:kuser/klist.1",
        ],
    },
    {
        "dir": "krb5/usr.bin/kpasswd",
        "files": {
            "//krb5/usr.bin/kpasswd:kpasswd": "usr/bin:555",
        },
        "man": [
            "//crypto/heimdal:kpasswd/kpasswd.1",
        ],
    },
    # review: man page ksu.1 not found (generated?)
    # review: conditional BINMODE
    {
        "dir": "krb5/usr.bin/ksu",
        "files": {
            "//krb5/usr.bin/ksu:ksu": "usr/bin:555",
        },
    },
    {
        "dir": "krb5/usr.bin/kswitch",
        "files": {
            "//krb5/usr.bin/kswitch:kswitch": "usr/bin:555",
        },
        "man": [
            "//crypto/heimdal:kuser/kswitch.1",
        ],
    },
    # review: man page ktutil.1 not found (generated?)
    {
        "dir": "krb5/usr.bin/ktutil",
        "files": {
            "//krb5/usr.bin/ktutil:ktutil": "usr/bin:555",
        },
    },
    # review: man page kvno.1 not found (generated?)
    {
        "dir": "krb5/usr.bin/kvno",
        "files": {
            "//krb5/usr.bin/kvno:kvno": "usr/bin:555",
        },
    },
    # review: man page sclient.1 not found (generated?)
    {
        "dir": "krb5/usr.bin/sclient",
        "files": {
            "//krb5/usr.bin/sclient:sclient": "usr/bin:555",
        },
    },
    {
        "dir": "krb5/usr.bin/sim_client",
        "files": {
            "//krb5/usr.bin/sim_client:sim_client": "usr/bin:555",
        },
    },
    {
        "dir": "krb5/usr.sbin/gss-server",
        "files": {
            "//krb5/usr.sbin/gss-server:gss-server": "usr/sbin:555",
        },
    },
    {
        "dir": "krb5/usr.sbin/kadmin.local",
        "files": {
            "//krb5/usr.sbin/kadmin.local:kadmin.local": "usr/sbin:555",
        },
    },
    # review: man page kdb5_util.8 not found (generated?)
    {
        "dir": "krb5/usr.sbin/kdb5_util",
        "files": {
            "//krb5/usr.sbin/kdb5_util:kdb5_util": "usr/sbin:555",
        },
    },
    {
        "dir": "krb5/usr.sbin/sim_server",
        "files": {
            "//krb5/usr.sbin/sim_server:sim_server": "usr/sbin:555",
        },
    },
    # review: man page sserver.8 not found (generated?)
    {
        "dir": "krb5/usr.sbin/sserver",
        "files": {
            "//krb5/usr.sbin/sserver:sserver": "usr/sbin:555",
        },
    },
    {
        "dir": "krb5/util/build-tools",
        "files": {
            "//krb5/util/build-tools:krb5-config.sh": "usr/bin:555",
        },
        "renames": {"krb5-config.sh": "krb5-config"},
        "man": [
            "//crypto/heimdal:tools/krb5-config.1",
        ],
    },
    # review: script compile_et not found
    {
        "dir": "krb5/util/compile_et",
        "man": [
            "//crypto/krb5:src/util/et/compile_et.1",
        ],
    },
    {
        "dir": "krb5/util/et",
        "files": {
            "//crypto/krb5:src/util/et/com_err.h": "usr/include:444",
            "//krb5/util/et:libcom_err.so.122": "usr/lib:444",
        },
        "man": [
            "//crypto/krb5:src/util/et/com_err.3",
        ],
        "symlinks": [
            "usr/lib/libcom_err.so:libcom_err.so.122",
        ],
    },
    {
        "dir": "krb5/util/support",
        "files": {
            "//krb5/util/support:libkrb5support.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libkrb5support.so:libkrb5support.so.122",
        ],
    },
    {
        "dir": "krb5/util/verto",
        "files": {
            "//crypto/krb5:src/util/verto/verto-module.h": "usr/include:444",
            "//crypto/krb5:src/util/verto/verto.h": "usr/include:444",
            "//krb5/util/verto:libverto.so.122": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libverto.so:libverto.so.122",
        ],
    },
]
