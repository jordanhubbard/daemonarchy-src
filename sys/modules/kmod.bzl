"""A FreeBSD kernel module the way sys/conf/kmod.mk (bsd.kmod.mk) builds it, as one Bazel action.

kmod(name = "accf_data", srcs = ["s:netinet/accf_data.c"]) produces :accf_data.ko. Each module's BUILD.bazel is
written by sys/modules/gen_kmod.py from the module's Makefile; this macro carries what kmod.mk and kern.mk add.
Modules are built as make buildkernel builds them: KERNBUILDDIR (kernel_build_dir: the GENERIC opt_*.h and *_if.h)
is on the include path, offset.inc is made (MODULE_TIED), objects get -g and CTF, and the .ko is stripped with
its debug file kept in the `debug` output group.

srcs entries (in SRCS order) are tagged by where the file lives:
  s:<path>  a file below sys/, found through the @systree repository (every sys/ file, whatever BUILD files sys/
            has), as the Makefile's .PATH search finds it;
  l:<name>  a file in the module's own directory;
  g:<name>  made by the action: opt_*.h (empty, or the contents sys/conf/config.mk gives it), <x>_if.h/.c
            from <x>_if.m with sys/tools/makeobjops.awk, vnode_if*.h/.c, usbdevs*.h, sdiodevs*.h, miidevs.h,
            acpi_quirks.h, bhnd_nvram_map*.h.
m_files maps a <x>_if name to the .m file below sys/ that defines it (the __MPATH search of kmod.mk).

The action follows kmod.mk: compile every .c/.S with the kernel CFLAGS (kern.mk for the architecture, -D_KERNEL
-DKLD_MODULE, -nostdinc, opt_global.h, the machine/x86 include links in the object directory), `ld -r` (amd64: with
ldscript.kmod.amd64) and, where kmod.mk makes the module shared (every architecture but amd64), a second
`ld -Bshareable -znotext -znorelro`; export_syms is applied with kmod_syms.awk (everything not listed becomes
local); then objcopy --strip-debug. A debug build (DEBUG_FLAGS, .debug split) is not made.
"""

# What sys/conf/config.mk writes into opt_*.h when the module is built outside a kernel build directory.
_OPT_CONTENT = {
    "opt_bpf.h": "#define DEV_BPF 1",
    "opt_inet.h": "#define INET 1\n#define TCP_OFFLOAD 1",
    "opt_inet6.h": "#define INET6 1",
    "opt_ipsec.h": "#define IPSEC_SUPPORT 1",
    "opt_mrouting.h": "#define MROUTING 1",
    "opt_printf.h": "#define PRINTF_BUFR_SIZE 128",
    "opt_scsi.h": "#define SCSI_DELAY 15000",
    "opt_sctp.h": "#define SCTP_SUPPORT 1",
    "opt_wlan.h": "#define IEEE80211_DEBUG 1\n#define IEEE80211_SUPPORT_MESH 1",
}

_ARCH = {
    "amd64": struct(
        machine = "amd64",
        emul = "elf_x86_64_fbsd",
        # kern.mk (amd64) and kmod.mk
        cflags = [
            "-fno-omit-frame-pointer",
            "-mno-omit-leaf-frame-pointer",
            "-mno-aes",
            "-mno-avx",
            "-mcmodel=kernel",
            "-mno-red-zone",
            "-mno-mmx",
            "-mno-sse",
            "-msoft-float",
            "-fno-asynchronous-unwind-tables",
        ],
        ldflags = [],
        shared = False,
        ldscript = "conf/ldscript.kmod.amd64",
        links = {"machine": "amd64/include", "x86": "x86/include", "i386": "i386/include"},
        fdt = False,
    ),
    "arm64": struct(
        machine = "arm64",
        emul = "aarch64elf",
        cflags = [
            "-fno-omit-frame-pointer",
            "-mno-omit-leaf-frame-pointer",
            "-fPIC",
            "-mgeneral-regs-only",
            "-ffixed-x18",
            "-mbranch-protection=standard",
            "-mno-outline-atomics",
            # ARCH_FLAGS of the arm64 kernel configuration (options PERTHREAD_SSP, sys/conf/Makefile.arm64)
            "-mstack-protector-guard=sysreg",
            "-mstack-protector-guard-reg=sp_el0",
            "-mstack-protector-guard-offset=0",
        ],
        ldflags = ["--no-relax"],
        shared = True,
        ldscript = None,
        links = {"machine": "arm64/include"},
        fdt = True,
    ),
}

