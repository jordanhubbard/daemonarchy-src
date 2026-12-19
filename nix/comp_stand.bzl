"""Install layouts of the stand/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    # review: conditional BINDIR
    # review: conditional MAN
    # review: includes ${BOOTSRC}/veriexec.mk
    # review: includes local.defs.mk
    # review: //stand/i386:boot0 dropped: a directory
    # review: //stand/i386:boot0sio dropped: a directory
    # review: //stand/i386:btx dropped: a directory
    # review: //stand/i386:cdboot dropped: a directory
    # review: //stand/i386:mbr dropped: a directory
    # review: //stand/i386:pmbr dropped: a directory
    {
        "dir": "stand/i386",
        "files": {
            "//stand/i386:boot1.out": "usr/bin:555",
            "//stand/i386:boot2.out": "usr/bin:555",
            "//stand/i386:btxldr": "usr/bin:555",
            "//stand/i386:gptboot.out": "usr/bin:555",
            "//stand/i386:gptldr.out": "usr/bin:555",
            "//stand/i386:gptzfsboot.out": "usr/bin:555",
            "//stand/i386:isoboot.out": "usr/bin:555",
            "//stand/i386:loader_4th.out": "usr/bin:555",
            "//stand/i386:loader_lua.out": "usr/bin:555",
            "//stand/i386:loader_simp.out": "usr/bin:555",
            "//stand/i386:pxeldr.out": "usr/bin:555",
        },
    },
]
