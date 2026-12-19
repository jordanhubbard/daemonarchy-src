"""Install layouts of the contrib/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    # review: includes ${TOP}/mk/elftoolchain.components.mk
    # review: includes ${TOP}/mk/elftoolchain.prog.mk
    # review: PROG ['elfcopy'] has no member
    {
        "dir": "contrib/elftoolchain/elfcopy",
        "man": [
            "//contrib/elftoolchain/elfcopy:elfcopy.1",
            "//contrib/elftoolchain/elfcopy:mcs.1",
            "//contrib/elftoolchain/elfcopy:strip.1",
        ],
        "mlinks": [
            "elfcopy.1 objcopy.1",
        ],
        "links": [
            "usr/bin/mcs:usr/bin/elfcopy",
            "usr/bin/objcopy:usr/bin/elfcopy",
            "usr/bin/strip:usr/bin/elfcopy",
        ],
    },
    # review: includes ${TOP}/mk/elftoolchain.lib.mk
    {
        "dir": "contrib/elftoolchain/libelftc",
        "files": {
            "//contrib/elftoolchain/libelftc:libelftc.h": "usr/include:444",
        },
        "man": [
            "//contrib/elftoolchain/libelftc:elftc.3",
            "//contrib/elftoolchain/libelftc:elftc_bfd_find_target.3",
            "//contrib/elftoolchain/libelftc:elftc_copyfile.3",
            "//contrib/elftoolchain/libelftc:elftc_demangle.3",
            "//contrib/elftoolchain/libelftc:elftc_reloc_type_str.3",
            "//contrib/elftoolchain/libelftc:elftc_set_timestamps.3",
            "//contrib/elftoolchain/libelftc:elftc_string_table_create.3",
            "//contrib/elftoolchain/libelftc:elftc_version.3",
        ],
        "mlinks": [
            "elftc_bfd_find_target.3 elftc_bfd_target_byteorder.3",
            "elftc_bfd_find_target.3 elftc_bfd_target_class.3",
            "elftc_bfd_find_target.3 elftc_bfd_target_flavor.3",
            "elftc_string_table_create.3 elftc_string_table_from_section.3",
            "elftc_string_table_create.3 elftc_string_table_destroy.3",
            "elftc_string_table_create.3 elftc_string_table_image.3",
            "elftc_string_table_create.3 elftc_string_table_insert.3",
            "elftc_string_table_create.3 elftc_string_table_lookup.3",
        ],
    },
    # review: includes ${TOP}/mk/elftoolchain.lib.mk
    {
        "dir": "contrib/elftoolchain/libpe",
        "files": {
            "//contrib/elftoolchain/libpe:libpe.h": "usr/include:444",
            "//contrib/elftoolchain/libpe:pe.h": "usr/include:444",
        },
    },
    # review: MANDIR set
    # review: PROG ['ldns-host'] has no member
    {
        "dir": "contrib/ldns-host",
        "man": [
            "//contrib/ldns-host:ldns-host.1",
        ],
    },
    {
        "dir": "contrib/lib9p",
        "files": {
            "//contrib/lib9p:lib9p.h": "usr/include:444",
        },
    },
    # review: FILES has no FILESDIR
    {
        "dir": "contrib/libedit",
        "files": {
            "//contrib/libedit:histedit.h": "usr/include:444",
        },
        "man": [
            "//contrib/libedit:editline.3",
            "//contrib/libedit:editrc.5",
            "//contrib/libedit:editline.7",
        ],
        "mlinks": [
            "editline.3 el_deletestr.3",
            "editline.3 el_end.3",
            "editline.3 el_get.3",
            "editline.3 el_getc.3",
            "editline.3 el_gets.3",
            "editline.3 el_init.3",
            "editline.3 el_init_fd.3",
            "editline.3 el_insertstr.3",
            "editline.3 el_line.3",
            "editline.3 el_parse.3",
            "editline.3 el_push.3",
            "editline.3 el_reset.3",
            "editline.3 el_resize.3",
            "editline.3 el_set.3",
            "editline.3 el_source.3",
            "editline.3 history.3",
            "editline.3 history_end.3",
            "editline.3 history_init.3",
            "editline.3 tok_end.3",
            "editline.3 tok_init.3",
            "editline.3 tok_line.3",
            "editline.3 tok_reset.3",
            "editline.3 tok_str.3",
            "editline.3 el_wdeletestr.3",
            "editline.3 el_wget.3",
            "editline.3 el_wgetc.3",
            "editline.3 el_wgets.3",
            "editline.3 el_winsertstr.3",
            "editline.3 el_wline.3",
            "editline.3 el_wparse.3",
            "editline.3 el_wpush.3",
            "editline.3 el_wset.3",
            "editline.3 history_w.3",
            "editline.3 history_wend.3",
            "editline.3 history_winit.3",
            "editline.3 tok_wend.3",
            "editline.3 tok_winit.3",
            "editline.3 tok_wline.3",
            "editline.3 tok_wreset.3",
            "editline.3 tok_wstr.3",
        ],
    },
    # review: PROG ['mtree'] has no member
    {
        "dir": "contrib/mtree",
        "man": [
            "//contrib/mtree:mtree.8",
        ],
    },
    {
        "dir": "contrib/pnpinfo",
        "files": {
            "//contrib/pnpinfo:pnpinfo": "usr/bin:555",
        },
        "man": [
            "//contrib/pnpinfo:pnpinfo.8",
        ],
    },
    {
        "dir": "contrib/smart",
        "files": {
            "//contrib/smart:smart": "usr/bin:555",
        },
        "man": [
            "//contrib/smart:smart.8",
        ],
        "mlinks": [
            "smart.8 diskhealth.8",
        ],
        "links": [
            "usr/bin/diskhealth:usr/bin/smart",
        ],
    },
]
