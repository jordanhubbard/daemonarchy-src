"""Sector-sized BIOS boot block rule (stand/i386 Makefiles, LDFLAGS_BIN of stand/defs.mk)."""

load("@rules_cc//cc:defs.bzl", "cc_binary")

_AS = [
    "-m32",
    "-march=i386",
    "-nostdinc",
    "-ffreestanding",
    "-fno-pie",
    "-fno-stack-protector",
    "-D_STANDALONE",
    "-DLOCORE",
    "-Istand/i386/common",
]

def bios(name, src, org, defs = [], hdrs = []):
    cc_binary(
        name = name,
        srcs = [src] + hdrs,
        copts = _AS + defs,
        additional_linker_inputs = ["boot.ldscript"],
        features = ["-freebsd_link_flags", "-freebsd_exe_link_flags"],
        linkopts = [
            "-m32",
            "-nostdlib",
            "-static",
            "-Wl,--no-rosegment",
            "-e",
            "start",
            "-Wl,--defsym,ORG=" + org + ",-T,$(execpath boot.ldscript)",
            "-Wl,-N,-S,--oformat,binary",
            "-Wl,--build-id=none",
        ],
        target_compatible_with = ["@platforms//cpu:x86_64"],
    )

