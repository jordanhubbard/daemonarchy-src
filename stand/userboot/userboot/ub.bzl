"""Flags and object lists of stand/userboot/userboot (stand/userboot/userboot/Makefile, stand/loader.mk), by hand."""

load("//stand:stand.bzl", "stand_grp")

_X86 = ["@platforms//cpu:x86_64"]

_ZFS = [
    "-DLOADER_ZFS_SUPPORT",
    "-Istand/libsa/zfs",
    "-Isys/cddl/boot/zfs",
    "-Isys/cddl/contrib/opensolaris/uts/common",
]

# CFLAGS of userboot/Makefile, loader.mk and defs.mk that every object gets.
FLAGS = [
    "-Wall",
    "-Istand/userboot",
    "-Istand/common",
    "-DUSERBOOT_KERNEL_SUPPORT",
    "-DUSERBOOT_ZFS_SUPPORT",
    "-DLOADER_MSDOS_SUPPORT",
    "-DLOADER_UFS_SUPPORT",
    "-DLOADER_GPT_SUPPORT",
    "-DLOADER_MBR_SUPPORT",
    "-DHELP_FILENAME=\\\"loader.help.userboot\\\"",
    "-I.",
] + _ZFS

_ZLIB = ["-DHAVE_MEMCPY", "-Isys/contrib/zlib"]
_TEKEN = ["-Isys/teken", "-Icontrib/pnglite"]

# (source, extra copts), in the order of SRCS of userboot/Makefile and loader.mk. Sources of this directory are named as they are, the others by
# their stand/common label (the .PATH).
OWN = [
    ("autoload.c", []),
    ("//stand:common/bcache.c", []),
    ("biossmap.c", []),
    ("bootinfo.c", []),
    ("bootinfo32.c", []),
    ("bootinfo64.c", []),
    ("conf.c", []),
    ("copy.c", []),
    ("devicename.c", []),
    ("elf32_freebsd.c", []),
    ("elf64_freebsd.c", []),
    ("host.c", []),
    ("main.c", ["-Isys/contrib/openzfs/include", "-Isys/contrib/openzfs/include/os/freebsd/zfs", "-Wno-implicit-function-declaration"]),
    ("userboot_cons.c", []),
    ("userboot_disk.c", []),
]

LOADER_MK = [
    ("//stand:common/" + f, _TEKEN if f == "module.c" else [])
    for f in ["boot.c", "commands.c", "console.c", "devopen.c", "interp.c", "interp_backslash.c", "interp_parse.c", "ls.c", "misc.c", "modinfo.c", "module.c", "nvstore.c"]
] + [
    ("//contrib/pnglite:pnglite.c", ["-Icontrib/pnglite", "-DHAVE_MEMCPY", "-Isys/contrib/zlib"]),
    ("//stand:common/tslog.c", []),
] + [("//stand:common/" + f, []) for f in ["load_elf32.c", "load_elf32_obj.c", "reloc_elf32.c", "load_elf64.c", "load_elf64_obj.c", "reloc_elf64.c"]] + [
    ("//stand:common/disk.c", []),
    ("//stand:common/part.c", _ZLIB),
    ("//stand:common/vdisk.c", []),
]

def objs(entries, extra, hdrs = []):
    out = []
    for src, copts in entries:
        name = "o_" + extra + "_" + src.replace("//stand:common/", "").replace("//contrib/pnglite:", "pnglite_").replace(".c", "")
        if not native.existing_rule(name):
            stand_grp(
                name = name,
                srcs = [src],
                copts = FLAGS + copts,
                hdrs = [":stand_hdrs", "//stand:stand_hdrs", "//sys/i386/include:stand_hdrs", "//sys/amd64/include:stand_hdrs", "//sys/x86/include:stand_hdrs"] + hdrs,
                alwayslink = True,
                target_compatible_with = _X86,
            )
        out.append(":" + name)
    return out


