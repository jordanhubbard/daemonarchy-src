"""Local helpers for the native stand/ rules (Daemonarchy 1.7 BAZEL-001): the boot loaders and their freestanding libraries.

stand/ is built with its own flags (-nostdinc, -ffreestanding, no SIMD, -Oz, no libc), a private include directory that
stand/libsa/Makefile and stand/defs.mk assemble out of symbolic links, and a final objcopy to PE for EFI. Nothing here
changes build/lib.bzl; these macros only exist for stand/.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")

def _stage_impl(ctx):
    """Lay out the include directory stand/defs.mk and stand/libsa/Makefile build with ln -s, as symlinks."""
    placed = {}
    outs = []

    def put(dest, src):
        if dest in placed:
            return
        out = ctx.actions.declare_file(ctx.attr.root + "/" + dest)
        placed[dest] = out
        outs.append(out)
        if src == None:
            ctx.actions.write(out, "")
        else:
            ctx.actions.symlink(output = out, target_file = src)

    # dirs: every file under a package, placed below a prefix (include/machine -> sys/<arch>/include).
    for target, dest in ctx.attr.dirs.items():
        pkg = target.label.package
        for f in target.files.to_list():
            put(dest + "/" + f.short_path[len(pkg) + 1:], f)

    # files: one source under one or more names (stand.h is ctype.h, stdio.h ...).
    for target, names in ctx.attr.files.items():
        for f in target.files.to_list():
            for n in names.split(","):
                put(n, f)
    for dest in ctx.attr.empty:
        put(dest, None)
    return [DefaultInfo(files = depset(outs))]

stage_include = rule(
    implementation = _stage_impl,
    attrs = {
        "root": attr.string(default = "inc"),
        "dirs": attr.label_keyed_string_dict(allow_files = True),
        "files": attr.label_keyed_string_dict(allow_files = True),
        "empty": attr.string_list(),
    },
)

# What every stand/ object is compiled with, from stand/defs.mk and nothing else; the Makefiles add their own on top.
# Order follows make: -nostdinc, then CFLAGS_EARLY, then the include paths, then the CPU flags.
def common_copts(early = [], inc = "stand/inc"):
    return [
        "-w",
        "-std=gnu17",
        "-nostdinc",
        "-nobuiltininc",
        "-idirafter",
        "/usr/lib/clang/21/include",
        # The toolchain puts -fno-strict-aliasing on every compile; make does not (sys.mk only with NO_STRICT_ALIASING).
        "-fstrict-aliasing",
    ] + early + [
        "-fno-stack-protector",
        "-fno-pie",
        "-I$(BINDIR)/" + inc,
        "-Istand/libsa",
        "-D_STANDALONE",
        "-Isys",
        "-Ddouble=jagged-little-pill",
        "-Dfloat=floaty-mcfloatface",
        "-DLOADER_GELI_SUPPORT",
        "-Istand/libsa/geli",
        "-DLOADER_DISK_SUPPORT",
        "-ffreestanding",
    ]

AMD64_COPTS = [
    "-Oz",
    "-ffunction-sections",
    "-fdata-sections",
    "-mno-mmx",
    "-mno-sse",
    "-mno-avx",
    "-mno-avx2",
    "-msoft-float",
    "-fPIC",
    "-mno-red-zone",
]

AARCH64_COPTS = [
    "-mgeneral-regs-only",
    "-ffixed-x18",
    "-fPIC",
]

# DO32=1 on amd64 (stand/defs.mk): -m32 -march=i386, no -fPIC and no -mno-red-zone. "32efi" adds what stand/efi/Makefile.inc
# adds for the 32 bit EFI libraries (-fshort-wchar -mno-red-zone -malign-double).
I386_COPTS = [
    "-Oz",
    "-ffunction-sections",
    "-fdata-sections",
    "-m32",
    "-march=i386",
    "-mno-mmx",
    "-mno-sse",
    "-mno-avx",
    "-mno-avx2",
    "-msoft-float",
]

I386_EFI_COPTS = I386_COPTS + ["-fshort-wchar", "-mno-red-zone", "-malign-double"]

# stand/efi/Makefile.inc (-fshort-wchar; -mno-red-zone and -fPIC are already in the CPU flags above).
EFI_COPTS = ["-fshort-wchar"]

def stand_grp(name, srcs, copts = [], early = [], hdrs = [], deps = [], alwayslink = False, mode = "", **kwargs):
    """One group of objects compiled with the flags of stand/defs.mk plus copts (a Makefile's own, or CFLAGS.<file>)."""
    if mode == "":
        cpu = select({
            "//stand:amd64": AMD64_COPTS,
            "//stand:aarch64": AARCH64_COPTS,
        })
        hdr = "//stand:hdrs"
        inc = "stand/inc"
    else:
        # mode is "32" (stand/libsa32, liblua32, ficl32, the BIOS code) or "32efi" (libsa32efi, libefi32, liblua32efi, ...).
        cpu = I386_COPTS if mode == "32" else I386_EFI_COPTS
        hdr = "//stand:hdrs32"
        inc = "stand/inc32"
        kwargs["target_compatible_with"] = ["@platforms//cpu:x86_64"]
    cc_library(
        name = name,
        srcs = srcs,
        textual_hdrs = [hdr] + hdrs,
        copts = common_copts(early, inc) + cpu + copts,
        deps = ["//stand/efi/include:efi_include", "//sys/contrib/edk2/Include:edk2_include"] + deps,
        alwayslink = alwayslink,
        visibility = ["//visibility:public"],
        **kwargs
    )

def stand_objs(prefix, entries, flags, mode = ""):
    """One alwayslink library per (source, extra copts), in order, for programs that make links as a list of objects."""
    out = []
    for src, copts in entries:
        name = prefix + "_" + src.replace("//stand:", "").replace("//stand/efi/loader:", "").replace("/", "_").replace(".", "_")
        stand_grp(name = name, srcs = [src], copts = flags + copts, alwayslink = True, target_compatible_with = cpu_compat(src), mode = mode)
        out.append(":" + name)
    return out

def cpu_compat(src):
    """Objects that only one CPU builds (arch directories, 32 bit ELF) are incompatible with the other, so //stand/... builds."""
    if "arch/amd64" in src or "arch/i386" in src or "i386:libi386" in src or "elf32" in src:
        return ["@platforms//cpu:x86_64"]
    if "arch/arm64" in src or "libarm64" in src:
        return ["@platforms//cpu:aarch64"]
    return []
