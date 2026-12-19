"""stand/i386 programs (BTX, boot2, gptboot, gptzfsboot, isoboot, the BIOS loaders, pxeboot), by hand from the Makefiles.

Everything is built as make builds it: each source is compiled with the flags of stand/defs.mk for DO32=1 (-m32 -march=i386, see
//stand:stand.bzl) plus the Makefile's own, the objects are linked into an ELF with `ld -static -N --gc-sections` and
stand/i386/boot.ldscript at the ORG of the Makefile, objcopy turns that into a binary, and btxld (usr.sbin/btxld) wraps it with
the BTX kernel and a loader. amd64 hosts only.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary")
load("//stand:stand.bzl", "stand_grp")

X86 = ["@platforms//cpu:x86_64"]

# stand/i386/Makefile.inc: CFLAGS+= -I${BTXLIB}
BTXLIB = ["-Istand/i386/btx/lib"]

# BOOT_COMCONSOLE_PORT 0x3f8, BOOT_COMCONSOLE_SPEED 115200, B2SIOFMT 0x3 (every boot2-style Makefile).
SIO = ["-DSIOPRT=0x3f8", "-DSIOFMT=0x3", "-DSIOSPD=115200"]
ZLIB = ["-DHAVE_MEMCPY", "-Isys/contrib/zlib"]
TEKEN = ["-Isys/teken", "-Icontrib/pnglite"]

def _objname(prefix, src):
    return prefix + "_" + src.replace("//stand/i386:", "").replace("//stand:", "").replace("//sys:", "").replace("//contrib/pnglite:", "pnglite_").replace("//contrib/llvm-project/compiler-rt/lib/builtins:", "").replace("//sys/crypto:", "").replace("/", "_").replace(".", "_").replace(":", "_")

def objs(prefix, entries, flags, hdrs = [], late = []):
    """One alwayslink 32 bit library per (source, extra copts), named after the source; returns the labels in order.

    The programs link their objects as objects, not as an archive, in the order of the Makefile (the order of the objects in
    the image follows it). `late` is appended after the per-file copts: CFLAGS.clang of bsd.sys.mk comes after everything the
    Makefile sets, so its -Oz beats a Makefile's -O1.
    """
    out = []
    for src, copts in entries:
        name = _objname(prefix, src)
        if not native.existing_rule(name):
            stand_grp(
                name = name,
                srcs = [src],
                hdrs = hdrs,
                copts = flags + BTXLIB + (["-DLOCORE"] if src.endswith(".S") else []) + copts + late,
                alwayslink = True,
                mode = "32",
            )
        out.append(":" + name)
    return out

def elf(name, deps, org, extra = [], data = [], entry = "start", flat = True):
    """${LD} -static -N --gc-sections -e start --defsym ORG=<org> -T boot.ldscript -o <name>.out, then objcopy -S -O binary."""
    cc_binary(
        name = name + ".out",
        deps = deps,
        additional_linker_inputs = [":boot.ldscript"] + data,
        features = ["-freebsd_link_flags", "-freebsd_exe_link_flags"],
        linkopts = [
            "-m32",
            "-nostdlib",
            "-static",
            "-Wl,-N,--gc-sections",
        ] + (["-e", entry] if entry else []) + [
            "-Wl,--defsym,ORG=" + org + ",-T,$(execpath :boot.ldscript)",
            "-Wl,--build-id=none",
        ] + extra,
        target_compatible_with = X86,
    )
    if flat:
        _flat(name)

def _flat(name):
    native.genrule(
        name = name + "_bin",
        srcs = [":" + name + ".out"],
        outs = [name + ".bin"],
        cmd = "/usr/bin/objcopy -S -O binary $< $@",
        target_compatible_with = X86,
    )

def btxld(name, loader, payload, args, srcs = []):
    """btxld -v <args> -b btx -l <loader> -o <name> <payload>"""
    native.genrule(
        name = name + "_btxld",
        srcs = [loader, payload, ":btx"] + srcs,
        outs = [name],
        cmd = "$(location //usr.sbin/btxld) -v " + args + " -b $(location :btx) -l $(location " + loader + ") -o $@ $(location " + payload + ")",
        tools = ["//usr.sbin/btxld"],
        target_compatible_with = X86,
    )

_LDR = [
    "-DLOADER_NET_SUPPORT",
    "-DLOADER_MD_SUPPORT",
    "-Istand/common",
    "-DHELP_FILENAME=\\\"loader.help.bios\\\"",
    "-DLOADER_CD9660_SUPPORT",
    "-DLOADER_UFS_SUPPORT",
    "-DLOADER_GZIP_SUPPORT",
    "-DLOADER_BZIP2_SUPPORT",
    "-DLOADER_XZ_SUPPORT",
    "-DLOADER_NFS_SUPPORT",
    "-DLOADER_TFTP_SUPPORT",
    "-DLOADER_GPT_SUPPORT",
    "-DLOADER_MBR_SUPPORT",
    "-DLOADER_ZFS_SUPPORT",
    "-Istand/libsa/zfs",
    "-Isys/cddl/boot/zfs",
    "-Isys/cddl/contrib/opensolaris/uts/common",
    "-Wall",
    "-Istand/i386",
    "-DLOADER_PREFER_AMD64",
]

_ZFSINC = ["-Isys/contrib/openzfs/include", "-Isys/contrib/openzfs/include/os/freebsd/zfs"]

# interpreter: (source, extra copts, flags of the interpreter's .mk, headers, library)
_INTERP = {
    "lua": (
        "//stand:common/interp_lua.c",
        ["-DLUA_PATH=\\\"/boot/lua\\\"", "-Ilibexec/flua/lfs"],
        ["-Icontrib/lua/src", "-Istand/liblua"],
        ["//libexec/flua:lfs/lfs.h", "//contrib/lua:headers"],
        "//stand:liblua32",
    ),
    "4th": ("//stand:common/interp_forth.c", [], ["-Istand/ficl", "-Istand/ficl/i386", "-DBF_DICTSIZE=30000"], [], "//stand:libficl32"),
    "simp": ("//stand:common/interp_simple.c", [], [], [], None),
}

def bios_loader(interp, crt0):
    src, icopts, iflags, ihdrs, ilib = _INTERP[interp]
    entries = [
        ("loader/chain.c", []),
        ("loader/conf.c", ["-DBIOS_TEXT_ONLY"]),
        ("loader/gfx_bios.c", TEKEN + ["-DBIOS_TEXT_ONLY"]),
        ("loader/main.c", _ZFSINC),
        (":gen/vers.c", []),
    ] + [("//stand:common/" + f, TEKEN if f == "module.c" else []) for f in [
        "boot.c",
        "commands.c",
        "console.c",
        "devopen.c",
        "interp.c",
        "interp_backslash.c",
        "interp_parse.c",
        "ls.c",
        "misc.c",
        "modinfo.c",
        "module.c",
        "nvstore.c",
    ]] + [
        ("//contrib/pnglite:pnglite.c", ["-Icontrib/pnglite", "-DHAVE_MEMCPY", "-Isys/contrib/zlib"]),
        ("//stand:common/tslog.c", []),
    ] + [("//stand:common/" + f, []) for f in [
        "load_elf32.c",
        "load_elf32_obj.c",
        "reloc_elf32.c",
        "load_elf64.c",
        "load_elf64_obj.c",
        "reloc_elf64.c",
    ]] + [
        ("//stand:common/disk.c", []),
        ("//stand:common/part.c", ZLIB),
        ("//stand:common/vdisk.c", []),
        ("//stand:common/dev_net.c", []),
        ("//stand:common/bcache.c", []),
        ("//stand:common/md.c", []),
        ("//stand:common/isapnp.c", []),
        ("//stand:common/pnp.c", []),
        (src, icopts),
        ("//stand:common/zfs_cmd.c", []),
    ]
    elf(
        "loader_" + interp,
        crt0 + objs("l" + interp, entries, _LDR + iflags, hdrs = ihdrs) + ([ilib] if ilib else []) + [":libi386", "//stand:libsa32"],
        "0x0",
        entry = None,
        flat = False,
        extra = ["-Wl,--gc-sections", "-Wl,-z,nostart-stop-gc", "-Wl,-z,max-page-size=0x1000"],
    )

    # ${STRIPBIN} -R .comment -R .note -o loader.bin loader.sym; the size check is part of the rule (LOADERSIZE 505000).
    native.genrule(
        name = "loader_" + interp + "_bin",
        srcs = [":loader_" + interp + ".out"],
        outs = ["loader_" + interp + ".bin"],
        cmd = "/usr/bin/strip -R .comment -R .note -o $@ $< && s=`/usr/bin/stat -f %z $@`; x=$$((505000 - s)); echo \"$$x bytes available\"; test $$x -ge 0",
        target_compatible_with = X86,
    )

    # btxld -v -f aout -e ${LOADER_ADDRESS} -o ${LOADER} -l ${BTXLDR} -b ${BTXKERN} ${LOADER}.bin
    native.genrule(
        name = "loader_" + interp + "_btxld",
        srcs = [":loader_" + interp + ".bin", ":btxldr", ":btx"],
        outs = ["loader_" + interp],
        cmd = "$(location //usr.sbin/btxld) -v -f aout -e 0x200000 -o $@ -l $(location :btxldr) -b $(location :btx) $(location :loader_" + interp + ".bin)",
        tools = ["//usr.sbin/btxld"],
        target_compatible_with = X86,
    )

