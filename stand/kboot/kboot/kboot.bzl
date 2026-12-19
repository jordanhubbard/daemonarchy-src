"""Flags and object lists of stand/kboot/kboot (stand/kboot/kboot/Makefile, stand/loader.mk, lua.mk, fdt.mk and the arch Makefile.inc), by hand."""

load("//stand:stand.bzl", "stand_grp")

_ZFS = [
    "-DLOADER_ZFS_SUPPORT",
    "-Istand/libsa/zfs",
    "-Isys/contrib/openzfs/include",
    "-Isys/contrib/openzfs/include/os/freebsd/zfs",
    "-Isys/cddl/boot/zfs",
    "-Isys/cddl/contrib/opensolaris/uts/common",
]

# CFLAGS of kboot/Makefile, Makefile.inc, loader.mk, lua.mk and the arch Makefile.inc that every object gets (-DLOADER_DISK_SUPPORT is in stand/defs.mk's).
FLAGS = [
    "-Wall",
    "-Istand/kboot/kboot",
    "-Istand/common",
    "-iquote",
    "stand/kboot/include",
    "-Istand/kboot/include",
    "-Isys/contrib/dev/acpica/include",
    "-DLOADER_CD9660_SUPPORT",
    "-DLOADER_EXT2FS_SUPPORT",
    "-DLOADER_UFS_SUPPORT",
    "-DLOADER_GPT_SUPPORT",
    "-DLOADER_MBR_SUPPORT",
    "-DHELP_FILENAME=\\\"loader.help.kboot\\\"",
    "-Icontrib/lua/src",
    "-Istand/liblua",
] + _ZFS

CPU = select({
    "//stand:amd64": [
        "-Istand/kboot/kboot/arch/amd64",
        "-Istand/kboot/include/arch/amd64",
    ],
    "//stand:aarch64": [
        "-Istand/kboot/kboot/arch/aarch64",
        "-Istand/kboot/include/arch/aarch64",
        "-Istand/arm64/libarm64",
        "-DRELOC=0x0",
        "-Istand/fdt",
        "-Isys/contrib/libfdt",
        "-DLOADER_FDT_SUPPORT",
    ],
})

_ZLIB = ["-DHAVE_MEMCPY", "-Isys/contrib/zlib"]
_TEKEN = ["-Isys/teken", "-Icontrib/pnglite"]

_HDRS = [
    ":stand_hdrs",
    "//stand:stand_hdrs",
    "//stand/kboot/libkboot:stand_hdrs",
    "//stand/efi/loader:stand_hdrs",
]

# (source, extra copts) in the order of SRCS: kboot/Makefile, the arch Makefile.inc, loader.mk, then lua_bindings.c.
_HEAD = [
    ("//stand/efi/loader:bootinfo.c", []),
    ("conf.c", []),
    ("hostcons.c", []),
    ("hostdisk.c", []),
    ("hostfs.c", []),
    ("init.c", []),
    ("main.c", []),
]

_ARCH = {
    "amd64": [(f, []) for f in ["arch/amd64/amd64_tramp.S", "arch/amd64/elf64_freebsd.c", "arch/amd64/load_addr.c", "arch/amd64/fdt_arch.c"]],
    "aarch64": [(f, []) for f in ["kbootfdt.c", "arch/aarch64/tramp.S", "arch/aarch64/exec.c", "arch/aarch64/load_addr.c", "arch/aarch64/fdt_arch.c", "//stand:arm64/libarm64/cache.c"]],
}

_LOADER_MK = [
    ("//stand:common/" + f, _TEKEN if f == "module.c" else [])
    for f in ["boot.c", "commands.c", "console.c", "devopen.c", "interp.c", "interp_backslash.c", "interp_parse.c", "ls.c", "misc.c", "modinfo.c", "module.c", "nvstore.c"]
] + [
    ("//contrib/pnglite:pnglite.c", ["-Icontrib/pnglite", "-DHAVE_MEMCPY", "-Isys/contrib/zlib"]),
    ("//stand:common/tslog.c", []),
]

_ELF = {
    "amd64": ["load_elf32.c", "load_elf32_obj.c", "reloc_elf32.c", "load_elf64.c", "load_elf64_obj.c", "reloc_elf64.c"],
    "aarch64": ["load_elf64.c", "reloc_elf64.c"],
}

_TAIL = [
    ("//stand:common/disk.c", []),
    ("//stand:common/part.c", _ZLIB),
    ("//stand:common/vdisk.c", []),
    ("//stand:common/interp_lua.c", ["-DLUA_PATH=\\\"/boot/lua\\\"", "-Ilibexec/flua/lfs"]),
    ("//stand:common/zfs_cmd.c", []),
    ("lua_bindings.c", ["-Ilibexec/flua/libhash"]),
]

def _name(src):
    return "o_" + src.replace("//stand:common/", "").replace("//stand/efi/loader:", "efi_").replace("//contrib/pnglite:", "pnglite_").replace("//stand:arm64/libarm64/", "arm64_").replace("/", "_").replace(".", "_")

def _group(src, copts, cpu = None):
    name = _name(src) + ("_" + cpu if cpu else "")
    if not native.existing_rule(name):
        stand_grp(
            name = name,
            srcs = [src],
            copts = FLAGS + CPU + copts,
            hdrs = _HDRS + ["//contrib/lua:headers", "//libexec/flua:lfs/lfs.h", "//libexec/flua:libhash/lhash.h"],
            alwayslink = True,
            target_compatible_with = ["@platforms//cpu:" + cpu] if cpu else [],
        )
    return ":" + name

def objs():
    """The labels of the loader's own objects, in link order, for the CPU of the build."""
    head = [_group(s, c) for s, c in _HEAD]
    mk = [_group(s, c) for s, c in _LOADER_MK]
    tail = [_group(s, c) for s, c in _TAIL]
    a_amd = [_group(s, c, "x86_64") for s, c in _ARCH["amd64"]]
    a_arm = [_group(s, c, "aarch64") for s, c in _ARCH["aarch64"]]
    e_amd = [_group("//stand:common/" + f, [], "x86_64") for f in _ELF["amd64"]]
    e_arm = [_group("//stand:common/" + f, [], "aarch64") for f in _ELF["aarch64"]]
    # The ELF loaders come after loader.mk's list, before the disk ones.
    return head + select({
        "//stand:amd64": a_amd,
        "//stand:aarch64": a_arm,
    }) + mk + select({
        "//stand:amd64": e_amd,
        "//stand:aarch64": e_arm,
    }) + tail
