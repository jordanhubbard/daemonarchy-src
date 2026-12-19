"""Install layouts of the usr.sbin/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "usr.sbin/ac",
        "files": {
            "//usr.sbin/ac:ac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ac:ac.8",
        ],
    },
    {
        "dir": "usr.sbin/accton",
        "files": {
            "//usr.sbin/accton:accton": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/accton:accton.8",
        ],
    },
    # review: includes ${.CURDIR:H:H}/Makefile.inc
    {
        "dir": "usr.sbin/acpi/acpiconf",
        "files": {
            "//usr.sbin/acpi/acpiconf:acpiconf": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/acpi/acpiconf:acpiconf.8",
        ],
    },
    # review: includes ${.CURDIR:H:H}/Makefile.inc
    {
        "dir": "usr.sbin/acpi/acpidb",
        "files": {
            "//usr.sbin/acpi/acpidb:acpidb": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/acpi/acpidb:acpidb.8",
        ],
    },
    # review: includes ${.CURDIR:H:H}/Makefile.inc
    {
        "dir": "usr.sbin/acpi/acpidump",
        "files": {
            "//usr.sbin/acpi/acpidump:acpidump": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/acpi/acpidump:acpidump.8",
        ],
    },
    # review: includes ${.CURDIR:H:H}/Makefile.inc
    {
        "dir": "usr.sbin/acpi/einj",
        "files": {
            "//usr.sbin/acpi/einj:einj": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/acpi/einj:einj.8",
        ],
    },
    # review: includes ${.CURDIR:H:H}/Makefile.inc
    {
        "dir": "usr.sbin/acpi/iasl",
        "files": {
            "//usr.sbin/acpi/iasl:iasl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/acpi/iasl:iasl.8",
        ],
    },
    {
        "dir": "usr.sbin/adduser",
        "files": {
            "//usr.sbin/adduser:adduser.sh": "usr/sbin:555",
            "//usr.sbin/adduser:rmuser.sh": "usr/sbin:555",
        },
        "renames": {"adduser.sh": "adduser", "rmuser.sh": "rmuser"},
        "man": [
            "//usr.sbin/adduser:adduser.conf.5",
            "//usr.sbin/adduser:adduser.8",
            "//usr.sbin/adduser:rmuser.8",
        ],
    },
    {
        "dir": "usr.sbin/apm",
        "files": {
            "//usr.sbin/apm:apm": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/apm:apm.8",
        ],
    },
    {
        "dir": "usr.sbin/arp",
        "files": {
            "//usr.sbin/arp:arp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/arp:arp.4",
            "//usr.sbin/arp:arp.8",
        ],
    },
    {
        "dir": "usr.sbin/audit",
        "files": {
            "//usr.sbin/audit:audit": "usr/sbin:555",
        },
        "man": [
            "//contrib/openbsm:bin/audit/audit.8",
        ],
    },
    {
        "dir": "usr.sbin/auditd",
        "files": {
            "//usr.sbin/auditd:auditd": "usr/sbin:555",
        },
        "man": [
            "//contrib/openbsm:bin/auditd/auditd.8",
            "//contrib/openbsm:man/audit.log.5",
            "//contrib/openbsm:man/audit_class.5",
            "//contrib/openbsm:man/audit_control.5",
            "//contrib/openbsm:man/audit_event.5",
            "//contrib/openbsm:man/audit_user.5",
            "//contrib/openbsm:man/audit_warn.5",
        ],
    },
    {
        "dir": "usr.sbin/auditdistd",
        "files": {
            "//usr.sbin/auditdistd:auditdistd": "usr/sbin:555",
        },
        "man": [
            "//contrib/openbsm:bin/auditdistd/auditdistd.8",
            "//contrib/openbsm:bin/auditdistd/auditdistd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/auditreduce",
        "files": {
            "//usr.sbin/auditreduce:auditreduce": "usr/sbin:555",
        },
        "man": [
            "//contrib/openbsm:bin/auditreduce/auditreduce.1",
        ],
    },
    {
        "dir": "usr.sbin/authpf",
        "files": {
            "//usr.sbin/authpf:authpf": "usr/sbin:6555",
        },
        "man": [
            "//contrib/pf/authpf:authpf.8",
        ],
        "mlinks": [
            "authpf.8 authpf-noip.8",
        ],
        "links": [
            "usr/sbin/authpf-noip:usr/sbin/authpf",
        ],
    },
    {
        "dir": "usr.sbin/autofs",
        "files": {
            "//usr.sbin/autofs:automountd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/autofs:automount.8",
            "//usr.sbin/autofs:automountd.8",
            "//usr.sbin/autofs:autounmountd.8",
            "//usr.sbin/autofs:auto_master.5",
        ],
        "links": [
            "usr/sbin/automount:usr/sbin/automountd",
            "usr/sbin/autounmountd:usr/sbin/automountd",
        ],
    },
    # review: includes ${MACHINE_CPUARCH}/Makefile.inc
    {
        "dir": "usr.sbin/bhyve",
        "files": {
            "//usr.sbin/bhyve:bhyve": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bhyve:bhyve.8",
            "//usr.sbin/bhyve:bhyve_config.5",
        ],
    },
    {
        "dir": "usr.sbin/bhyve/kbdlayout",
        "files": {
            "//usr.sbin/bhyve/kbdlayout:am": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:be": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:be_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:bg_bds": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:bg_phonetic": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:br": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:br_noacc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:centraleuropean": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ch": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ch-fr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ch-fr_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ch_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ch_macbook_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:cz": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:de": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:de_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:de_noacc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:default": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:dk": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:dk_macbook": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ee": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:es": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:es_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:es_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fi": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fr_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fr_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fr_dvorak_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:fr_macbook": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:gr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:gr_101_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:gr_elot_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:hr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:hu_101": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:hu_102": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:is": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:is_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:it": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:jp": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:jp_capsctrl": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:kz_io": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:kz_kst": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:latinamerican": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:latinamerican_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:lt": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:nl": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:no": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:no_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:nordic_asus-eee": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:pl_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:pt": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:pt_acc": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ru": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ru_shift": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ru_win": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:se": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:si": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:tr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:tr_f": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ua": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:ua_shift_alt": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:uk": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:uk_capsctrl": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:uk_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:uk_macbook": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_dvorak": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_dvorakl": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_dvorakp": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_dvorakr": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_dvorakx": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_emacs": "usr/share/bhyve/kbdlayout:444",
            "//usr.sbin/bhyve/kbdlayout:us_unix": "usr/share/bhyve/kbdlayout:444",
        },
    },
    {
        "dir": "usr.sbin/bhyve/slirp",
        "files": {
            "//usr.sbin/bhyve/slirp:bhyve-slirp-helper": "usr/libexec:555",
        },
    },
    # review: includes ${MACHINE_CPUARCH}/Makefile.inc
    {
        "dir": "usr.sbin/bhyvectl",
        "files": {
            "//usr.sbin/bhyvectl:bhyvectl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bhyvectl:bhyvectl.8",
        ],
    },
    {
        "dir": "usr.sbin/bhyveload",
        "files": {
            "//usr.sbin/bhyveload:bhyveload": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bhyveload:bhyveload.8",
        ],
    },
    {
        "dir": "usr.sbin/binmiscctl",
        "files": {
            "//usr.sbin/binmiscctl:binmiscctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/binmiscctl:binmiscctl.8",
        ],
    },
    {
        "dir": "usr.sbin/blacklistctl",
        "files": {
            "//usr.sbin/blacklistctl:blacklistctl": "usr/sbin:555",
        },
        "man": [
            "//contrib/blocklist/bin:blacklistctl.8",
        ],
    },
    {
        "dir": "usr.sbin/blacklistd",
        "files": {
            "//usr.sbin/blacklistd:blacklistd": "usr/sbin:555",
        },
        "man": [
            "//contrib/blocklist/bin:blacklistd.8",
            "//contrib/blocklist/bin:blacklistd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/blocklistctl",
        "files": {
            "//usr.sbin/blocklistctl:blocklistctl": "usr/sbin:555",
        },
        "man": [
            "//contrib/blocklist/bin:blocklistctl.8",
        ],
    },
    {
        "dir": "usr.sbin/blocklistd",
        "files": {
            "//usr.sbin/blocklistd:blocklistd": "usr/sbin:555",
        },
        "man": [
            "//contrib/blocklist/bin:blocklistd.8",
            "//contrib/blocklist/bin:blocklistd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/ath3kfw",
        "files": {
            "//usr.sbin/bluetooth/ath3kfw:ath3kfw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/ath3kfw:ath3kfw.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/bcmfw",
        "files": {
            "//usr.sbin/bluetooth/bcmfw:bcmfw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/bcmfw:bcmfw.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/bluetooth-config",
        "files": {
            "//usr.sbin/bluetooth/bluetooth-config:bluetooth-config.sh": "usr/sbin:555",
        },
        "renames": {"bluetooth-config.sh": "bluetooth-config"},
        "man": [
            "//usr.sbin/bluetooth/bluetooth-config:bluetooth-config.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/bthidcontrol",
        "files": {
            "//usr.sbin/bluetooth/bthidcontrol:bthidcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/bthidcontrol:bthidcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/bthidd",
        "files": {
            "//usr.sbin/bluetooth/bthidd:bthidd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/bthidd:bthidd.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/btpand",
        "files": {
            "//usr.sbin/bluetooth/btpand:btpand": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/btpand:btpand.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/hccontrol",
        "files": {
            "//usr.sbin/bluetooth/hccontrol:hccontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/hccontrol:hccontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/hcsecd",
        "files": {
            "//usr.sbin/bluetooth/hcsecd:hcsecd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/hcsecd:hcsecd.8",
            "//usr.sbin/bluetooth/hcsecd:hcsecd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/iwmbtfw",
        "files": {
            "//usr.sbin/bluetooth/iwmbtfw:iwmbtfw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/iwmbtfw:iwmbtfw.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/l2control",
        "files": {
            "//usr.sbin/bluetooth/l2control:l2control": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/l2control:l2control.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/l2ping",
        "files": {
            "//usr.sbin/bluetooth/l2ping:l2ping": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/l2ping:l2ping.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/rfcomm_pppd",
        "files": {
            "//usr.sbin/bluetooth/rfcomm_pppd:rfcomm_pppd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/rfcomm_pppd:rfcomm_pppd.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/rtlbtfw",
        "files": {
            "//usr.sbin/bluetooth/rtlbtfw:rtlbtfw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/rtlbtfw:rtlbtfw.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/sdpcontrol",
        "files": {
            "//usr.sbin/bluetooth/sdpcontrol:sdpcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/sdpcontrol:sdpcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/bluetooth/sdpd",
        "files": {
            "//usr.sbin/bluetooth/sdpd:sdpd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bluetooth/sdpd:sdpd.8",
        ],
    },
    {
        "dir": "usr.sbin/boot0cfg",
        "files": {
            "//usr.sbin/boot0cfg:boot0cfg": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/boot0cfg:boot0cfg.8",
        ],
    },
    {
        "dir": "usr.sbin/bootparamd/bootparamd",
        "files": {
            "//usr.sbin/bootparamd/bootparamd:bootparamd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bootparamd/bootparamd:bootparams.5",
            "//usr.sbin/bootparamd/bootparamd:bootparamd.8",
        ],
    },
    {
        "dir": "usr.sbin/bootparamd/callbootd",
        "files": {
            "//usr.sbin/bootparamd/callbootd:callbootd": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/boottrace",
        "files": {
            "//usr.sbin/boottrace:boottrace": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/boottrace:boottrace.8",
        ],
    },
    # review: FILES FreeBSD-base.conf not found (generated?)
    {
        "dir": "usr.sbin/bsdinstall",
        "files": {
            "//usr.sbin/bsdinstall:bsdinstall": "usr/sbin:555",
            "//usr.sbin/bsdinstall:startbsdinstall": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/bsdinstall:bsdinstall.8",
        ],
    },
    {
        "dir": "usr.sbin/bsdinstall/distextract",
        "files": {
            "//usr.sbin/bsdinstall/distextract:distextract": "usr/libexec/bsdinstall:555",
        },
    },
    {
        "dir": "usr.sbin/bsdinstall/distfetch",
        "files": {
            "//usr.sbin/bsdinstall/distfetch:distfetch": "usr/libexec/bsdinstall:555",
        },
    },
    {
        "dir": "usr.sbin/bsdinstall/partedit",
        "files": {
            "//usr.sbin/bsdinstall/partedit:partedit": "usr/libexec/bsdinstall:555",
        },
        "man": [
            "//usr.sbin/bsdinstall/partedit:sade.8",
        ],
        "links": [
            "usr/libexec/bsdinstall/autopart:usr/libexec/bsdinstall/partedit",
            "usr/libexec/bsdinstall/scriptedpart:usr/libexec/bsdinstall/partedit",
        ],
        "symlinks": [
            "usr/sbin/sade:../libexec/bsdinstall/partedit",
        ],
    },
    {
        "dir": "usr.sbin/bsdinstall/runconsoles",
        "files": {
            "//usr.sbin/bsdinstall/runconsoles:runconsoles": "usr/libexec/bsdinstall:555",
        },
    },
    # review: script pkgbase not found
    {
        "dir": "usr.sbin/bsdinstall/scripts",
        "files": {
            "//usr.sbin/bsdinstall/scripts:adduser": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:auto": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:bootconfig": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:checksum": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:config": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:docsinstall": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:entropy": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:fetchmissingdists": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:finalconfig": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:firmware": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:hardening": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:hostname": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:jail": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:keymap": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:mirrorselect": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:mount": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:mount_aux": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:netconfig": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:netconfig_ipv4": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:netconfig_ipv6": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:rootpass": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:script": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:services": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:time": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:umount": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:wlanconfig": "usr/libexec/bsdinstall:555",
            "//usr.sbin/bsdinstall/scripts:zfsboot": "usr/libexec/bsdinstall:555",
        },
    },
    {
        "dir": "usr.sbin/bsnmpd/bsnmpd",
        "files": {
            "//usr.sbin/bsnmpd/bsnmpd:bsnmpd": "usr/sbin:555",
        },
        "man": [
            "//contrib/bsnmp:snmpd/bsnmpd.1",
            "//contrib/bsnmp:snmpd/snmpmod.3",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/gensnmptree",
        "files": {
            "//usr.sbin/bsnmpd/gensnmptree:gensnmptree": "usr/sbin:555",
        },
        "man": [
            "//contrib/bsnmp:gensnmptree/gensnmptree.1",
        ],
    },
    # review: INCS token ${MOD}_snmp.h
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_bridge",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_bridge:snmp_bridge.so.6": "usr/lib:444",
        },
        "man": [
            "//usr.sbin/bsnmpd/modules/snmp_bridge:snmp_bridge.3",
        ],
        "symlinks": [
            "usr/lib/snmp_bridge.so:snmp_bridge.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_hast",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_hast:snmp_hast.so.6": "usr/lib:444",
        },
        "man": [
            "//usr.sbin/bsnmpd/modules/snmp_hast:snmp_hast.3",
        ],
        "symlinks": [
            "usr/lib/snmp_hast.so:snmp_hast.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_hostres",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_hostres:snmp_hostres.so.6": "usr/lib:444",
        },
        "man": [
            "//usr.sbin/bsnmpd/modules/snmp_hostres:snmp_hostres.3",
        ],
        "symlinks": [
            "usr/lib/snmp_hostres.so:snmp_hostres.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_lm75",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_lm75:snmp_lm75.so.6": "usr/lib:444",
        },
        "man": [
            "//usr.sbin/bsnmpd/modules/snmp_lm75:snmp_lm75.3",
        ],
        "symlinks": [
            "usr/lib/snmp_lm75.so:snmp_lm75.so.6",
        ],
    },
    # review: INCS token snmp_${MOD}.h
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_mibII",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_mibII:snmp_mibII.so.6": "usr/lib:444",
        },
        "man": [
            "//contrib/bsnmp:snmp_mibII/snmp_mibII.3",
        ],
        "symlinks": [
            "usr/lib/snmp_mibII.so:snmp_mibII.so.6",
        ],
    },
    # review: INCS token snmp_${MOD}.h
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_netgraph",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_netgraph:snmp_netgraph.so.6": "usr/lib:444",
        },
        "man": [
            "//usr.sbin/bsnmpd/modules/snmp_netgraph:snmp_netgraph.3",
        ],
        "symlinks": [
            "usr/lib/snmp_netgraph.so:snmp_netgraph.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_pf",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_pf:snmp_pf.so.6": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/snmp_pf.so:snmp_pf.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_target",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_target:snmp_target.so.6": "usr/lib:444",
        },
        "man": [
            "//contrib/bsnmp:snmp_target/snmp_target.3",
        ],
        "symlinks": [
            "usr/lib/snmp_target.so:snmp_target.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_usm",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_usm:snmp_usm.so.6": "usr/lib:444",
        },
        "man": [
            "//contrib/bsnmp:snmp_usm/snmp_usm.3",
        ],
        "symlinks": [
            "usr/lib/snmp_usm.so:snmp_usm.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_vacm",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_vacm:snmp_vacm.so.6": "usr/lib:444",
        },
        "man": [
            "//contrib/bsnmp:snmp_vacm/snmp_vacm.3",
        ],
        "symlinks": [
            "usr/lib/snmp_vacm.so:snmp_vacm.so.6",
        ],
    },
    # review: MAN token snmp_${MOD}.3
    {
        "dir": "usr.sbin/bsnmpd/modules/snmp_wlan",
        "files": {
            "//usr.sbin/bsnmpd/modules/snmp_wlan:snmp_wlan.so.6": "usr/lib:444",
        },
        "symlinks": [
            "usr/lib/snmp_wlan.so:snmp_wlan.so.6",
        ],
    },
    {
        "dir": "usr.sbin/bsnmpd/tools/bsnmptools",
        "files": {
            "//usr.sbin/bsnmpd/tools/bsnmptools:bsnmpget": "usr/bin:555",
        },
        "man": [
            "//usr.sbin/bsnmpd/tools/bsnmptools:bsnmpget.1",
        ],
        "mlinks": [
            "bsnmpget.1 bsnmpwalk.1",
            "bsnmpget.1 bsnmpset.1",
        ],
        "links": [
            "usr/bin/bsnmpwalk:usr/bin/bsnmpget",
            "usr/bin/bsnmpset:usr/bin/bsnmpget",
        ],
    },
    {
        "dir": "usr.sbin/btxld",
        "files": {
            "//usr.sbin/btxld:btxld": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/btxld:btxld.8",
        ],
    },
    {
        "dir": "usr.sbin/camdd",
        "files": {
            "//usr.sbin/camdd:camdd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/camdd:camdd.8",
        ],
    },
    {
        "dir": "usr.sbin/cdcontrol",
        "files": {
            "//usr.sbin/cdcontrol:cdcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/cdcontrol:cdcontrol.1",
        ],
    },
    {
        "dir": "usr.sbin/certctl",
        "files": {
            "//usr.sbin/certctl:certctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/certctl:certctl.8",
        ],
    },
    {
        "dir": "usr.sbin/chkgrp",
        "files": {
            "//usr.sbin/chkgrp:chkgrp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/chkgrp:chkgrp.8",
        ],
    },
    {
        "dir": "usr.sbin/chown",
        "files": {
            "//usr.sbin/chown:chown": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/chown:chgrp.1",
            "//usr.sbin/chown:chown.8",
        ],
        "links": [
            "usr/bin/chgrp:usr/sbin/chown",
        ],
    },
    {
        "dir": "usr.sbin/chroot",
        "files": {
            "//usr.sbin/chroot:chroot": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/chroot:chroot.8",
        ],
    },
    {
        "dir": "usr.sbin/ckdist",
        "files": {
            "//usr.sbin/ckdist:ckdist": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ckdist:ckdist.1",
        ],
    },
    {
        "dir": "usr.sbin/clear_locks",
        "files": {
            "//usr.sbin/clear_locks:clear_locks": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/clear_locks:clear_locks.8",
        ],
    },
    {
        "dir": "usr.sbin/config",
        "files": {
            "//usr.sbin/config:config": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/config:config.5",
            "//usr.sbin/config:config.8",
        ],
    },
    {
        "dir": "usr.sbin/cpucontrol",
        "files": {
            "//usr.sbin/cpucontrol:cpucontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/cpucontrol:cpucontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/crashinfo",
        "files": {
            "//usr.sbin/crashinfo:crashinfo.sh": "usr/sbin:555",
        },
        "renames": {"crashinfo.sh": "crashinfo"},
        "man": [
            "//usr.sbin/crashinfo:crashinfo.8",
        ],
    },
    {
        "dir": "usr.sbin/cron/cron",
        "files": {
            "//usr.sbin/cron/cron:cron": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/cron/cron:cron.8",
        ],
    },
    {
        "dir": "usr.sbin/cron/crontab",
        "files": {
            "//usr.sbin/cron/crontab:crontab": "usr/bin:4555",
        },
        "man": [
            "//usr.sbin/cron/crontab:crontab.1",
            "//usr.sbin/cron/crontab:crontab.5",
        ],
    },
    {
        "dir": "usr.sbin/crunch/crunchgen",
        "files": {
            "//usr.sbin/crunch/crunchgen:crunchgen": "usr/bin:555",
        },
        "man": [
            "//usr.sbin/crunch/crunchgen:crunchgen.1",
        ],
    },
    {
        "dir": "usr.sbin/crunch/crunchide",
        "files": {
            "//usr.sbin/crunch/crunchide:crunchide": "usr/bin:555",
        },
        "man": [
            "//usr.sbin/crunch/crunchide:crunchide.1",
        ],
    },
    {
        "dir": "usr.sbin/ctladm",
        "files": {
            "//usr.sbin/ctladm:ctladm": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ctladm:ctladm.8",
        ],
    },
    {
        "dir": "usr.sbin/ctld",
        "files": {
            "//usr.sbin/ctld:ctld": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ctld:ctld.8",
            "//usr.sbin/ctld:ctl.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/cxgbetool",
        "files": {
            "//usr.sbin/cxgbetool:cxgbetool": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/cxgbetool:cxgbetool.8",
        ],
    },
    {
        "dir": "usr.sbin/daemon",
        "files": {
            "//usr.sbin/daemon:daemon": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/daemon:daemon.8",
        ],
    },
    {
        "dir": "usr.sbin/dconschat",
        "files": {
            "//usr.sbin/dconschat:dconschat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/dconschat:dconschat.8",
        ],
    },
    {
        "dir": "usr.sbin/devctl",
        "files": {
            "//usr.sbin/devctl:devctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/devctl:devctl.8",
        ],
    },
    {
        "dir": "usr.sbin/devinfo",
        "files": {
            "//usr.sbin/devinfo:devinfo": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/devinfo:devinfo.8",
        ],
    },
    {
        "dir": "usr.sbin/diskinfo",
        "files": {
            "//usr.sbin/diskinfo:diskinfo": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/diskinfo:diskinfo.8",
        ],
    },
    {
        "dir": "usr.sbin/dumpcis",
        "files": {
            "//usr.sbin/dumpcis:dumpcis": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/dumpcis:dumpcis.8",
        ],
    },
    {
        "dir": "usr.sbin/editmap",
        "files": {
            "//usr.sbin/editmap:editmap": "usr/sbin:555",
        },
        "man": [
            "//contrib/sendmail/editmap:editmap.8",
        ],
    },
    {
        "dir": "usr.sbin/edquota",
        "files": {
            "//usr.sbin/edquota:edquota": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/edquota:edquota.8",
        ],
    },
    {
        "dir": "usr.sbin/efibootmgr",
        "files": {
            "//usr.sbin/efibootmgr:efibootmgr": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efibootmgr:efibootmgr.8",
        ],
    },
    {
        "dir": "usr.sbin/efidp",
        "files": {
            "//usr.sbin/efidp:efidp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efidp:efidp.8",
        ],
    },
    # review: links dropped: $(BINDIR)/uefisign:$(BINDIR)/efisign
    {
        "dir": "usr.sbin/efisign",
        "files": {
            "//usr.sbin/efisign:efisign": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efisign:efisign.8",
        ],
        "mlinks": [
            "efisign.8 uefisign.8",
        ],
    },
    {
        "dir": "usr.sbin/efitable",
        "files": {
            "//usr.sbin/efitable:efitable": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efitable:efitable.8",
        ],
    },
    {
        "dir": "usr.sbin/efivar",
        "files": {
            "//usr.sbin/efivar:efivar": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efivar:efivar.8",
        ],
    },
    {
        "dir": "usr.sbin/efiwake",
        "files": {
            "//usr.sbin/efiwake:efiwake": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/efiwake:efiwake.8",
        ],
    },
    {
        "dir": "usr.sbin/etcupdate",
        "files": {
            "//usr.sbin/etcupdate:etcupdate.sh": "usr/sbin:555",
        },
        "renames": {"etcupdate.sh": "etcupdate"},
        "man": [
            "//usr.sbin/etcupdate:etcupdate.8",
        ],
    },
    {
        "dir": "usr.sbin/extattr",
        "files": {
            "//usr.sbin/extattr:rmextattr": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/extattr:rmextattr.8",
        ],
        "mlinks": [
            "rmextattr.8 setextattr.8",
            "rmextattr.8 getextattr.8",
            "rmextattr.8 lsextattr.8",
        ],
        "links": [
            "usr/sbin/getextattr:usr/sbin/rmextattr",
            "usr/sbin/setextattr:usr/sbin/rmextattr",
            "usr/sbin/lsextattr:usr/sbin/rmextattr",
        ],
    },
    {
        "dir": "usr.sbin/extattrctl",
        "files": {
            "//usr.sbin/extattrctl:extattrctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/extattrctl:extattrctl.8",
        ],
    },
    {
        "dir": "usr.sbin/fdcontrol",
        "files": {
            "//usr.sbin/fdcontrol:fdcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fdcontrol:fdcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/fdformat",
        "files": {
            "//usr.sbin/fdformat:fdformat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fdformat:fdformat.8",
        ],
    },
    {
        "dir": "usr.sbin/fdread",
        "files": {
            "//usr.sbin/fdread:fdread": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fdread:fdread.1",
        ],
    },
    {
        "dir": "usr.sbin/fdwrite",
        "files": {
            "//usr.sbin/fdwrite:fdwrite": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fdwrite:fdwrite.1",
        ],
    },
    {
        "dir": "usr.sbin/fifolog/fifolog_create",
        "files": {
            "//usr.sbin/fifolog/fifolog_create:fifolog_create": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fifolog/fifolog_create:fifolog.1",
        ],
        "mlinks": [
            "fifolog.1 fifolog_create.1",
            "fifolog.1 fifolog_reader.1",
            "fifolog.1 fifolog_writer.1",
        ],
    },
    {
        "dir": "usr.sbin/fifolog/fifolog_reader",
        "files": {
            "//usr.sbin/fifolog/fifolog_reader:fifolog_reader": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/fifolog/fifolog_writer",
        "files": {
            "//usr.sbin/fifolog/fifolog_writer:fifolog_writer": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/flowctl",
        "files": {
            "//usr.sbin/flowctl:flowctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/flowctl:flowctl.8",
        ],
    },
    {
        "dir": "usr.sbin/freebsd-update",
        "files": {
            "//usr.sbin/freebsd-update:freebsd-update.sh": "usr/sbin:555",
        },
        "renames": {"freebsd-update.sh": "freebsd-update"},
        "man": [
            "//usr.sbin/freebsd-update:freebsd-update.8",
        ],
    },
    {
        "dir": "usr.sbin/fstyp",
        "files": {
            "//usr.sbin/fstyp:fstyp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fstyp:fstyp.8",
        ],
    },
    {
        "dir": "usr.sbin/ftp-proxy",
        "files": {
            "//usr.sbin/ftp-proxy:ftp-proxy": "usr/sbin:555",
        },
        "man": [
            "//contrib/pf/ftp-proxy:ftp-proxy.8",
        ],
    },
    {
        "dir": "usr.sbin/fwcontrol",
        "files": {
            "//usr.sbin/fwcontrol:fwcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/fwcontrol:fwcontrol.8",
        ],
    },
    # review: script fwget not found
    {
        "dir": "usr.sbin/fwget",
        "man": [
            "//usr.sbin/fwget:fwget.8",
        ],
    },
    {
        "dir": "usr.sbin/fwget/pci",
        "files": {
            "//usr.sbin/fwget/pci:pci": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_network_intel": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_network_mediatek": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_network_qca": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_network_realtek": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_video_amd": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/pci:pci_video_intel": "usr/libexec/fwget:555",
        },
    },
    {
        "dir": "usr.sbin/fwget/usb",
        "files": {
            "//usr.sbin/fwget/usb:usb": "usr/libexec/fwget:555",
            "//usr.sbin/fwget/usb:usb_ralink": "usr/libexec/fwget:555",
        },
    },
    {
        "dir": "usr.sbin/getfmac",
        "files": {
            "//usr.sbin/getfmac:getfmac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/getfmac:getfmac.8",
        ],
    },
    {
        "dir": "usr.sbin/getpmac",
        "files": {
            "//usr.sbin/getpmac:getpmac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/getpmac:getpmac.8",
        ],
    },
    {
        "dir": "usr.sbin/gpioctl",
        "files": {
            "//usr.sbin/gpioctl:gpioctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/gpioctl:gpioctl.8",
        ],
    },
    {
        "dir": "usr.sbin/gssd",
        "files": {
            "//usr.sbin/gssd:gssd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/gssd:gssd.8",
        ],
    },
    {
        "dir": "usr.sbin/gstat",
        "files": {
            "//usr.sbin/gstat:gstat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/gstat:gstat.8",
        ],
    },
    {
        "dir": "usr.sbin/hyperv/tools/kvp",
        "files": {
            "//usr.sbin/hyperv/tools/kvp:hv_kvp_daemon": "usr/sbin:555",
        },
        "man": [
            "//contrib/hyperv/tools:hv_kvp_daemon.8",
        ],
    },
    {
        "dir": "usr.sbin/hyperv/tools/vss",
        "files": {
            "//usr.sbin/hyperv/tools/vss:hv_vss_daemon": "usr/sbin:555",
        },
        "man": [
            "//contrib/hyperv/tools:hv_vss_daemon.8",
        ],
    },
    {
        "dir": "usr.sbin/i2c",
        "files": {
            "//usr.sbin/i2c:i2c": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/i2c:i2c.8",
        ],
    },
    {
        "dir": "usr.sbin/ifmcstat",
        "files": {
            "//usr.sbin/ifmcstat:ifmcstat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ifmcstat:ifmcstat.8",
        ],
    },
    {
        "dir": "usr.sbin/inetd",
        "files": {
            "//usr.sbin/inetd:inetd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/inetd:inetd.8",
        ],
        "mlinks": [
            "inetd.8 inetd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/iostat",
        "files": {
            "//usr.sbin/iostat:iostat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/iostat:iostat.8",
        ],
    },
    {
        "dir": "usr.sbin/iovctl",
        "files": {
            "//usr.sbin/iovctl:iovctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/iovctl:iovctl.8",
            "//usr.sbin/iovctl:iovctl.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/ip6addrctl",
        "files": {
            "//usr.sbin/ip6addrctl:ip6addrctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ip6addrctl:ip6addrctl.8",
        ],
    },
    {
        "dir": "usr.sbin/ipfwpcap",
        "files": {
            "//usr.sbin/ipfwpcap:ipfwpcap": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ipfwpcap:ipfwpcap.8",
        ],
    },
    {
        "dir": "usr.sbin/iscsid",
        "files": {
            "//usr.sbin/iscsid:iscsid": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/iscsid:iscsid.8",
        ],
    },
    {
        "dir": "usr.sbin/jail",
        "files": {
            "//usr.sbin/jail:jail": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/jail:jail.8",
            "//usr.sbin/jail:jail.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/jexec",
        "files": {
            "//usr.sbin/jexec:jexec": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/jexec:jexec.8",
        ],
    },
    {
        "dir": "usr.sbin/jls",
        "files": {
            "//usr.sbin/jls:jls": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/jls:jls.8",
        ],
    },
    {
        "dir": "usr.sbin/kbdcontrol",
        "files": {
            "//usr.sbin/kbdcontrol:kbdcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/kbdcontrol:kbdcontrol.1",
            "//usr.sbin/kbdcontrol:kbdmap.5",
        ],
        "mlinks": [
            "kbdmap.5 keymap.5",
        ],
    },
    {
        "dir": "usr.sbin/kbdmap",
        "files": {
            "//usr.sbin/kbdmap:kbdmap": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/kbdmap:kbdmap.1",
        ],
        "mlinks": [
            "kbdmap.1 vidfont.1",
        ],
        "links": [
            "usr/sbin/vidfont:usr/sbin/kbdmap",
        ],
    },
    {
        "dir": "usr.sbin/kldxref",
        "files": {
            "//usr.sbin/kldxref:kldxref": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/kldxref:kldxref.8",
        ],
    },
    {
        "dir": "usr.sbin/lastlogin",
        "files": {
            "//usr.sbin/lastlogin:lastlogin": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lastlogin:lastlogin.8",
        ],
    },
    {
        "dir": "usr.sbin/lpr/chkprintcap",
        "files": {
            "//usr.sbin/lpr/chkprintcap:chkprintcap": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lpr/chkprintcap:chkprintcap.8",
        ],
    },
    {
        "dir": "usr.sbin/lpr/filters",
        "files": {
            "//usr.sbin/lpr/filters:lpf": "usr/libexec/lpr:555",
        },
    },
    {
        "dir": "usr.sbin/lpr/filters.ru/koi2855",
        "files": {
            "//usr.sbin/lpr/filters.ru/koi2855:koi2855": "usr/libexec/lpr/ru:555",
        },
    },
    {
        "dir": "usr.sbin/lpr/filters.ru/koi2alt",
        "files": {
            "//usr.sbin/lpr/filters.ru/koi2alt:koi2alt": "usr/libexec/lpr/ru:555",
        },
    },
    {
        "dir": "usr.sbin/lpr/lp",
        "files": {
            "//usr.sbin/lpr/lp:lp.sh": "usr/bin:555",
        },
        "renames": {"lp.sh": "lp"},
        "man": [
            "//usr.sbin/lpr/lp:lp.1",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lpc",
        "files": {
            "//usr.sbin/lpr/lpc:lpc": "usr/sbin:2555",
        },
        "man": [
            "//usr.sbin/lpr/lpc:lpc.8",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lpd",
        "files": {
            "//usr.sbin/lpr/lpd:lpd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lpr/lpd:lpd.8",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lpq",
        "files": {
            "//usr.sbin/lpr/lpq:lpq": "usr/bin:6555",
        },
        "man": [
            "//usr.sbin/lpr/lpq:lpq.1",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lpr",
        "files": {
            "//usr.sbin/lpr/lpr:lpr": "usr/bin:6555",
        },
        "man": [
            "//usr.sbin/lpr/lpr:lpr.1",
            "//usr.sbin/lpr/lpr:printcap.5",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lprm",
        "files": {
            "//usr.sbin/lpr/lprm:lprm": "usr/bin:6555",
        },
        "man": [
            "//usr.sbin/lpr/lprm:lprm.1",
        ],
    },
    {
        "dir": "usr.sbin/lpr/lptest",
        "files": {
            "//usr.sbin/lpr/lptest:lptest": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lpr/lptest:lptest.1",
        ],
    },
    {
        "dir": "usr.sbin/lpr/pac",
        "files": {
            "//usr.sbin/lpr/pac:pac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lpr/pac:pac.8",
        ],
    },
    {
        "dir": "usr.sbin/lptcontrol",
        "files": {
            "//usr.sbin/lptcontrol:lptcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/lptcontrol:lptcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/mailstats",
        "files": {
            "//usr.sbin/mailstats:mailstats": "usr/sbin:555",
        },
        "man": [
            "//contrib/sendmail/mailstats:mailstats.8",
        ],
    },
    # review: FILES token ${SRCTOP}/etc/mail/mailer.conf
    {
        "dir": "usr.sbin/mailwrapper",
        "files": {
            "//usr.sbin/mailwrapper:mailwrapper": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mailwrapper:mailwrapper.8",
        ],
        "symlinks": [
            "usr/bin/mailq:../sbin/mailwrapper",
            "usr/bin/newaliases:../sbin/mailwrapper",
            "usr/sbin/hoststat:mailwrapper",
            "usr/sbin/purgestat:mailwrapper",
            "usr/sbin/sendmail:mailwrapper",
        ],
    },
    # review: includes ${SRCDIR}/cd9660/Makefile.inc
    # review: includes ${SRCDIR}/ffs/Makefile.inc
    # review: includes ${SRCDIR}/msdos/Makefile.inc
    # review: includes ${SRCDIR}/zfs/Makefile.inc
    # review: PROG ['makefs'] has no member
    {
        "dir": "usr.sbin/makefs",
        "man": [
            "//usr.sbin/makefs:makefs.8",
        ],
    },
    {
        "dir": "usr.sbin/makemap",
        "files": {
            "//usr.sbin/makemap:makemap": "usr/sbin:555",
        },
        "man": [
            "//contrib/sendmail/makemap:makemap.8",
        ],
    },
    {
        "dir": "usr.sbin/manctl",
        "files": {
            "//usr.sbin/manctl:manctl.sh": "usr/sbin:555",
        },
        "renames": {"manctl.sh": "manctl"},
        "man": [
            "//usr.sbin/manctl:manctl.8",
        ],
    },
    {
        "dir": "usr.sbin/memcontrol",
        "files": {
            "//usr.sbin/memcontrol:memcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/memcontrol:memcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/mfiutil",
        "files": {
            "//usr.sbin/mfiutil:mfiutil": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mfiutil:mfiutil.8",
        ],
        "mlinks": [
            "mfiutil.8 mrsasutil.8",
        ],
        "links": [
            "usr/sbin/mrsasutil:usr/sbin/mfiutil",
        ],
    },
    # review: MAN token ${PROG}.8
    {
        "dir": "usr.sbin/mixer",
        "files": {
            "//usr.sbin/mixer:mixer": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/mld6query",
        "files": {
            "//usr.sbin/mld6query:mld6query": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mld6query:mld6query.8",
        ],
    },
    {
        "dir": "usr.sbin/mlx5tool",
        "files": {
            "//usr.sbin/mlx5tool:mlx5tool": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mlx5tool:mlx5tool.8",
        ],
    },
    {
        "dir": "usr.sbin/mlxcontrol",
        "files": {
            "//usr.sbin/mlxcontrol:mlxcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mlxcontrol:mlxcontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/mount_smbfs",
        "files": {
            "//usr.sbin/mount_smbfs:mount_smbfs": "usr/sbin:555",
        },
        "man": [
            "//contrib/smbfs:mount_smbfs/mount_smbfs.8",
        ],
    },
    {
        "dir": "usr.sbin/mountd",
        "files": {
            "//usr.sbin/mountd:mountd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mountd:exports.5",
            "//usr.sbin/mountd:netgroup.5",
            "//usr.sbin/mountd:mountd.8",
        ],
    },
    # review: FILES token ${QUIRKS:S|^|quirks/|}
    {
        "dir": "usr.sbin/moused/moused",
        "files": {
            "//usr.sbin/moused/moused:moused": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/moused/moused:moused.8",
            "//usr.sbin/moused/moused:moused.conf.5",
        ],
    },
    # review: MAN token ${PROG}.8
    {
        "dir": "usr.sbin/moused/msconvd",
        "files": {
            "//usr.sbin/moused/msconvd:msconvd": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/mpsutil",
        "files": {
            "//usr.sbin/mpsutil:mpsutil": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mpsutil:mpsutil.8",
        ],
        "mlinks": [
            "mpsutil.8 mprutil.8",
        ],
        "links": [
            "usr/sbin/mprutil:usr/sbin/mpsutil",
        ],
    },
    {
        "dir": "usr.sbin/mptable",
        "files": {
            "//usr.sbin/mptable:mptable": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mptable:mptable.1",
        ],
    },
    {
        "dir": "usr.sbin/mptutil",
        "files": {
            "//usr.sbin/mptutil:mptutil": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mptutil:mptutil.8",
        ],
    },
    {
        "dir": "usr.sbin/mtest",
        "files": {
            "//usr.sbin/mtest:mtest": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/mtest:mtest.8",
        ],
    },
    {
        "dir": "usr.sbin/ndp",
        "files": {
            "//usr.sbin/ndp:ndp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ndp:ndp.8",
        ],
    },
    {
        "dir": "usr.sbin/newsyslog",
        "files": {
            "//usr.sbin/newsyslog:newsyslog": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/newsyslog:newsyslog.8",
            "//usr.sbin/newsyslog:newsyslog.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/nfscbd",
        "files": {
            "//usr.sbin/nfscbd:nfscbd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfscbd:nfscbd.8",
        ],
    },
    {
        "dir": "usr.sbin/nfsd",
        "files": {
            "//usr.sbin/nfsd:nfsd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfsd:nfsd.8",
            "//usr.sbin/nfsd:nfsv4.4",
            "//usr.sbin/nfsd:stablerestart.5",
            "//usr.sbin/nfsd:pnfs.4",
            "//usr.sbin/nfsd:pnfsserver.4",
        ],
    },
    {
        "dir": "usr.sbin/nfsdtop",
        "files": {
            "//usr.sbin/nfsdtop:nfsdtop": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfsdtop:nfsdtop.8",
        ],
    },
    {
        "dir": "usr.sbin/nfsdumpstate",
        "files": {
            "//usr.sbin/nfsdumpstate:nfsdumpstate": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfsdumpstate:nfsdumpstate.8",
        ],
    },
    {
        "dir": "usr.sbin/nfsrevoke",
        "files": {
            "//usr.sbin/nfsrevoke:nfsrevoke": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfsrevoke:nfsrevoke.8",
        ],
    },
    {
        "dir": "usr.sbin/nfsuserd",
        "files": {
            "//usr.sbin/nfsuserd:nfsuserd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nfsuserd:nfsuserd.8",
        ],
    },
    {
        "dir": "usr.sbin/ngctl",
        "files": {
            "//usr.sbin/ngctl:ngctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ngctl:ngctl.8",
        ],
    },
    {
        "dir": "usr.sbin/nghook",
        "files": {
            "//usr.sbin/nghook:nghook": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nghook:nghook.8",
        ],
    },
    {
        "dir": "usr.sbin/nmtree",
        "files": {
            "//usr.sbin/nmtree:mtree": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nmtree:mtree.5",
            "//contrib/mtree:mtree.8",
        ],
        "mlinks": [
            "mtree.8 nmtree.8",
        ],
        "links": [
            "usr/sbin/nmtree:usr/sbin/mtree",
        ],
    },
    {
        "dir": "usr.sbin/nologin",
        "files": {
            "//usr.sbin/nologin:nologin": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nologin:nologin.5",
            "//usr.sbin/nologin:nologin.8",
        ],
        "symlinks": [
            "sbin/nologin:../usr/sbin/nologin",
        ],
    },
    {
        "dir": "usr.sbin/nscd",
        "files": {
            "//usr.sbin/nscd:nscd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/nscd:nscd.conf.5",
            "//usr.sbin/nscd:nscd.8",
        ],
    },
    {
        "dir": "usr.sbin/ntp/ntp-keygen",
        "files": {
            "//usr.sbin/ntp/ntp-keygen:ntp-keygen": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/ntpd",
        "files": {
            "//usr.sbin/ntp/ntpd:leap-seconds": "ETC_NTP:644",
            "//usr.sbin/ntp/ntpd:ntpd": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/ntpdate",
        "files": {
            "//usr.sbin/ntp/ntpdate:ntpdate": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/ntpdc",
        "files": {
            "//usr.sbin/ntp/ntpdc:ntpdc": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/ntpq",
        "files": {
            "//usr.sbin/ntp/ntpq:ntpq": "usr/bin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/ntptime",
        "files": {
            "//usr.sbin/ntp/ntptime:ntptime": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ntp/sntp",
        "files": {
            "//usr.sbin/ntp/sntp:sntp": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/ofwdump",
        "files": {
            "//usr.sbin/ofwdump:ofwdump": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ofwdump:ofwdump.8",
        ],
    },
    {
        "dir": "usr.sbin/pciconf",
        "files": {
            "//usr.sbin/pciconf:pciconf": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pciconf:pciconf.8",
        ],
    },
    {
        "dir": "usr.sbin/periodic",
        "files": {
            "//usr.sbin/periodic:periodic.sh": "usr/sbin:555",
        },
        "renames": {"periodic.sh": "periodic"},
        "man": [
            "//usr.sbin/periodic:periodic.8",
        ],
    },
    {
        "dir": "usr.sbin/pkg",
        "files": {
            "//usr.sbin/pkg:pkg": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pkg:pkg.7",
        ],
    },
    {
        "dir": "usr.sbin/pmc",
        "files": {
            "//usr.sbin/pmc:pmc": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/pmcannotate",
        "files": {
            "//usr.sbin/pmcannotate:pmcannotate": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pmcannotate:pmcannotate.8",
        ],
    },
    {
        "dir": "usr.sbin/pmccontrol",
        "files": {
            "//usr.sbin/pmccontrol:pmccontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pmccontrol:pmccontrol.8",
        ],
    },
    {
        "dir": "usr.sbin/pmcstat",
        "files": {
            "//usr.sbin/pmcstat:pmcstat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pmcstat:pmcstat.8",
        ],
    },
    {
        "dir": "usr.sbin/pmcstudy",
        "files": {
            "//usr.sbin/pmcstudy:pmcstudy": "usr/bin:555",
        },
        "man": [
            "//usr.sbin/pmcstudy:pmcstudy.8",
        ],
    },
    {
        "dir": "usr.sbin/pnfsdscopymr",
        "files": {
            "//usr.sbin/pnfsdscopymr:pnfsdscopymr": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pnfsdscopymr:pnfsdscopymr.8",
        ],
    },
    {
        "dir": "usr.sbin/pnfsdsfile",
        "files": {
            "//usr.sbin/pnfsdsfile:pnfsdsfile": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pnfsdsfile:pnfsdsfile.8",
        ],
    },
    {
        "dir": "usr.sbin/pnfsdskill",
        "files": {
            "//usr.sbin/pnfsdskill:pnfsdskill": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pnfsdskill:pnfsdskill.8",
        ],
    },
    {
        "dir": "usr.sbin/powerd",
        "files": {
            "//usr.sbin/powerd:powerd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/powerd:powerd.8",
        ],
    },
    # review: conditional BINMODE
    {
        "dir": "usr.sbin/ppp",
        "files": {
            "//usr.sbin/ppp:ppp": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ppp:ppp.8",
        ],
    },
    {
        "dir": "usr.sbin/pppctl",
        "files": {
            "//usr.sbin/pppctl:pppctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pppctl:pppctl.8",
        ],
    },
    {
        "dir": "usr.sbin/praliases",
        "files": {
            "//usr.sbin/praliases:praliases": "usr/sbin:555",
        },
        "man": [
            "//contrib/sendmail/praliases:praliases.8",
        ],
    },
    {
        "dir": "usr.sbin/praudit",
        "files": {
            "//usr.sbin/praudit:praudit": "usr/sbin:555",
        },
        "man": [
            "//contrib/openbsm:bin/praudit/praudit.1",
        ],
    },
    {
        "dir": "usr.sbin/prometheus_sysctl_exporter",
        "files": {
            "//usr.sbin/prometheus_sysctl_exporter:prometheus_sysctl_exporter": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/prometheus_sysctl_exporter:prometheus_sysctl_exporter.8",
        ],
    },
    {
        "dir": "usr.sbin/pstat",
        "files": {
            "//usr.sbin/pstat:pstat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pstat:pstat.8",
        ],
        "mlinks": [
            "pstat.8 swapinfo.8",
        ],
        "links": [
            "usr/sbin/swapinfo:usr/sbin/pstat",
        ],
    },
    {
        "dir": "usr.sbin/pw",
        "files": {
            "//usr.sbin/pw:pw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pw:pw.conf.5",
            "//usr.sbin/pw:pw.8",
        ],
    },
    {
        "dir": "usr.sbin/pw/tests",
        "tests": ["//usr.sbin/pw/tests:install", "//usr.sbin/pw/tests:data", "usr/tests/usr.sbin/pw"],
    },
    {
        "dir": "usr.sbin/pwd_mkdb",
        "files": {
            "//usr.sbin/pwd_mkdb:pwd_mkdb": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pwd_mkdb:pwd_mkdb.8",
        ],
    },
    {
        "dir": "usr.sbin/pwm",
        "files": {
            "//usr.sbin/pwm:pwm": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/pwm:pwm.8",
        ],
    },
    {
        "dir": "usr.sbin/quot",
        "files": {
            "//usr.sbin/quot:quot": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/quot:quot.8",
        ],
    },
    {
        "dir": "usr.sbin/quotaon",
        "files": {
            "//usr.sbin/quotaon:quotaon": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/quotaon:quotaon.8",
        ],
        "mlinks": [
            "quotaon.8 quotaoff.8",
        ],
        "links": [
            "usr/sbin/quotaoff:usr/sbin/quotaon",
        ],
    },
    {
        "dir": "usr.sbin/rarpd",
        "files": {
            "//usr.sbin/rarpd:rarpd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rarpd:rarpd.8",
        ],
    },
    {
        "dir": "usr.sbin/repquota",
        "files": {
            "//usr.sbin/repquota:repquota": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/repquota:repquota.8",
        ],
    },
    {
        "dir": "usr.sbin/rip6query",
        "files": {
            "//usr.sbin/rip6query:rip6query": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rip6query:rip6query.8",
        ],
    },
    {
        "dir": "usr.sbin/rmt",
        "files": {
            "//usr.sbin/rmt:rmt": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rmt:rmt.8",
        ],
    },
    {
        "dir": "usr.sbin/route6d",
        "files": {
            "//usr.sbin/route6d:route6d": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/route6d:route6d.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.lockd",
        "files": {
            "//usr.sbin/rpc.lockd:rpc.lockd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.lockd:rpc.lockd.8",
        ],
        "mlinks": [
            "rpc.lockd.8 lockd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.statd",
        "files": {
            "//usr.sbin/rpc.statd:rpc.statd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.statd:rpc.statd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.tlsclntd",
        "files": {
            "//usr.sbin/rpc.tlsclntd:rpc.tlsclntd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.tlsclntd:rpc.tlsclntd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.tlsservd",
        "files": {
            "//usr.sbin/rpc.tlsservd:rpc.tlsservd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.tlsservd:rpc.tlsservd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.umntall",
        "files": {
            "//usr.sbin/rpc.umntall:rpc.umntall": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.umntall:rpc.umntall.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.yppasswdd",
        "files": {
            "//usr.sbin/rpc.yppasswdd:rpc.yppasswdd": "usr/sbin:555",
            "//usr.sbin/rpc.yppasswdd:yppwupdate": "usr/libexec:555",
        },
        "man": [
            "//usr.sbin/rpc.yppasswdd:rpc.yppasswdd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpc.ypupdated",
        "files": {
            "//usr.sbin/rpc.ypupdated:rpc.ypupdated": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/rpc.ypxfrd",
        "files": {
            "//usr.sbin/rpc.ypxfrd:rpc.ypxfrd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpc.ypxfrd:rpc.ypxfrd.8",
        ],
    },
    {
        "dir": "usr.sbin/rpcbind",
        "files": {
            "//usr.sbin/rpcbind:rpcbind": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rpcbind:rpcbind.8",
        ],
    },
    {
        "dir": "usr.sbin/rrenumd",
        "files": {
            "//usr.sbin/rrenumd:rrenumd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rrenumd:rrenumd.conf.5",
            "//usr.sbin/rrenumd:rrenumd.8",
        ],
    },
    {
        "dir": "usr.sbin/rtadvctl",
        "files": {
            "//usr.sbin/rtadvctl:rtadvctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rtadvctl:rtadvctl.8",
        ],
    },
    {
        "dir": "usr.sbin/rtadvd",
        "files": {
            "//usr.sbin/rtadvd:rtadvd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rtadvd:rtadvd.conf.5",
            "//usr.sbin/rtadvd:rtadvd.8",
        ],
    },
    {
        "dir": "usr.sbin/rtprio",
        "files": {
            "//usr.sbin/rtprio:rtprio": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rtprio:rtprio.1",
        ],
        "mlinks": [
            "rtprio.1 idprio.1",
        ],
        "links": [
            "usr/sbin/idprio:usr/sbin/rtprio",
        ],
    },
    {
        "dir": "usr.sbin/rtsold",
        "files": {
            "//usr.sbin/rtsold:rtsold": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rtsold:rtsold.8",
        ],
        "mlinks": [
            "rtsold.8 rtsol.8",
        ],
    },
    {
        "dir": "usr.sbin/rwhod",
        "files": {
            "//usr.sbin/rwhod:rwhod": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/rwhod:rwhod.8",
        ],
    },
    {
        "dir": "usr.sbin/sa",
        "files": {
            "//usr.sbin/sa:sa": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/sa:sa.8",
        ],
    },
    # review: conditional BINMODE
    {
        "dir": "usr.sbin/sendmail",
        "files": {
            "//usr.sbin/sendmail:sendmail": "usr/libexec/sendmail:555",
        },
        "man": [
            "//contrib/sendmail/src:mailq.1",
            "//contrib/sendmail/src:newaliases.1",
            "//contrib/sendmail/src:aliases.5",
            "//contrib/sendmail/src:sendmail.8",
        ],
        "mlinks": [
            "sendmail.8 hoststat.8",
            "sendmail.8 purgestat.8",
        ],
    },
    {
        "dir": "usr.sbin/service",
        "files": {
            "//usr.sbin/service:service.sh": "usr/sbin:555",
        },
        "renames": {"service.sh": "service"},
        "man": [
            "//usr.sbin/service:service.8",
        ],
    },
    {
        "dir": "usr.sbin/services_mkdb",
        "files": {
            "//usr.sbin/services_mkdb:services_mkdb": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/services_mkdb:services_mkdb.8",
        ],
    },
    {
        "dir": "usr.sbin/sesutil",
        "files": {
            "//usr.sbin/sesutil:sesutil": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/sesutil:sesutil.8",
        ],
    },
    {
        "dir": "usr.sbin/setaudit",
        "files": {
            "//usr.sbin/setaudit:setaudit": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/setaudit:setaudit.8",
        ],
    },
    {
        "dir": "usr.sbin/setfib",
        "files": {
            "//usr.sbin/setfib:setfib": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/setfib:setfib.1",
        ],
    },
    {
        "dir": "usr.sbin/setfmac",
        "files": {
            "//usr.sbin/setfmac:setfmac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/setfmac:setfmac.8",
            "//usr.sbin/setfmac:setfsmac.8",
        ],
        "links": [
            "usr/sbin/setfsmac:usr/sbin/setfmac",
        ],
    },
    {
        "dir": "usr.sbin/setpmac",
        "files": {
            "//usr.sbin/setpmac:setpmac": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/setpmac:setpmac.8",
        ],
    },
    {
        "dir": "usr.sbin/smbmsg",
        "files": {
            "//usr.sbin/smbmsg:smbmsg": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/smbmsg:smbmsg.8",
        ],
    },
    {
        "dir": "usr.sbin/snapinfo",
        "files": {
            "//usr.sbin/snapinfo:snapinfo": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/snapinfo:snapinfo.8",
        ],
    },
    # review: MAN token ${PROG}.8
    {
        "dir": "usr.sbin/sndctl",
        "files": {
            "//usr.sbin/sndctl:sndctl": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/spi",
        "files": {
            "//usr.sbin/spi:spi": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/spi:spi.8",
        ],
    },
    {
        "dir": "usr.sbin/spkrtest",
        "files": {
            "//usr.sbin/spkrtest:spkrtest.sh": "usr/sbin:555",
        },
        "renames": {"spkrtest.sh": "spkrtest"},
        "man": [
            "//usr.sbin/spkrtest:spkrtest.8",
        ],
    },
    {
        "dir": "usr.sbin/spray",
        "files": {
            "//usr.sbin/spray:spray": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/spray:spray.8",
        ],
    },
    {
        "dir": "usr.sbin/sysconf",
        "files": {
            "//usr.sbin/sysconf:sysconf": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/sysconf:sysconf.8",
            "//usr.sbin/sysconf:sysconf-generic.8",
            "//usr.sbin/sysconf:sysconf-loader.8",
            "//usr.sbin/sysconf:sysconf-make.8",
            "//usr.sbin/sysconf:sysconf-pkg.8",
            "//usr.sbin/sysconf:sysconf-poudriere.8",
            "//usr.sbin/sysconf:sysconf-rc.8",
            "//usr.sbin/sysconf:sysconf-src.8",
            "//usr.sbin/sysconf:sysconf-sysctl.8",
            "//usr.sbin/sysconf:sysconf-targets.8",
            "//usr.sbin/sysconf:sysconf-ucl.8",
        ],
    },
    {
        "dir": "usr.sbin/syslogd",
        "files": {
            "//usr.sbin/syslogd:lpr.conf": "etc/syslog.d:644",
            "//usr.sbin/syslogd:ppp.conf": "etc/syslog.d:644",
            "//usr.sbin/syslogd:syslog.conf": "etc:644",
            "//usr.sbin/syslogd:syslogd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/syslogd:syslog.conf.5",
            "//usr.sbin/syslogd:syslogd.8",
        ],
    },
    {
        "dir": "usr.sbin/sysrc",
        "files": {
            "//usr.sbin/sysrc:sysrc": "usr/sbin:555",
            "//usr.sbin/sysrc:sysrc.subr": "usr/share/sysrc:444",
        },
        "man": [
            "//usr.sbin/sysrc:sysrc.8",
        ],
    },
    {
        "dir": "usr.sbin/tcpdchk",
        "files": {
            "//usr.sbin/tcpdchk:tcpdchk": "usr/sbin:555",
        },
        "man": [
            "//contrib/tcp_wrappers:tcpdchk.8",
        ],
    },
    {
        "dir": "usr.sbin/tcpdmatch",
        "files": {
            "//usr.sbin/tcpdmatch:tcpdmatch": "usr/sbin:555",
        },
        "man": [
            "//contrib/tcp_wrappers:tcpdmatch.8",
        ],
    },
    {
        "dir": "usr.sbin/tcpdrop",
        "files": {
            "//usr.sbin/tcpdrop:tcpdrop": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/tcpdrop:tcpdrop.8",
        ],
    },
    {
        "dir": "usr.sbin/tcpdump/tcpdump",
        "files": {
            "//usr.sbin/tcpdump/tcpdump:tcpdump": "usr/sbin:555",
        },
        "man": [
            "//nix:tcpdump.1",
        ],
    },
    {
        "dir": "usr.sbin/tcpsso",
        "files": {
            "//usr.sbin/tcpsso:tcpsso": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/tcpsso:tcpsso.8",
        ],
    },
    {
        "dir": "usr.sbin/traceroute",
        "files": {
            "//usr.sbin/traceroute:traceroute": "usr/sbin:4555",
        },
        "man": [
            "//usr.sbin/traceroute:traceroute.8",
        ],
    },
    {
        "dir": "usr.sbin/traceroute6",
        "files": {
            "//usr.sbin/traceroute6:traceroute6": "usr/sbin:4555",
        },
        "man": [
            "//usr.sbin/traceroute6:traceroute6.8",
        ],
    },
    {
        "dir": "usr.sbin/trim",
        "files": {
            "//usr.sbin/trim:trim": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/trim:trim.8",
        ],
    },
    {
        "dir": "usr.sbin/tzsetup",
        "files": {
            "//usr.sbin/tzsetup:tzsetup": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/tzsetup:tzsetup.8",
        ],
    },
    # review: FILES ar5523.bin not found (generated?)
    {
        "dir": "usr.sbin/uathload",
        "files": {
            "//usr.sbin/uathload:uathload": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/uathload:uathload.8",
        ],
    },
    {
        "dir": "usr.sbin/ugidfw",
        "files": {
            "//usr.sbin/ugidfw:ugidfw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ugidfw:ugidfw.8",
        ],
    },
    {
        "dir": "usr.sbin/uhsoctl",
        "files": {
            "//usr.sbin/uhsoctl:uhsoctl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/uhsoctl:uhsoctl.1",
        ],
    },
    # review: man page local-unbound-anchor.8 not found (generated?)
    {
        "dir": "usr.sbin/unbound/anchor",
        "files": {
            "//usr.sbin/unbound/anchor:local-unbound-anchor": "usr/sbin:555",
        },
    },
    # review: man page local-unbound-checkconf.8 not found (generated?)
    {
        "dir": "usr.sbin/unbound/checkconf",
        "files": {
            "//usr.sbin/unbound/checkconf:local-unbound-checkconf": "usr/sbin:555",
        },
    },
    # review: man page local-unbound-control.8 not found (generated?)
    {
        "dir": "usr.sbin/unbound/control",
        "files": {
            "//usr.sbin/unbound/control:local-unbound-control": "usr/sbin:555",
        },
    },
    # review: man page local-unbound.8 not found (generated?)
    # review: man page local-unbound.conf.5 not found (generated?)
    {
        "dir": "usr.sbin/unbound/daemon",
        "files": {
            "//usr.sbin/unbound/daemon:local-unbound": "usr/sbin:555",
        },
    },
    {
        "dir": "usr.sbin/unbound/setup",
        "files": {
            "//usr.sbin/unbound/setup:local-unbound-setup.sh": "usr/sbin:555",
        },
        "renames": {"local-unbound-setup.sh": "local-unbound-setup"},
    },
    {
        "dir": "usr.sbin/usbconfig",
        "files": {
            "//usr.sbin/usbconfig:usbconfig": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/usbconfig:usbconfig.8",
        ],
    },
    {
        "dir": "usr.sbin/usbdump",
        "files": {
            "//usr.sbin/usbdump:usbdump": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/usbdump:usbdump.8",
        ],
    },
    {
        "dir": "usr.sbin/utx",
        "files": {
            "//usr.sbin/utx:utx": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/utx:utx.8",
        ],
    },
    {
        "dir": "usr.sbin/valectl",
        "files": {
            "//usr.sbin/valectl:valectl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/valectl:valectl.8",
        ],
    },
    {
        "dir": "usr.sbin/vidcontrol",
        "files": {
            "//usr.sbin/vidcontrol:vidcontrol": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/vidcontrol:vidcontrol.1",
        ],
    },
    # review: script vigr not found
    {
        "dir": "usr.sbin/vigr",
        "man": [
            "//usr.sbin/vigr:vigr.8",
        ],
    },
    {
        "dir": "usr.sbin/vipw",
        "files": {
            "//usr.sbin/vipw:vipw": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/vipw:vipw.8",
        ],
    },
    {
        "dir": "usr.sbin/wake",
        "files": {
            "//usr.sbin/wake:wake": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wake:wake.8",
        ],
    },
    {
        "dir": "usr.sbin/watch",
        "files": {
            "//usr.sbin/watch:watch": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/watch:watch.8",
        ],
    },
    {
        "dir": "usr.sbin/watchdogd",
        "files": {
            "//usr.sbin/watchdogd:watchdogd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/watchdogd:watchdogd.8",
            "//usr.sbin/watchdogd:watchdog.8",
        ],
        "links": [
            "usr/sbin/watchdog:usr/sbin/watchdogd",
        ],
    },
    {
        "dir": "usr.sbin/wlandebug",
        "files": {
            "//usr.sbin/wlandebug:wlandebug": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wlandebug:wlandebug.8",
        ],
    },
    {
        "dir": "usr.sbin/wlanstat",
        "files": {
            "//usr.sbin/wlanstat:wlanstat": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wlanstat:wlanstat.8",
        ],
    },
    {
        "dir": "usr.sbin/wpa/hostapd",
        "files": {
            "//contrib/wpa:hostapd/hostapd.conf": "usr/share/examples/hostapd:444",
            "//contrib/wpa:hostapd/hostapd.eap_user": "usr/share/examples/hostapd:444",
            "//contrib/wpa:hostapd/hostapd.wpa_psk": "usr/share/examples/hostapd:444",
            "//usr.sbin/wpa/hostapd:hostapd": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wpa/hostapd:hostapd.8",
            "//usr.sbin/wpa/hostapd:hostapd.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/wpa/hostapd_cli",
        "files": {
            "//usr.sbin/wpa/hostapd_cli:hostapd_cli": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wpa/hostapd_cli:hostapd_cli.8",
        ],
    },
    {
        "dir": "usr.sbin/wpa/wpa_cli",
        "files": {
            "//usr.sbin/wpa/wpa_cli:wpa_cli": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wpa/wpa_cli:wpa_cli.8",
        ],
    },
    {
        "dir": "usr.sbin/wpa/wpa_passphrase",
        "files": {
            "//usr.sbin/wpa/wpa_passphrase:wpa_passphrase": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wpa/wpa_passphrase:wpa_passphrase.8",
        ],
    },
    {
        "dir": "usr.sbin/wpa/wpa_supplicant",
        "files": {
            "//contrib/wpa:wpa_supplicant/wpa_supplicant.conf": "usr/share/examples/etc:444",
            "//usr.sbin/wpa/wpa_supplicant:wpa_supplicant": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/wpa/wpa_supplicant:wpa_supplicant.8",
            "//usr.sbin/wpa/wpa_supplicant:wpa_supplicant.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/yp_mkdb",
        "files": {
            "//usr.sbin/yp_mkdb:yp_mkdb": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/yp_mkdb:yp_mkdb.8",
        ],
    },
    {
        "dir": "usr.sbin/ypbind",
        "files": {
            "//usr.sbin/ypbind:ypbind": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ypbind:ypbind.8",
        ],
    },
    {
        "dir": "usr.sbin/ypldap",
        "files": {
            "//usr.sbin/ypldap:ypldap": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ypldap:ypldap.8",
            "//usr.sbin/ypldap:ypldap.conf.5",
        ],
    },
    {
        "dir": "usr.sbin/yppoll",
        "files": {
            "//usr.sbin/yppoll:yppoll": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/yppoll:yppoll.8",
        ],
    },
    {
        "dir": "usr.sbin/yppush",
        "files": {
            "//usr.sbin/yppush:yppush": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/yppush:yppush.8",
        ],
    },
    # review: conditional SYMLINKS
    {
        "dir": "usr.sbin/ypserv",
        "files": {
            "//usr.sbin/ypserv:Makefile.yp": "var/yp:444",
            "//usr.sbin/ypserv:ypinit.sh": "usr/sbin:555",
            "//usr.sbin/ypserv:ypserv": "usr/sbin:555",
        },
        "renames": {"Makefile.yp": "Makefile.dist", "ypinit.sh": "ypinit"},
        "man": [
            "//usr.sbin/ypserv:ypserv.8",
            "//usr.sbin/ypserv:ypinit.8",
        ],
    },
    {
        "dir": "usr.sbin/ypset",
        "files": {
            "//usr.sbin/ypset:ypset": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/ypset:ypset.8",
        ],
    },
    {
        "dir": "usr.sbin/zdump",
        "files": {
            "//usr.sbin/zdump:zdump": "usr/sbin:555",
        },
        "man": [
            "//contrib/tzcode:zdump.8",
        ],
    },
    {
        "dir": "usr.sbin/zic",
        "files": {
            "//usr.sbin/zic:zic": "usr/sbin:555",
        },
        "man": [
            "//contrib/tzcode:zic.8",
        ],
    },
    {
        "dir": "usr.sbin/zonectl",
        "files": {
            "//usr.sbin/zonectl:zonectl": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/zonectl:zonectl.8",
        ],
    },
    {
        "dir": "usr.sbin/zzz",
        "files": {
            "//usr.sbin/zzz:zzz": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/zzz:zzz.8",
        ],
    },
]
