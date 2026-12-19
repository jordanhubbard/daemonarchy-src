"""Flags of the EFI loader (stand/efi/loader/Makefile, stand/loader.mk, stand/lua.mk, stand/ficl.mk, stand/defs.mk)."""

load("//stand:stand.bzl", "EFI_COPTS", "cpu_compat", "stand_grp")

ZLIB = ["-DHAVE_MEMCPY", "-Isys/contrib/zlib"]
BZIP2 = ["-Icontrib/bzip2", "-DBZ_NO_STDIO", "-DBZ_NO_COMPRESS"]
ZSTD = ["-Isys/contrib/openzfs/module/zstd/lib"]
XZ = ["-DXZ_USE_CRC64", "-Isys/contrib/xz-embedded/freebsd", "-Isys/contrib/xz-embedded/linux/include/linux"]
TEKEN = ["-Isys/teken", "-Icontrib/pnglite"]

# CFLAGS of this Makefile, loader.mk, lua.mk, ficl.mk and defs.mk that every object of the loader gets
# (EFI_COPTS is stand/efi/Makefile.inc).
FLAGS = EFI_COPTS + [
    "-DLOADER_NET_SUPPORT",
    "-DLOADER_MD_SUPPORT",
    "-Istand/efi/acpica/include",
    "-Istand/efi/loader",
    "-Istand/libsa/zfs",
    "-Isys/contrib/openzfs/include",
    "-Isys/contrib/openzfs/include/os/freebsd/zfs",
    "-DEFI_ZFS_BOOT",
    "-Istand/common",
    "-DHELP_FILENAME=\\\"loader.help.efi\\\"",
    "-DLOADER_MSDOS_SUPPORT",
    "-DLOADER_UFS_SUPPORT",
    "-DLOADERBZIP2_SUPPORT",
    "-DLOADERXZ_SUPPORT",
    "-DLOADER_GPT_SUPPORT",
    "-DLOADER_MBR_SUPPORT",
    "-DLOADER_ZFS_SUPPORT",
    "-Isys/cddl/boot/zfs",
    "-Isys/cddl/contrib/opensolaris/uts/common",
    "-Wall",
    "-Istand/efi/loader",
    "-Istand/efi/include",
    "-Isys/contrib/edk2/Include",
    "-Isys/contrib/dev/acpica/include",
    "-Istand/i386/libi386",
    "-DEFI",
    "-Icontrib/lua/src",
    "-Istand/liblua",
    "-Istand/ficl",
    "-DBF_DICTSIZE=30000",
]

CPU = select({
    "//stand:amd64": [
        "-Istand/efi/loader/arch/amd64",
        "-Istand/efi/include/amd64",
        "-Istand/ficl/amd64",
    ],
    "//stand:aarch64": [
        "-Istand/efi/loader/arch/arm64",
        "-Istand/arm64/libarm64",
        "-Istand/ficl/aarch64",
        "-Istand/fdt",
        "-Isys/contrib/libfdt",
        "-DLOADER_FDT_SUPPORT",
    ],
})

# -I paths of the 32 bit loader (DO32: __arch is i386, EFIINCMD efi/include/i386, FICL_CPUARCH i386).
CPU32 = ["-Istand/efi/loader/arch/i386", "-Istand/efi/include/i386", "-Istand/ficl/i386"]

def loader_objs(entries, _unused = "", hdrs = [], mode = ""):
    """One alwayslink library per (source, extra copts), named after the source path; returns the labels in order.

    The loader's own objects are linked as objects (make lists them in the link line), not as an archive: COMMAND_SET and
    other linker-set members are never referenced, and an archive would drop them. One library per source keeps the
    order of the objects in the image the order make links them in.
    """
    out = []
    for src, copts in entries:
        name = ("ld" + mode + "_") + src.replace("//stand:", "").replace("//contrib/pnglite:", "contrib_pnglite_").replace("/", "_").replace(".", "_").replace(":", "_")
        if not native.existing_rule(name):
            stand_grp(
                name = name,
                srcs = [src],
                copts = FLAGS + (CPU if mode == "" else CPU32) + copts,
                hdrs = hdrs,
                alwayslink = True,
                mode = mode,
                target_compatible_with = cpu_compat(src),
            )
        out.append(":" + name)
    return out
