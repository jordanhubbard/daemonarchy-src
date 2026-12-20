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
    {
        "dir": "stand/defaults",
        "files": {
            "//stand/defaults:loader.conf": "boot/defaults:444",
        },
        "man": [
            "//stand/defaults:loader.conf.5",
        ],
    },
    {
        "dir": "stand/images",
        "files": {
            "//stand/images:freebsd-brand-rev.png": "boot/images:444",
            "//stand/images:freebsd-brand.png": "boot/images:444",
            "//stand/images:freebsd-install-brand-rev.png": "boot/images:444",
            "//stand/images:freebsd-logo-rev.png": "boot/images:444",
        },
    },
    {
        "dir": "stand/fonts",
        "files": {
            "//stand/fonts:6x12.fnt.gz": "boot/fonts:444",
            "//stand/fonts:8x14.fnt.gz": "boot/fonts:444",
            "//stand/fonts:8x14v.fnt.gz": "boot/fonts:444",
            "//stand/fonts:8x16.fnt.gz": "boot/fonts:444",
            "//stand/fonts:8x16b.fnt.gz": "boot/fonts:444",
            "//stand/fonts:8x16v.fnt.gz": "boot/fonts:444",
            "//stand/fonts:10x18.fnt.gz": "boot/fonts:444",
            "//stand/fonts:10x20.fnt.gz": "boot/fonts:444",
            "//stand/fonts:11x22.fnt.gz": "boot/fonts:444",
            "//stand/fonts:12x24.fnt.gz": "boot/fonts:444",
            "//stand/fonts:14x28.fnt.gz": "boot/fonts:444",
            "//stand/fonts:16x32.fnt.gz": "boot/fonts:444",
            "//stand/fonts:32x64.fnt.gz": "boot/fonts:444",
            "//stand/fonts:INDEX.fonts": "boot/fonts:444",
        },
    },
    {
        "dir": "stand/forth",
        "files": {
            "//stand/forth:beastie.4th": "boot:444",
            "//stand/forth:brand.4th": "boot:444",
            "//stand/forth:brand-fbsd.4th": "boot:444",
            "//stand/forth:check-password.4th": "boot:444",
            "//stand/forth:color.4th": "boot:444",
            "//stand/forth:delay.4th": "boot:444",
            "//stand/forth:efi.4th": "boot:444",
            "//stand/forth:frames.4th": "boot:444",
            "//stand/forth:loader.4th": "boot:444",
            "//stand/forth:logo-beastie.4th": "boot:444",
            "//stand/forth:logo-beastiebw.4th": "boot:444",
            "//stand/forth:logo-fbsdbw.4th": "boot:444",
            "//stand/forth:logo-orb.4th": "boot:444",
            "//stand/forth:logo-orbbw.4th": "boot:444",
            "//stand/forth:menu.4th": "boot:444",
            "//stand/forth:menu-commands.4th": "boot:444",
            "//stand/forth:menusets.4th": "boot:444",
            "//stand/forth:screen.4th": "boot:444",
            "//stand/forth:shortcuts.4th": "boot:444",
            "//stand/forth:support.4th": "boot:444",
            "//stand/forth:version.4th": "boot:444",
            "//stand/forth:menu.rc": "boot:444",
            "//stand/forth:boot_loader_rc": "boot:444",
        },
        "renames": {"boot_loader_rc": "loader.rc"},
        "man": [
            "//stand/forth:beastie.4th.8",
            "//stand/forth:brand.4th.8",
            "//stand/forth:check-password.4th.8",
            "//stand/forth:color.4th.8",
            "//stand/forth:delay.4th.8",
            "//stand/forth:loader.4th.8",
            "//stand/forth:menu.4th.8",
            "//stand/forth:menusets.4th.8",
            "//stand/forth:version.4th.8",
        ],
    },
    {
        "dir": "stand/lua",
        "files": {
            "//stand/lua:boottrace.lua": "boot/lua:444",
            "//stand/lua:cli.lua": "boot/lua:444",
            "//stand/lua:color.lua": "boot/lua:444",
            "//stand/lua:config.lua": "boot/lua:444",
            "//stand/lua:core.lua": "boot/lua:444",
            "//stand/lua:drawer.lua": "boot/lua:444",
            "//stand/lua:hook.lua": "boot/lua:444",
            "//stand/lua:loader.lua": "boot/lua:444",
            "//stand/lua:gfx-beastie.lua": "boot/lua:444",
            "//stand/lua:gfx-beastiebw.lua": "boot/lua:444",
            "//stand/lua:gfx-fbsdbw.lua": "boot/lua:444",
            "//stand/lua:gfx-install.lua": "boot/lua:444",
            "//stand/lua:gfx-orb.lua": "boot/lua:444",
            "//stand/lua:gfx-orbbw.lua": "boot/lua:444",
            "//stand/lua:menu.lua": "boot/lua:444",
            "//stand/lua:netdebug.lua": "boot/lua:444",
            "//stand/lua:password.lua": "boot/lua:444",
            "//stand/lua:screen.lua": "boot/lua:444",
            "//stand/lua:splash.lua": "boot/lua:444",
        },
        "man": [
            "//stand/lua:loader.conf.lua.5",
            "//stand/lua:cli.lua.8",
            "//stand/lua:color.lua.8",
            "//stand/lua:config.lua.8",
            "//stand/lua:core.lua.8",
            "//stand/lua:drawer.lua.8",
            "//stand/lua:gfx.lua.8",
            "//stand/lua:hook.lua.8",
            "//stand/lua:loader.lua.8",
            "//stand/lua:menu.lua.8",
            "//stand/lua:password.lua.8",
            "//stand/lua:screen.lua.8",
            "//stand/lua:splash.lua.8",
        ],
    },
    {
        "dir": "stand/man",
        "files": {
        },
        "man": [
            "//stand/man:boot1.efi.8",
            "//stand/man:loader.8",
            "//stand/man:loader.efi.8",
            "//stand/man:loader.kboot.8",
            "//stand/man:loader_4th.8",
            "//stand/man:loader_lua.8",
            "//stand/man:loader_simp.8",
        ],
    },
]
