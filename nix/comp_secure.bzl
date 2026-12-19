"""Install layouts of the secure/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    # review: MANDIR set
    # review: includes ${.CURDIR:H:H:H}/lib/Makefile.inc
    # review: includes man/man${m}/Makefile
    {
        "dir": "secure/lib/libcrypto",
        "files": {
            "//crypto/openssl:include/openssl/aes.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/asn1.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/asn1err.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/asn1t.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/async.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/asyncerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/bio.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/bioerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/blowfish.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/bn.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/bnerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/buffer.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/buffererr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/byteorder.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/camellia.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cast.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cmac.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cmp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cmp_util.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cmperr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cms.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cmserr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/comp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/comperr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/conf.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/conferr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/configuration.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/conftypes.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/core.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/core_dispatch.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/core_names.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/core_object.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/crmf.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/crmferr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/crypto.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cryptoerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cryptoerr_legacy.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ct.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/cterr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/decoder.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/decodererr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/des.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/dh.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/dherr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/dsa.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/dsaerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/dtls1.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/e_os2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/e_ostime.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ebcdic.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ec.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ecdh.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ecdsa.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ecerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/encoder.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/encodererr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/engine.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/engineerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/err.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ess.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/esserr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/evp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/evperr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/fips_names.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/fipskey.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/hmac.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/hpke.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/http.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/httperr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/idea.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/indicator.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/kdf.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/kdferr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/lhash.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/macros.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/md2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/md4.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/md5.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/mdc2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ml_kem.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/modes.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/obj_mac.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/objects.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/objectserr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ocsp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ocsperr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/opensslconf.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/opensslv.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ossl_typ.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/param_build.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/params.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pem.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pem2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pemerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pkcs12.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pkcs12err.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pkcs7.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/pkcs7err.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/prov_ssl.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/proverr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/provider.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/quic.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rand.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/randerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rc2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rc4.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rc5.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ripemd.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rsa.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/rsaerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/safestack.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/seed.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/self_test.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/sha.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/srp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/srtp.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ssl.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ssl2.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ssl3.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/sslerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/sslerr_legacy.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/stack.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/store.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/storeerr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/symhacks.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/thread.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/tls1.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/trace.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ts.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/tserr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/txt_db.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/types.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/ui.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/uierr.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/whrlpool.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/x509.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/x509_vfy.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/x509err.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/x509v3.h": "usr/include/openssl:444",
            "//crypto/openssl:include/openssl/x509v3err.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_digests.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_dsa.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_ec.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_ecx.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_ml_dsa.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_rsa.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_slh_dsa.h": "usr/include/openssl:444",
            "//crypto/openssl:providers/common/include/prov/der_wrap.h": "usr/include/openssl:444",
            "//secure/lib/libcrypto:libcrypto.so.35": "lib:444",
        },
        "symlinks": [
            "usr/lib/libcrypto.so:../../lib/libcrypto.so.35",
        ],
    },
    # review: MANDIR set
    {
        "dir": "secure/lib/libcrypto/engines",
        "files": {
            "//secure/lib/libcrypto/engines:capi.so": "usr/bin:555",
            "//secure/lib/libcrypto/engines:devcrypto.so": "usr/bin:555",
            "//secure/lib/libcrypto/engines:loader_attic.so": "usr/bin:555",
            "//secure/lib/libcrypto/engines:padlock.so": "usr/bin:555",
        },
    },
    # review: MANDIR set
    {
        "dir": "secure/lib/libcrypto/modules",
        "files": {
            "//secure/lib/libcrypto/modules:legacy.so": "usr/bin:555",
        },
    },
    # review: includes ${.CURDIR:H:H:H}/lib/Makefile.inc
    {
        "dir": "secure/lib/libssh",
        "files": {
            "//secure/lib/libssh:libprivatessh.so.5": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libprivatessh.so:libprivatessh.so.5",
        ],
    },
    # review: MANDIR set
    # review: includes ${.CURDIR:H:H:H}/lib/Makefile.inc
    {
        "dir": "secure/lib/libssl",
        "files": {
            "//secure/lib/libssl:libssl.so.35": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/libssl.so:libssl.so.35",
        ],
    },
    {
        "dir": "secure/libexec/sftp-server",
        "files": {
            "//secure/libexec/sftp-server:sftp-server": "usr/libexec:555",
        },
        "man": [
            "//crypto/openssh:sftp-server.8",
        ],
    },
    {
        "dir": "secure/libexec/ssh-keysign",
        "files": {
            "//secure/libexec/ssh-keysign:ssh-keysign": "usr/libexec:4555",
        },
        "man": [
            "//crypto/openssh:ssh-keysign.8",
        ],
    },
    {
        "dir": "secure/libexec/ssh-pkcs11-helper",
        "files": {
            "//secure/libexec/ssh-pkcs11-helper:ssh-pkcs11-helper": "usr/libexec:555",
        },
        "man": [
            "//crypto/openssh:ssh-pkcs11-helper.8",
        ],
    },
    {
        "dir": "secure/libexec/ssh-sk-helper",
        "files": {
            "//secure/libexec/ssh-sk-helper:ssh-sk-helper": "usr/libexec:555",
        },
        "man": [
            "//crypto/openssh:ssh-sk-helper.8",
        ],
    },
    # review: includes ../../krb5/Makefile.inc
    {
        "dir": "secure/libexec/sshd-auth",
        "files": {
            "//secure/libexec/sshd-auth:sshd-auth": "usr/libexec:555",
        },
    },
    # review: includes ../../krb5/Makefile.inc
    {
        "dir": "secure/libexec/sshd-session",
        "files": {
            "//secure/libexec/sshd-session:sshd-session": "usr/libexec:555",
        },
    },
    # review: MANDIR set
    # review: includes Makefile.man
    {
        "dir": "secure/usr.bin/openssl",
        "files": {
            "//secure/usr.bin/openssl:openssl": "usr/bin:555",
        },
    },
    {
        "dir": "secure/usr.bin/scp",
        "files": {
            "//secure/usr.bin/scp:scp": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:scp.1",
        ],
    },
    {
        "dir": "secure/usr.bin/sftp",
        "files": {
            "//secure/usr.bin/sftp:sftp": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:sftp.1",
        ],
    },
    {
        "dir": "secure/usr.bin/ssh",
        "files": {
            "//secure/usr.bin/ssh:ssh": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:ssh.1",
            "//crypto/openssh:ssh_config.5",
        ],
        "mlinks": [
            "ssh.1 slogin.1",
        ],
        "links": [
            "usr/bin/slogin:usr/bin/ssh",
        ],
    },
    {
        "dir": "secure/usr.bin/ssh-add",
        "files": {
            "//secure/usr.bin/ssh-add:ssh-add": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:ssh-add.1",
        ],
    },
    {
        "dir": "secure/usr.bin/ssh-agent",
        "files": {
            "//secure/usr.bin/ssh-agent:ssh-agent": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:ssh-agent.1",
        ],
    },
    {
        "dir": "secure/usr.bin/ssh-keygen",
        "files": {
            "//secure/usr.bin/ssh-keygen:ssh-keygen": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:ssh-keygen.1",
        ],
    },
    {
        "dir": "secure/usr.bin/ssh-keyscan",
        "files": {
            "//secure/usr.bin/ssh-keyscan:ssh-keyscan": "usr/bin:555",
        },
        "man": [
            "//crypto/openssh:ssh-keyscan.1",
        ],
    },
    {
        "dir": "secure/usr.sbin/sshd",
        "files": {
            "//secure/usr.sbin/sshd:sshd": "usr/sbin:555",
        },
        "man": [
            "//crypto/openssh:sshd.8",
            "//crypto/openssh:sshd_config.5",
        ],
    },
]
