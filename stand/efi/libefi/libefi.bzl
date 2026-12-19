"""stand/efi/libefi/Makefile (LIB=efi) and libefi32 (stand/efi/libefi32, DO32=1), by hand from the Makefile."""

load("//stand:stand.bzl", "EFI_COPTS", "stand_grp")
load("@rules_cc//cc:defs.bzl", "cc_library")

_COMMON = [
    "delay.c", "devicename.c", "devpath.c", "efi_console.c", "efi_driver_utils.c", "efichar.c", "eficom.c", "efienv.c",
    "efihttp.c", "efinet.c", "efipart.c", "efizfs.c", "env.c", "errno.c", "handles.c", "libefi.c", "tpm.c", "wchar.c",
]

def libefi(mode):
    """libefi ("") or libefi32 ("32efi")."""

    # Flags of Makefile + efi/Makefile.inc + defs.mk for LOADER_NET_SUPPORT/LOADER_MD_SUPPORT yes (set before bsd.init.mk).
    # libefi/Makefile adds -fPIC and -mno-red-zone on amd64 whether or not DO32 is set.
    flags = EFI_COPTS + [
        "-I$(BINDIR)/stand/efi/libefi",
        "-Istand/efi/include",
        "-Isys/contrib/edk2/Include",
        "-Istand/libsa/zfs",
        "-Isys/cddl/boot/zfs",
        "-Isys/cddl/contrib/opensolaris/uts/common",
        "-DEFI_ZFS_BOOT",
        "-Istand/common",
        "-D__printf__=__freebsd_kprintf__",
        "-DTERM_EMU",
        "-DLOADER_NET_SUPPORT",
        "-DLOADER_MD_SUPPORT",
    ]
    if mode == "":
        flags = flags + select({
            "//stand:amd64": ["-Istand/efi/include/amd64"],
            "//stand:aarch64": [],
        })
        time = select({
            "//stand:amd64": ["time.c"],
            "//stand:aarch64": ["time_arm64.c"],
        })
    else:
        flags = flags + ["-fPIC", "-Istand/efi/include/i386"]
        time = ["time.c"]

    stand_grp(
        name = "efi" + mode + "_main",
        mode = mode,
        srcs = [f for f in _COMMON if f not in ["efi_console.c", "tpm.c"]] + time,
        copts = flags,
    )

    stand_grp(
        name = "efi" + mode + "_console",
        mode = mode,
        srcs = ["efi_console.c"],
        hdrs = [":teken_state.h"],
        copts = flags + ["-Isys/teken", "-Icontrib/pnglite", "-Istand/efi/loader"],
    )

    stand_grp(name = "efi" + mode + "_tpm", mode = mode, srcs = ["tpm.c"], copts = flags + ["-Istand/efi/loader"])

    stand_grp(
        name = "efi" + mode + "_teken",
        mode = mode,
        srcs = ["//sys:teken/teken.c"],
        hdrs = [":teken_state.h"],
        copts = flags + ["-Isys/teken"],
    )

    cc_library(
        name = "libefi" + mode,
        deps = [":efi" + mode + "_main", ":efi" + mode + "_console", ":efi" + mode + "_tpm", ":efi" + mode + "_teken"],
    )
