"""Install layouts of the libexec/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "libexec/atf/atf-check",
        "files": {
            "//libexec/atf/atf-check:atf-check": "usr/libexec:555",
        },
        "man": [
            "//contrib/atf:atf-sh/atf-check.1",
        ],
    },
    {
        "dir": "libexec/atf/atf-pytest-wrapper",
        "files": {
            "//libexec/atf/atf-pytest-wrapper:atf_pytest_wrapper": "usr/libexec:555",
        },
    },
    {
        "dir": "libexec/atf/atf-sh",
        "files": {
            "//libexec/atf/atf-sh:atf-sh": "usr/libexec:555",
        },
        "man": [
            "//contrib/atf:atf-sh/atf-sh.1",
            "//contrib/atf:atf-sh/atf-sh.3",
        ],
        "mlinks": [
            "atf-sh.3 atf-sh-api.3",
            "atf-sh.3 atf_add_test_case.3",
            "atf-sh.3 atf_check.3",
            "atf-sh.3 atf_check_equal.3",
            "atf-sh.3 atf_config_get.3",
            "atf-sh.3 atf_config_has.3",
            "atf-sh.3 atf_expect_death.3",
            "atf-sh.3 atf_expect_exit.3",
            "atf-sh.3 atf_expect_fail.3",
            "atf-sh.3 atf_expect_pass.3",
            "atf-sh.3 atf_expect_signal.3",
            "atf-sh.3 atf_expect_timeout.3",
            "atf-sh.3 atf_fail.3",
            "atf-sh.3 atf_get.3",
            "atf-sh.3 atf_get_srcdir.3",
            "atf-sh.3 atf_init_test_cases.3",
            "atf-sh.3 atf_pass.3",
            "atf-sh.3 atf_require_kmod.3",
            "atf-sh.3 atf_require_prog.3",
            "atf-sh.3 atf_set.3",
            "atf-sh.3 atf_skip.3",
            "atf-sh.3 atf_test_case.3",
        ],
    },
    {
        "dir": "libexec/atrun",
        "files": {
            "//libexec/atrun:atrun": "usr/libexec:555",
        },
        "man": [
            "//nix:atrun.8",
        ],
    },
    # review: script ${BLOCKLIST_DIR}/libexec/blocklistd-helper not found
    {
        "dir": "libexec/blocklistd-helper",
        "files": {
            "//libexec/blocklistd-helper:blacklistd-helper": "usr/libexec:555",
        },
    },
    {
        "dir": "libexec/bootpd",
        "files": {
            "//libexec/bootpd:bootpd": "usr/libexec:555",
        },
        "man": [
            "//libexec/bootpd:bootptab.5",
            "//libexec/bootpd:bootpd.8",
        ],
        "mlinks": [
            "bootpd.8 bootpgw.8",
        ],
    },
    {
        "dir": "libexec/bootpd/bootpgw",
        "files": {
            "//libexec/bootpd/bootpgw:bootpgw": "usr/libexec:555",
        },
    },
    {
        "dir": "libexec/bootpd/tools/bootpef",
        "files": {
            "//libexec/bootpd/tools/bootpef:bootpef": "usr/sbin:555",
        },
        "man": [
            "//libexec/bootpd/tools/bootpef:bootpef.8",
        ],
    },
    {
        "dir": "libexec/bootpd/tools/bootptest",
        "files": {
            "//libexec/bootpd/tools/bootptest:bootptest": "usr/sbin:555",
        },
        "man": [
            "//libexec/bootpd/tools/bootptest:bootptest.8",
        ],
    },
    {
        "dir": "libexec/comsat",
        "files": {
            "//libexec/comsat:comsat": "usr/libexec:555",
        },
        "man": [
            "//libexec/comsat:comsat.8",
        ],
    },
    {
        "dir": "libexec/dma/dma-mbox-create",
        "files": {
            "//libexec/dma/dma-mbox-create:dma-mbox-create": "usr/libexec:4554",
        },
    },
    {
        "dir": "libexec/dma/dmagent",
        "files": {
            "//libexec/dma/dmagent:dma": "usr/libexec:2555",
            "//libexec/dma/dmagent:mailer.conf": "usr/share/examples/dma:444",
        },
        "man": [
            "//contrib/dma:dma.8",
        ],
        "mlinks": [
            "dma.8 dma.conf.5",
        ],
    },
    {
        "dir": "libexec/fingerd",
        "files": {
            "//libexec/fingerd:fingerd": "usr/libexec:555",
        },
        "man": [
            "//libexec/fingerd:fingerd.8",
        ],
    },
    # review: member fbsd.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member freebsd/kenv.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member freebsd/sys/linker.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member hash.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member jail.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member lfs.so is not a PROG of the Makefile (build tool or test): not installed
    # review: member ucl.so is not a PROG of the Makefile (build tool or test): not installed
    # review: includes ${mod}/Makefile.inc
    {
        "dir": "libexec/flua",
        "files": {
            "//libexec/flua:fbsd.so": "usr/lib/flua:444",
            "//libexec/flua:flua": "usr/libexec:555",
            "//libexec/flua:freebsd/kenv.so": "usr/lib/flua/freebsd:444",
            "//libexec/flua:freebsd/sys/linker.so": "usr/lib/flua/freebsd/sys:444",
            "//libexec/flua:hash.so": "usr/lib/flua:444",
            "//libexec/flua:jail.so": "usr/lib/flua:444",
            "//libexec/flua:lfs.so": "usr/lib/flua:444",
            "//libexec/flua:ucl.so": "usr/lib/flua:444",
            "//libexec/flua:yaml.so": "usr/lib/flua:444",
            "//contrib/lyaml:lib/lyaml/explicit.lua": "usr/share/flua/lyaml:444",
            "//contrib/lyaml:lib/lyaml/functional.lua": "usr/share/flua/lyaml:444",
            "//contrib/lyaml:lib/lyaml/implicit.lua": "usr/share/flua/lyaml:444",
            "//contrib/lyaml:lib/lyaml/init.lua": "usr/share/flua/lyaml:444",
        },
        "man": [
            "//libexec/flua:flua.1",
            "//libexec/flua:libfreebsd/kenv/freebsd.kenv.3lua",
            "//libexec/flua:libfreebsd/sys/linker/freebsd.sys.linker.3lua",
            "//libexec/flua:libhash/hash.3lua",
            "//libexec/flua:libjail/jail.3lua",
        ],
    },
    {
        "dir": "libexec/getty",
        "files": {
            "//libexec/getty:getty": "usr/libexec:555",
        },
        "man": [
            "//libexec/getty:gettytab.5",
            "//libexec/getty:ttys.5",
            "//libexec/getty:getty.8",
        ],
    },
    {
        "dir": "libexec/mail.local",
        "files": {
            "//libexec/mail.local:mail.local": "usr/libexec:555",
        },
        "man": [
            "//contrib/sendmail/mail.local:mail.local.8",
        ],
    },
    {
        "dir": "libexec/makewhatis.local",
        "files": {
            "//libexec/makewhatis.local:makewhatis.local.sh": "usr/libexec:555",
        },
        "renames": {"makewhatis.local.sh": "makewhatis.local"},
        "man": [
            "//libexec/makewhatis.local:makewhatis.local.8",
        ],
    },
    {
        "dir": "libexec/mknetid",
        "files": {
            "//libexec/mknetid:mknetid": "usr/libexec:555",
        },
        "man": [
            "//libexec/mknetid:netid.5",
            "//libexec/mknetid:mknetid.8",
        ],
    },
    {
        "dir": "libexec/nuageinit",
        "files": {
            "//libexec/nuageinit:nuage.lua": "usr/share/flua:444",
            "//libexec/nuageinit:nuageinit": "usr/libexec:555",
        },
        "man": [
            "//libexec/nuageinit:nuageinit.7",
        ],
    },
    {
        "dir": "libexec/nuageinit/tests",
        "tests": ["//libexec/nuageinit/tests:install", "//libexec/nuageinit/tests:data", "usr/tests/libexec/nuageinit"],
    },
    {
        "dir": "libexec/phttpget",
        "files": {
            "//libexec/phttpget:phttpget": "usr/libexec:555",
        },
        "man": [
            "//libexec/phttpget:phttpget.8",
        ],
    },
    {
        "dir": "libexec/pkg-serve",
        "files": {
            "//libexec/pkg-serve:pkg-serve": "usr/libexec:555",
        },
        "man": [
            "//libexec/pkg-serve:pkg-serve.8",
        ],
    },
    {
        "dir": "libexec/pppoed",
        "files": {
            "//libexec/pppoed:pppoed": "usr/libexec:555",
        },
        "man": [
            "//libexec/pppoed:pppoed.8",
        ],
    },
    {
        "dir": "libexec/rbootd",
        "files": {
            "//libexec/rbootd:rbootd": "usr/libexec:555",
        },
        "man": [
            "//libexec/rbootd:rbootd.8",
        ],
    },
    {
        "dir": "libexec/rc",
        "files": {
            "//libexec/rc:netstart": "etc:755",
            "//libexec/rc:network.subr": "etc:644",
            "//libexec/rc:pccard_ether": "etc:755",
            "//libexec/rc:rc": "etc:644",
            "//libexec/rc:rc.bsdextended": "etc:644",
            "//libexec/rc:rc.conf": "etc/defaults:644",
            "//libexec/rc:rc.firewall": "etc:644",
            "//libexec/rc:rc.initdiskless": "etc:644",
            "//libexec/rc:rc.resume": "etc:755",
            "//libexec/rc:rc.shutdown": "etc:644",
            "//libexec/rc:rc.subr": "etc:644",
            "//libexec/rc:rc.suspend": "etc:755",
        },
    },
    {
        "dir": "libexec/revnetgroup",
        "files": {
            "//libexec/revnetgroup:revnetgroup": "usr/libexec:555",
        },
        "man": [
            "//libexec/revnetgroup:revnetgroup.8",
        ],
    },
    {
        "dir": "libexec/rpc.rquotad",
        "files": {
            "//libexec/rpc.rquotad:rpc.rquotad": "usr/libexec:555",
        },
        "man": [
            "//libexec/rpc.rquotad:rpc.rquotad.8",
        ],
    },
    {
        "dir": "libexec/rpc.rstatd",
        "files": {
            "//libexec/rpc.rstatd:rpc.rstatd": "usr/libexec:555",
        },
        "man": [
            "//libexec/rpc.rstatd:rpc.rstatd.8",
        ],
    },
    {
        "dir": "libexec/rpc.rusersd",
        "files": {
            "//libexec/rpc.rusersd:rpc.rusersd": "usr/libexec:555",
        },
        "man": [
            "//libexec/rpc.rusersd:rpc.rusersd.8",
        ],
    },
    {
        "dir": "libexec/rpc.rwalld",
        "files": {
            "//libexec/rpc.rwalld:rpc.rwalld": "usr/libexec:555",
        },
        "man": [
            "//libexec/rpc.rwalld:rpc.rwalld.8",
        ],
    },
    {
        "dir": "libexec/rpc.sprayd",
        "files": {
            "//libexec/rpc.sprayd:rpc.sprayd": "usr/libexec:555",
        },
        "man": [
            "//libexec/rpc.sprayd:rpc.sprayd.8",
        ],
    },
    # review: includes ${RTLD_ELF_DIR}/${RTLD_ARCH}/Makefile.inc
    # review: PROG ['ld-elf.so.1'] has no member
    {
        "dir": "libexec/rtld-elf",
        "man": [
            "//libexec/rtld-elf:rtld.1",
        ],
        "mlinks": [
            "rtld.1 ld-elf.so.1.1",
            "rtld.1 ld.so.1",
        ],
        "symlinks": [
            "usr/libexec/ld-elf.so.1:../../libexec/ld-elf.so.1",
        ],
    },
    {
        "dir": "libexec/save-entropy",
        "files": {
            "//libexec/save-entropy:save-entropy.sh": "usr/libexec:555",
        },
        "renames": {"save-entropy.sh": "save-entropy"},
        "man": [
            "//libexec/save-entropy:save-entropy.8",
        ],
    },
    {
        "dir": "libexec/smrsh",
        "files": {
            "//libexec/smrsh:smrsh": "usr/libexec:555",
        },
        "man": [
            "//contrib/sendmail/smrsh:smrsh.8",
        ],
    },
    {
        "dir": "libexec/talkd",
        "files": {
            "//libexec/talkd:ntalkd": "usr/libexec:555",
        },
        "man": [
            "//libexec/talkd:talkd.8",
        ],
    },
    {
        "dir": "libexec/tcpd",
        "files": {
            "//libexec/tcpd:tcpd": "usr/libexec:555",
        },
        "man": [
            "//contrib/tcp_wrappers:tcpd.8",
        ],
    },
    {
        "dir": "libexec/tftp-proxy",
        "files": {
            "//libexec/tftp-proxy:tftp-proxy": "usr/libexec:555",
        },
        "man": [
            "//contrib/pf/tftp-proxy:tftp-proxy.8",
        ],
    },
    {
        "dir": "libexec/tftpd",
        "files": {
            "//libexec/tftpd:tftpd": "usr/libexec:555",
        },
        "man": [
            "//libexec/tftpd:tftpd.8",
        ],
    },
    {
        "dir": "libexec/tftpd/tests",
        "tests": ["//libexec/tftpd/tests:install", "//libexec/tftpd/tests:data", "usr/tests/libexec/tftpd"],
    },
    {
        "dir": "libexec/ulog-helper",
        "files": {
            "//libexec/ulog-helper:ulog-helper": "usr/libexec:4555",
        },
    },
    {
        "dir": "libexec/ypxfr",
        "files": {
            "//libexec/ypxfr:ypxfr": "usr/libexec:555",
        },
        "man": [
            "//libexec/ypxfr:ypxfr.8",
        ],
    },
]
