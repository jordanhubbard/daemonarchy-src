"""ficl (stand/ficl/Makefile, LIB=ficl) and its 32 bit variants (ficl32, efi/ficl32efi), by hand from the Makefile."""

load("@rules_cc//cc:defs.bzl", "cc_library")
load("//stand:stand.bzl", "stand_grp")

def ficl(mode):
    """libficl ("") or libficl32 ("32") or libficl32efi ("32efi")."""
    # stand/ficl.mk: -I ficl/<FICL_CPUARCH>, i386 for DO32.
    ficl_f = ["-Istand/ficl", "-Istand/common", "-DBF_DICTSIZE=30000"] + (select({
        ":amd64": ["-Istand/ficl/amd64"],
        ":aarch64": ["-Istand/ficl/aarch64"],
    }) if mode == "" else ["-Istand/ficl/i386"])
    sysdep = select({
        ":amd64": [":ficl/amd64/sysdep.c"],
        ":aarch64": [":ficl/aarch64/sysdep.c"],
    }) if mode == "" else [":ficl/i386/sysdep.c"]

    stand_grp(
        mode = mode,
        name = "ficl" + mode + "_main",
        srcs = [":ficl/" + f for f in [
            "dict.c", "ficl.c", "fileaccess.c", "float.c", "loader.c", "math64.c", "prefix.c", "search.c", "stack.c",
            "tools.c", "vm.c", "words.c",
        ]] + sysdep + [":ficl_softcore"],
        copts = ficl_f,
    )

    stand_grp(mode = mode, name = "ficl" + mode + "_gfx", srcs = [":ficl/gfx_loader.c"], copts = ficl_f + ["-Isys/teken", "-Icontrib/pnglite"])

    cc_library(name = "libficl" + mode, deps = [":ficl" + mode + "_main", ":ficl" + mode + "_gfx"])