# kern.mk
_CWARN = [
    "-Wall",
    "-Wstrict-prototypes",
    "-Wmissing-prototypes",
    "-Wpointer-arith",
    "-Wcast-qual",
    "-Wundef",
    "-Wno-pointer-sign",
    "-D__printf__=__freebsd_kprintf__",
    "-Wmissing-include-dirs",
    "-fdiagnostics-show-option",
    "-Wno-unknown-pragmas",
    "-Wswitch",
]
_CWARNEXTRA_DEFAULT = [
    "-Wno-error=tautological-compare",
    "-Wno-error=empty-body",
    "-Wno-error=parentheses-equality",
    "-Wno-error=unused-function",
    "-Wno-error=pointer-sign",
]
_CWARNEXTRA_ALWAYS = [
    "-Wno-error=shift-negative-value",
    "-Wno-address-of-packed-member",
]
_CWARN_TAIL = ["-Wno-format-zero-length"]

# CWARNFLAGS as kern.mk leaves it when the module's Makefile does not touch it.
CWARN_DEFAULT = _CWARN + _CWARNEXTRA_DEFAULT + _CWARNEXTRA_ALWAYS + _CWARN_TAIL

def _q(s):
    return "'" + s.replace("'", "'\\''") + "'"

def _gen_cmd(name, ctx, m_files):
    """Shell that makes generated source `name` in the object directory (cwd = $W)."""
    if ctx.attr.firmws and name == ctx.attr.kmod + ".c":
        return 'awk -f "$S/tools/fw_stub.awk" %s -m%s -c%s%s' % (" ".join([_q(w) for w in ctx.attr.firmws]), ctx.attr.kmod, name, (" -l" + _q(ctx.attr.firmw_license)) if ctx.attr.firmw_license else "")
    if name in ctx.attr.gen_rules and name not in ctx.attr.firmw_paths:
        return "{ " + ctx.attr.gen_rules[name] + "\n}"
    if name.startswith("opt_") and name.endswith(".h"):
        return 'if [ -e "$K/%s" ]; then ln -s "$K/%s" %s; else : > %s; fi' % (name, name, name, name)  # KERNBUILDDIR links; a header the kernel configuration does not make is empty
    if name in ("vnode_if.h", "vnode_if_newproto.h", "vnode_if_typedef.h") or (name.endswith("_if.h") and name[:-2] in m_files):
        return ": "  # in KERNBUILDDIR
    if name == "opt_global.h":
        return ('{ echo "#define SMP 1"; echo "#define MAC 1"; echo "#define VIMAGE 1"; ' +
                "awk '$1 == \"options\" && $2 !~ \"GEOM_\" { print \"#define \", $2, \" 1\"; }' " +
                '< "$S/%s/conf/DEFAULTS"; } > opt_global.h' % ctx.attr.arch)
    if name.startswith("opt_") and name.endswith(".h"):
        if name == "opt_platform.h" and _ARCH[ctx.attr.arch].fdt:
            return 'echo "#define FDT 1" > %s' % name
        if name in _OPT_CONTENT:
            return "printf '%%s\\n' %s > %s" % (_q(_OPT_CONTENT[name]), name)
        return ": > " + name
    if name == "assym.inc":
        return None  # made in the compile stage, see below
    if name == "vnode_if.h":
        return ('awk -f "$S/tools/vnode_if.awk" "$S/kern/vnode_if.src" -h && ' +
                'awk -f "$S/tools/vnode_if.awk" "$S/kern/vnode_if.src" -p && ' +
                'awk -f "$S/tools/vnode_if.awk" "$S/kern/vnode_if.src" -q')
    if name in ("vnode_if_newproto.h", "vnode_if_typedef.h"):
        return None  # made together with vnode_if.h
    if name == "vnode_if.c":
        return 'awk -f "$S/tools/vnode_if.awk" "$S/kern/vnode_if.src" -c'
    if name.endswith("_if.h") or name.endswith("_if.c"):
        base = name[:-2]
        if base not in m_files:
            fail("no %s.m for generated %s" % (base, name))
        return 'awk -f "$S/tools/makeobjops.awk" "$S/%s" -%s' % (m_files[base], "h" if name.endswith(".h") else "c")
    if name == "miidevs.h":
        return 'awk -f "$S/tools/miidevs2h.awk" "$S/dev/mii/miidevs"'
    for pfx, awkname, src in [("usbdevs", "usbdevs2h", "dev/usb/usbdevs"), ("sdiodevs", "sdiodevs2h", "dev/sdio/sdiodevs")]:
        if name == pfx + ".h":
            return 'awk -f "$S/tools/%s.awk" "$S/%s" -h' % (awkname, src)
        if name == pfx + "_data.h":
            return 'awk -f "$S/tools/%s.awk" "$S/%s" -d' % (awkname, src)
    if name == "acpi_quirks.h":
        return 'awk -f "$S/tools/acpi_quirks2h.awk" "$S/dev/acpica/acpi_quirks"'
    if name == "bhnd_nvram_map.h":
        return 'sh "$S/dev/bhnd/tools/nvram_map_gen.sh" "$S/dev/bhnd/nvram/nvram_map" -h'
    if name == "bhnd_nvram_map_data.h":
        return 'sh "$S/dev/bhnd/tools/nvram_map_gen.sh" "$S/dev/bhnd/nvram/nvram_map" -d'
    fail("kmod: do not know how to generate " + name)

