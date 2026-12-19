"""Install layouts of the components nix/gen-components.py cannot derive (Makefiles that name the program by PROGNAME, by
subdirectory, or by the directory shared by several programs), read by hand. Not generated: nix/gen-components.py leaves it alone."""

_EFI = "boot"

COMPONENTS = [
    # stand/efi/boot1/Makefile: FILES=${BOOT1}.efi (BOOT1=boot1) in /boot, mode ${BINMODE}; gptboot is its own directory.
    {
        "dir": "stand/efi/boot1",
        "files": {"//stand/efi/boot1:boot1.efi": "boot:555"},
    },
    {
        "dir": "stand/efi/gptboot",
        "files": {"//stand/efi/boot1:gptboot.efi": "boot:555"},
    },
    # stand/efi/loader/Makefile: LOADER=loader_${LOADER_INTERP} (lua), FILES+=${LOADER}.efi, LINKS+=${BINDIR}/${LOADER}.efi ${BINDIR}/loader.efi.
    {
        "dir": "stand/efi/loader",
        "files": {"//stand/efi/loader:loader_lua.efi": "boot:555"},
        "links": ["boot/loader.efi:boot/loader_lua.efi"],
    },
    {
        "dir": "stand/efi/loader_4th",
        "files": {"//stand/efi/loader:loader_4th.efi": "boot:555"},
    },
    {
        "dir": "stand/efi/loader_simp",
        "files": {"//stand/efi/loader:loader_simp.efi": "boot:555"},
    },
    # stand/efi/loader_ia32/Makefile: DO32=1, LOADER=loader_ia32 (amd64 only; skipped on aarch64 as incompatible).
    {
        "dir": "stand/efi/loader_ia32",
        "files": {"//stand/efi/loader:loader_ia32.efi": "boot:555"},
    },
    # usr.bin/gh-bc/Makefile: PROG=gh-bc, PROGNAME=bc, LINKS=${BINDIR}/bc ${BINDIR}/dc (the man pages are copies of
    # contrib/bc/manuals chosen by NLS and are not packaged).
    {
        "dir": "usr.bin/gh-bc",
        "files": {"//usr.bin/gh-bc:bc": "usr/bin:555"},
        "links": ["usr/bin/dc:usr/bin/bc"],
    },
    # usr.bin/bmake/Makefile.inc: PROG=make, LINKS=${BINDIR}/make ${BINDIR}/bmake, MLINKS=${MAN} b${MAN}; MK_GEN_MAN is off, so make.1 is
    # contrib/bmake/make.1 as it stands.
    {
        "dir": "usr.bin/bmake",
        "files": {"//usr.bin/bmake:make": "usr/bin:555"},
        "man": ["//contrib/bmake:make.1"],
        "mlinks": ["make.1 bmake.1"],
        "links": ["usr/bin/bmake:usr/bin/make"],
    },
    # usr.sbin/virtual_oss: SUBDIR=virtual_oss_cmd virtual_oss virtual_bt_speaker, one PROG and MAN=${PROG}.8 in each.
    {
        "dir": "usr.sbin/virtual_oss",
        "files": {
            "//usr.sbin/virtual_oss:virtual_oss": "usr/sbin:555",
            "//usr.sbin/virtual_oss:virtual_oss_cmd": "usr/sbin:555",
            "//usr.sbin/virtual_oss:virtual_bt_speaker": "usr/sbin:555",
        },
        "man": [
            "//usr.sbin/virtual_oss:virtual_oss/virtual_oss.8",
            "//usr.sbin/virtual_oss:virtual_oss_cmd/virtual_oss_cmd.8",
            "//usr.sbin/virtual_oss:virtual_bt_speaker/virtual_bt_speaker.8",
        ],
    },
]
