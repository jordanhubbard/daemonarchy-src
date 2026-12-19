"""CFLAGS of secure/ssh.mk (default options), shared by secure/lib/libssh and the OpenSSH programs.

ssh.mk: -I${SSHDIR} -I${SSHDIR}/openbsd-compat/include -include ssh_namespace.h; MK_KERBEROS_SUPPORT (on) -include
krb5_config.h (MK_MITKRB5 is on, so no -DHEIMDAL=1); -DXAUTH_PATH with LOCALBASE /usr/local; MK_LDNS (on) -DHAVE_LDNS=1;
MK_TCP_WRAPPERS (on) -DLIBWRAP=1; MK_USB (on) -include sk_config.h; -DOPENSSL_API_COMPAT=0x10100000L. WARNS?=0 is "-w".
"""

SSH_COPTS = [
    "-w",
    "-Icrypto/openssh",
    "-Icrypto/openssh/openbsd-compat/include",
    "-include",
    "ssh_namespace.h",
    "-include",
    "krb5_config.h",
    "-DXAUTH_PATH=\\\"/usr/local/bin/xauth\\\"",
    "-DHAVE_LDNS=1",
    "-DLIBWRAP=1",
    "-include",
    "sk_config.h",
    "-DOPENSSL_API_COMPAT=0x10100000L",
]

# SKSRCS and SFTP_CLIENT_SRCS of ssh.mk, as labels.
SKSRCS = ["//crypto/openssh:ssh-sk-client.c"]
SFTP_CLIENT_SRCS = [
    "//crypto/openssh:sftp-common.c",
    "//crypto/openssh:sftp-client.c",
    "//crypto/openssh:sftp-glob.c",
    "//crypto/openssh:ssherr-nolibcrypto.c",
]