def _kmod_impl(ctx):
    a = _ARCH[ctx.attr.arch]
    sysroot = ctx.file.sysroot.dirname
    ko = ctx.actions.declare_file(ctx.attr.kmod + ".ko")
    dbg = ctx.actions.declare_file(ctx.attr.kmod + ".ko.debug") if ctx.attr.debug else None
    local = {f.basename: f for f in ctx.files.local}

    gens = []
    objs = []
    compile = []
    cflags = ["-O2", "-pipe"] + ctx.attr.copts_pre + ["-fno-strict-aliasing", "-Werror", "-D_KERNEL", "-DKLD_MODULE", "-DKLD_TIED", "-nostdinc"]
    cflags += ctx.attr.incs
    cflags += ["-DHAVE_KERNEL_OPTION_HEADERS", "-include", "$K/opt_global.h", "-I$W", "-I$S", "-I$S/contrib/ck/include", "-fno-common"]
    if ctx.attr.debug:
        cflags += ["-g"]  # DEBUG_FLAGS of a kernel configuration with makeoptions DEBUG=-g
    cflags += ["-I$K"] + a.cflags + ["-ffreestanding", "-fwrapv", "-fstack-protector-strong", "-std=gnu17"] + (["-gdwarf-4"] if ctx.attr.debug else [])
    cflags += ["-ffile-prefix-map=$S=/usr/src/sys"]
    cflags += (ctx.attr.cwarn or CWARN_DEFAULT) + ctx.attr.copts

    def qflag(f):
        # $S, $W and $K stay expandable by the shell; the rest is quoted.
        out = []
        rest = f
        for _ in range(64):
            pos = [(rest.find(v), v) for v in ("$S", "$W", "$K") if rest.find(v) >= 0]
            if not pos:
                break
            i, v = min(pos)
            if i > 0:
                out.append(_q(rest[:i]))
            out.append('"%s"' % v)
            rest = rest[i + 2:]
        if rest:
            out.append(_q(rest))
        return "".join(out) if out else "''"

    cf = " ".join([qflag(f) for f in cflags])
    gencmds = [f for f in ctx.attr.firmw_paths if f in ctx.attr.gen_rules]
    needed = {}
    dcompile = []
    inputs = list(ctx.files.sys) + list(ctx.files.local) + [ctx.file.sysroot] + ctx.files.kdir
    optcopy = []
    for s in ctx.attr.srcs:
        kind, _, p = s.partition(":")
        base = p.rsplit("/", 1)[-1]
        if kind == "g":
            if p not in needed:
                needed[p] = True
                gencmds.append(p)
            if not (p.endswith(".c") or p.endswith(".S")):
                continue
            path = "$W/" + p
        elif kind == "s":
            p, _, objname = p.partition("=")
            path = "$S/" + p
            base = objname or base
            fbase = p.rsplit("/", 1)[-1]
        elif kind == "d":
            # DPSRCS: compiled only so that a rule can make a header from the object (genassym)
            p, _, _x = p.partition("=")
            dcompile.append('cc -c %s -o "$W/%s.o" "$S/%s"' % (cf, base.rsplit(".", 1)[0], p))
            continue
        elif kind == "l":
            if base not in local:
                fail("%s: local source %s is not in the package" % (ctx.label, p))
            path = local[base].path
        else:
            fail("bad srcs entry " + s)
        if not (base.endswith(".c") or base.endswith(".S")):
            continue
        o = base.rsplit(".", 1)[0] + ".o"
        objs.append(o)
        if "/" in o:
            compile.append('mkdir -p "$W/%s"' % o.rsplit("/", 1)[0])
        extra = (ctx.attr.acflags if base.endswith(".S") else []) + ctx.attr.file_copts.get(base.rsplit("/", 1)[-1], [])
        ef = " ".join([qflag(f) for f in extra])
        compile.append('cc -c %s %s -o "$W/%s" "%s"' % (cf, ef, o, path))
        if ctx.attr.ctf:
            compile.append('ctfconvert -L VERSION -g "$W/%s"%s' % (o, "" if base.endswith(".c") else " || :"))

    # MODULE_TIED (make buildkernel): sys/systm.h includes offset.inc, which kmod.mk makes with genoffset.
    gen = []
    early = [g for g in gencmds if g.startswith("opt_")]
    late = [g for g in gencmds if not g.startswith("opt_")]
    for g in early:
        c = _gen_cmd(g, ctx, ctx.attr.m_files)
        if c:
            gen.append('( cd "$W" && %s ) || exit 1' % c)
    gen += [
        'cc -c %s -fcommon -o "$W/genoffset.o" "$S/kern/genoffset.c"' % cf,
        '( cd "$W" && sh "$S/kern/genoffset.sh" genoffset.o > offset.inc )',
    ]
    gen += dcompile
    for g in late:
        if g == "assym.inc":
            gen.append('cc -c %s -fcommon -o "$W/genassym.o" "$S/%s/%s/genassym.c"' % (cf, a.machine, a.machine))
            gen.append('( cd "$W" && sh "$S/kern/genassym.sh" genassym.o > assym.inc )')
            continue
        c = ctx.attr.gen_rules[g] if g in ctx.attr.firmw_paths else _gen_cmd(g, ctx, ctx.attr.m_files)
        if c:
            gen.append('( cd "$W" && %s ) || exit 1' % c)

    # firmware objects (kmod.mk FIRMWS): .fwo come first on the link line
    fwo = []
    for w in ctx.attr.firmws:
        f = w.split(":")[0]
        sym = f.replace("-", "_").replace(".", "_").replace("/", "_").replace("@", "_")
        fo = f.rsplit("/", 1)[-1] + ".fwo"
        fwo.append(fo)
        compile.insert(0, 'cc -c -x assembler-with-cpp -DLOCORE %s -Werror "-DFIRMW_FILE=\\"%s\\"" -DFIRMW_SYMBOL=%s "$S/kern/firmw.S" -o "$W/%s"' % (cf, ctx.attr.firmw_paths[f], sym, fo))
    objs = fwo + objs
    ld = "ld -m %s %s" % (a.emul, " ".join(["--build-id=sha1", "-warn-common"] + a.ldflags))
    objlist = " ".join(['"$W/%s"' % o for o in objs])
    full = "$W/%s.ko.full" % ctx.attr.kmod if ctx.attr.debug else "$W/%s.ko" % ctx.attr.kmod
    first = "$W/%s.kld" % ctx.attr.kmod if a.shared else full
    link = []
    script_flag = (' -T "$S/%s"' % a.ldscript) if a.ldscript else ""
    link.append('%s%s -r -o "%s" %s' % (ld, script_flag, first, objlist))
    if ctx.attr.ctf:
        link.append('ctfmerge -L VERSION -g -o "%s" %s' % (first, objlist))
    ek = ctx.attr.export_syms_kind
    items = ctx.attr.export_syms
    if ek == "no":
        link.append(': > "$W/export_syms"')
    elif ek == "list":
        link.append("printf '%%s\\n' %s > \"$W/export_syms\"" % " ".join([_q(x) for x in items]))
    elif ek == "file":
        link.append('grep -v "^#" < "%s" > "$W/export_syms"' % (local[items[0]].path if items[0] in local else "$S/" + items[0]))
    if ek != "yes":
        link.append('awk -f "$S/conf/kmod_syms.awk" "%s" "$W/export_syms" | xargs -J %% objcopy %% "%s"' % (first, first))
    if ctx.attr.prefix_syms:
        link.append('awk -v prefix=%s -f "$S/conf/kmod_syms_prefix.awk" "%s" /dev/null | xargs -J %% objcopy %% "%s"' % (_q(ctx.attr.prefix_syms), first, first))
    if a.shared:
        link.append('%s -Bshareable -znotext -znorelro -o "%s" "%s"' % (ld, full, first))
        if not ctx.attr.debug:
            link.append('objcopy --strip-debug "%s"' % full)
    elif not ctx.attr.debug:
        link.append('objcopy --strip-debug "%s"' % full)
    if ctx.attr.debug:
        link.append('( cd "$W" && objcopy --only-keep-debug %s.ko.full %s.ko.debug && objcopy --strip-debug --add-gnu-debuglink=%s.ko.debug %s.ko.full %s.ko )' % ((ctx.attr.kmod,) * 5))

    # Object directory machine/x86/i386 links, as kmod.mk's _ILINKS.
    ilinks = ['ln -s "$S/%s" "$W/%s"' % (v, k) for k, v in sorted(a.links.items())]

    script = "\n".join(
        [
            "set -e",
            "X=$(pwd -P)",
            'S="$X/%s"' % sysroot,
            'K="$X/%s"' % ctx.files.kdir[0].path,
            'W="$(mktemp -d "${TMPDIR:-/tmp}/kmod.XXXXXX")"',
            'trap \'rm -rf "$W"\' EXIT',
            "export LC_ALL=C",
        ] + ilinks + optcopy + gen + compile + link + ['cp "$W/%s.ko" "%s"' % (ctx.attr.kmod, ko.path)] + (['cp "$W/%s.ko.debug" "%s"' % (ctx.attr.kmod, dbg.path)] if dbg else []),
    )
    ctx.actions.run_shell(
        outputs = [ko] + ([dbg] if dbg else []),
        inputs = inputs,
        command = script,
        mnemonic = "KernelModule",
        progress_message = "Linking kernel module %s.ko" % ctx.attr.kmod,
        use_default_shell_env = True,
        execution_requirements = {"no-sandbox": "1"},
    )
    return [DefaultInfo(files = depset([ko])), OutputGroupInfo(debug = depset([dbg] if dbg else []))]

kmod_rule = rule(
    implementation = _kmod_impl,
    attrs = {
        "kmod": attr.string(mandatory = True),
        "arch": attr.string(mandatory = True, values = ["amd64", "arm64"]),
        "srcs": attr.string_list(),
        "local": attr.label_list(allow_files = True),
        "m_files": attr.string_dict(),
        "gen_rules": attr.string_dict(),
        "firmws": attr.string_list(),
        "firmw_paths": attr.string_dict(),
        "firmw_license": attr.string(),
        "kdir": attr.label(allow_files = True),
        "copts_pre": attr.string_list(),
        "incs": attr.string_list(),
        "copts": attr.string_list(),
        "acflags": attr.string_list(),
        "cwarn": attr.string_list(),
        "file_copts": attr.string_list_dict(),
        "export_syms": attr.string_list(),
        "export_syms_kind": attr.string(default = "no", values = ["no", "yes", "list", "file"]),
        "prefix_syms": attr.string(),
        "debug": attr.bool(default = True, doc = "DEBUG_FLAGS=-g as a GENERIC kernel build: -g, a .ko.debug file (output group debug) and a gnu debuglink in the .ko."),
        "ctf": attr.bool(default = True, doc = "WITH_CTF: ctfconvert every object and ctfmerge the module (.SUNW_ctf)."),
        "sys": attr.label(default = "@systree//:all", allow_files = True),
        "sysroot": attr.label(default = "@systree//:SYSROOT", allow_single_file = True),
    },
)

def _kdir_impl(ctx):
    """KERNBUILDDIR: the opt_*.h files of the kernel configuration and every *_if.h/vnode_if*.h the kernel build makes."""
    sysroot = ctx.file.sysroot.dirname
    out = ctx.actions.declare_directory(ctx.label.name)
    cmds = ["set -e", "X=$(pwd -P)", 'S="$X/%s"' % sysroot, 'D="$X/%s"' % out.path, "export LC_ALL=C", 'mkdir -p "$D"', 'cd "$D"']
    for h, c in sorted(ctx.attr.headers.items()):
        if c:
            cmds.append("printf '%%s\\n' %s > %s" % (_q(c), _q(h)))
        else:
            cmds.append(": > " + _q(h))
    for base, m in sorted(ctx.attr.m_files.items()):
        cmds.append('awk -f "$S/tools/makeobjops.awk" "$S/%s" -h' % m)
    for opt in ["-h", "-p", "-q"]:
        cmds.append('awk -f "$S/tools/vnode_if.awk" "$S/kern/vnode_if.src" ' + opt)
    ctx.actions.run_shell(
        outputs = [out],
        inputs = ctx.files.sys + [ctx.file.sysroot],
        command = "\n".join(cmds),
        mnemonic = "KernelBuildDir",
        use_default_shell_env = True,
        execution_requirements = {"no-sandbox": "1"},
    )
    return [DefaultInfo(files = depset([out]))]

kernel_build_dir = rule(
    implementation = _kdir_impl,
    attrs = {
        "headers": attr.string_dict(),
        "m_files": attr.string_dict(),
        "sys": attr.label(default = "@systree//:all", allow_files = True),
        "sysroot": attr.label(default = "@systree//:SYSROOT", allow_single_file = True),
    },
    doc = "KERNBUILDDIR of make buildkernel for a kernel configuration (GENERIC): its opt_*.h and generated interface headers.",
)

def kmod(name, kmod = None, srcs = [], archs = ["amd64", "arm64"], **kwargs):
    """Defines :<name> (the kernel module <kmod>.ko). archs lists the architectures the module is built for."""
    compat = []
    if archs == ["amd64"]:
        compat = ["@platforms//cpu:x86_64"]
    elif archs == ["arm64"]:
        compat = ["@platforms//cpu:aarch64"]
    kmod_rule(
        name = name,
        kmod = kmod or name,
        arch = select({
            "@platforms//cpu:aarch64": "arm64",
            "//conditions:default": "amd64",
        }),
        srcs = srcs,
        kdir = select({
            "@platforms//cpu:aarch64": "//sys/modules:kernbuild_arm64",
            "//conditions:default": "//sys/modules:kernbuild_amd64",
        }),
        local = native.glob(["*"], exclude = ["BUILD.bazel", "Makefile"], allow_empty = True),
        target_compatible_with = compat,
        visibility = ["//visibility:public"],
        **kwargs
    )
