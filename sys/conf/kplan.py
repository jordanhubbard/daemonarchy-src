#!/usr/bin/env python3
"""kplan.py: turn the build directory that config(8) wrote for a kernel into the compile plan Bazel uses.

usage: kplan.py CONFIG_BUILD_DIR SYSROOT OUT.bzl

Daemonarchy 1.7 (BAZEL-001), sys/.  No make is run.  config(8) already expanded sys/conf/files*, options*
and the kernel configuration file into the generated Makefile; that file is plain data (variables OBJS,
CFILES, SFILES, MFILES, BEFORE_DEPEND and one rule per object).  This tool reads it as text, evaluates the
few make macros the rules use (NORMAL_C, NORMAL_S, NORMAL_M, OFED_C, ZSTD_C, ... as defined in
sys/conf/kern.pre.mk and kern.mk, read by hand) and writes a Starlark file with

  KPLAN["flagsets"]   the distinct compiler argument lists (with $S, $GEN placeholders),
  KPLAN["objs"]       (object, source relative to sys/, kind, flagset index) in link order,
  KPLAN["mfiles"]     the kobj interface files (.m) whose _if.c/_if.h are generated,
  KPLAN["before_depend"], KPLAN["cfiles_gen"] ... the generated sources and headers.

The output is checked in; //sys:kplan_check_<arch> regenerates it from config's output and fails when it differs.
"""
import os
import re
import sys

CLANG_VERSION = 210108  # clang 21.1.8: the kern.mk conditionals the plan depends on


def read_make(path):
    lines = open(path).read().split("\n")
    joined = []
    cur = ""
    for l in lines:
        if l.endswith("\\"):
            cur += l[:-1] + " "
            continue
        joined.append(cur + l)
        cur = ""
    return joined


def parse(path):
    vars_ = {}
    rules = {}
    order = []
    last = None
    for l in read_make(path):
        if l.startswith("\t"):
            if last is not None:
                rules[last][1].append(l.strip())
            continue
        if l.startswith("#") or not l.strip() or l.startswith("."):
            last = None
            continue
        m = re.match(r"^([A-Za-z_][A-Za-z_0-9.]*)\s*([?+!:]?=)\s*(.*)$", l)
        if m:
            vars_[m.group(1)] = (m.group(3), m.group(2))
            last = None
            continue
        m = re.match(r"^([^\s:=][^:=]*):(?!=)\s*(.*)$", l)
        if m:
            tgt = m.group(1).strip()
            rules[tgt] = (m.group(2).split(), [])
            order.append(tgt)
            last = tgt
    return vars_, rules, order


def has(cfg, hdr, word):
    p = os.path.join(cfg, hdr)
    return os.path.exists(p) and word in open(p).read()


def base_cflags(cfg, vars_, sysroot):
    """CFLAGS exactly as kern.pre.mk, Makefile.<arch>, kern.post.mk and kern.mk assemble them (clang 21)."""
    machine = vars_["MACHINE"][0]
    arch = vars_["MACHINE_ARCH"][0]
    cpuarch = {"amd64": "amd64", "arm64": "aarch64"}[machine]
    f = []
    f += ["-O2", "-pipe", "-fno-strict-aliasing"]  # COPTFLAGS (no CPUTYPE: bsd.cpu.mk adds nothing)
    if "DEBUG" in vars_:
        f += [vars_["DEBUG"][0]]
    f += ["-nostdinc", "-I$GEN", "-I$S", "-I$S/contrib/ck/include"]
    f += ["-D_KERNEL", "-DHAVE_KERNEL_OPTION_HEADERS", "-include", "opt_global.h", "-fno-common"]
    # Makefile.<arch>
    f += ["-I$S/contrib/libfdt"]
    if machine == "arm64":
        f += ["-I$S/contrib/device-tree/include"]
        dts = open(os.path.join(sysroot, "dts/freebsd-compatible.dts")).read()
        ver = re.search(r"freebsd,dts-version[^;]*?(\S+);", dts).group(1)
        f += ['-DLINUX_DTS_VERSION=\\"%s\\"' % ver]
        if has(cfg, "opt_global.h", "PERTHREAD_SSP"):
            f += ["-mstack-protector-guard=sysreg", "-mstack-protector-guard-reg=sp_el0",
                  "-mstack-protector-guard-offset=0"]
    if (has(cfg, "opt_ddb.h", "DDB") or has(cfg, "opt_kdtrace.h", "KDTRACE_FRAME")
            or has(cfg, "opt_hwpmc_hooks.h", "HWPMC")):
        f += ["-fno-omit-frame-pointer", "-mno-omit-leaf-frame-pointer"]
    # kern.post.mk: reproducible paths, so __FILE__ and debug info name /usr/src/sys
    f += ["-ffile-prefix-map=$S=/usr/src/sys",
          "-ffile-prefix-map=$GEN=/usr/obj/usr/src/%s.%s/sys/%s" % (machine, cpuarch, vars_["KERN_IDENT"][0])]
    f += ["-fdebug-prefix-map=./machine=/usr/src/sys/%s/include" % machine]
    if machine == "amd64":
        f += ["-fdebug-prefix-map=./x86=/usr/src/sys/x86/include", "-fdebug-prefix-map=./i386=/usr/src/sys/i386/include"]
    # kern.mk
    if cpuarch == "aarch64":
        f += ["-mgeneral-regs-only", "-ffixed-x18", "-mbranch-protection=standard", "-mno-outline-atomics"]
    if cpuarch == "amd64":
        f += ["-mcmodel=kernel", "-mno-red-zone", "-mno-mmx", "-mno-sse", "-msoft-float",
              "-fno-asynchronous-unwind-tables"]
    f += ["-ffreestanding", "-fwrapv", "-fstack-protector-strong"]
    f += ["-gdwarf-4"]
    # CWARNFLAGS (FORMAT_EXTENSIONS yes, clang)
    f += ["-Wall", "-Wstrict-prototypes", "-Wmissing-prototypes", "-Wpointer-arith", "-Wcast-qual", "-Wundef",
          "-Wno-pointer-sign", "-D__printf__=__freebsd_kprintf__", "-Wmissing-include-dirs",
          "-fdiagnostics-show-option", "-Wno-unknown-pragmas", "-Wswitch",
          "-Wno-error=tautological-compare", "-Wno-error=empty-body", "-Wno-error=parentheses-equality",
          "-Wno-error=unused-function", "-Wno-error=pointer-sign", "-Wno-error=shift-negative-value",
          "-Wno-address-of-packed-member"]
    if CLANG_VERSION >= 230000:
        f += ["-Wno-error=unused-but-set-global"]
    f += ["-Wno-format-zero-length"]
    if cpuarch == "amd64":
        f += ["-mno-aes", "-mno-avx"]  # CFLAGS.clang
    f += ["-std=gnu17"]
    return f


NOW = {
    "NO_WCONSTANT_CONVERSION": ["-Wno-error=constant-conversion"],
    "NO_WSHIFT_COUNT_NEGATIVE": ["-Wno-shift-count-negative"],
    "NO_WSHIFT_COUNT_OVERFLOW": ["-Wno-shift-count-overflow"],
    "NO_WSELF_ASSIGN": ["-Wno-self-assign"],
    "NO_WUNNEEDED_INTERNAL_DECL": ["-Wno-error=unneeded-internal-declaration"],
    "NO_WSOMETIMES_UNINITIALIZED": ["-Wno-error=sometimes-uninitialized"],
    "NO_WCAST_QUAL": ["-Wno-error=cast-qual"],
    "NO_WTAUTOLOGICAL_POINTER_COMPARE": ["-Wno-tautological-pointer-compare"],
    "NO_WMISLEADING_INDENTATION": ["-Wno-misleading-indentation"],
    "NO_WUNUSED_BUT_SET_VARIABLE": ["-Wno-unused-but-set-variable"],
    "NO_WBITWISE_INSTEAD_OF_LOGICAL": ["-Wno-bitwise-instead-of-logical"],
    "NO_WSTRICT_PROTOTYPES": ["-Wno-strict-prototypes"],
    "NO_WDEPRECATED_NON_PROTOTYPE": ["-Wno-deprecated-non-prototype"],
    "NO_WDEFAULT_CONST_INIT_FIELD_UNSAFE": ["-Wno-default-const-init-field-unsafe"],
    "WERROR": ["-Werror"],
}

LINUXKPI_INCLUDES = ["-I$S/compat/linuxkpi/common/include", "-I$S/compat/linuxkpi/dummy/include",
                     "-include", "$S/compat/linuxkpi/common/include/linux/kconfig.h"]


def glob_match(pat, s):
    return re.fullmatch(re.escape(pat).replace(r"\*", ".*"), s) is not None


def modifiers(words, mods):
    """Apply make :M :N :C :S modifiers (the forms kern.pre.mk and the config output use)."""
    for m in mods:
        if m.startswith("M"):
            words = [w for w in words if glob_match(m[1:], w)]
        elif m.startswith("N"):
            words = [w for w in words if not glob_match(m[1:], w)]
        elif m.startswith("C/") or m.startswith("S/"):
            _, pat, rep = m.split("/")[:3]
            if not words and pat == "^$":
                words = [rep]
            else:
                words = [re.sub(pat, rep, w) if m[0] == "C" else w.replace(pat, rep) for w in words]
        else:
            raise SystemExit("unhandled modifier :" + m)
    return words


class Ctx:
    def __init__(self, cflags):
        self.cflags = cflags

    def var(self, name):
        parts = name.split(":")
        n, mods = parts[0], parts[1:]
        if n == "CFLAGS":
            return modifiers(list(self.cflags), mods)
        if n == "ZSTD_DECOMPRESS_BLOCK_FLAGS":
            return []  # gcc only (-fno-tree-vectorize)
        if n in NOW:
            return list(NOW[n])
        if n == "LINUXKPI_INCLUDES":
            return list(LINUXKPI_INCLUDES)
        if n == "NORMAL_C":
            return modifiers(["-c"] + self.cflags + ["-Werror"], mods)
        if n == "NOSAN_C":
            return ["-c"] + self.cflags + ["-Werror"]
        raise KeyError(n)


def tokens(s):
    # split on spaces, keeping ${...} intact
    out, cur, depth = [], "", 0
    for ch in s:
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
        if ch == " " and depth == 0:
            if cur:
                out.append(cur)
            cur = ""
        else:
            cur += ch
    if cur:
        out.append(cur)
    return out


def expand_tok(t, ctx):
    m = re.fullmatch(r"\$\{([^}]*)\}(.*)", t)
    if not m:
        return [t]
    name, tail = m.group(1), m.group(2)
    if name.startswith("CFLAGS:M-march=*:S/^$/-march=armv8-a/"):
        mm = [w for w in ctx.cflags if w.startswith("-march=")]
        return [(mm[0] if mm else "-march=armv8-a") + tail]
    try:
        r = ctx.var(name)
    except KeyError:
        raise SystemExit("unknown make variable ${%s}" % name)
    if tail:
        r[-1] += tail
    return r


def classify(recipe, ctx, mach):
    """recipe: one rule line after the macro text. Returns (kind, flags) or raises."""
    toks = tokens(recipe)
    head = toks[0]
    rest = toks[1:]
    ex = []
    if head != "${CC}":
        for t in rest:
            ex += expand_tok(t, ctx)
    cf = ctx.cflags
    if head in ("${NORMAL_C}", "${NOSAN_C}"):
        return "c", ["-c"] + cf + ["-Werror"] + ex
    if head == "${NORMAL_C:N-fstack-protector*}":
        return "c", ["-c"] + modifiers(cf, ["N-fstack-protector*"]) + ["-Werror"] + ex
    if head == "${NORMAL_C:N-mbranch-protection*}":
        return "c", ["-c"] + modifiers(cf, ["N-mbranch-protection*"]) + ["-Werror"] + ex
    if head == "${NORMAL_M}":
        return "m", ["-c"] + cf + ["-Werror"] + ex
    if head == "${NORMAL_S}":
        return "s", ["-c", "-x", "assembler-with-cpp", "-DLOCORE"] + cf + ["-Werror"] + ex
    if head == "${ATH_C}":
        return "c", ["-c"] + cf + ["-Werror", "-I$S/dev/ath", "-Wno-unused-but-set-variable"] + ex
    if head == "${LINUXKPI_C}":
        return "c", ["-c"] + cf + ["-Werror"] + LINUXKPI_INCLUDES + ex
    if head == "${ZSTD_C}":
        return "c", (["-c", "-DZSTD_HEAPMODE=1", "-I$S/contrib/zstd/lib/freebsd"] + cf +
                     ["-I$S/contrib/zstd/lib", "-I$S/contrib/zstd/lib/common", "-Werror",
                      "-Wno-missing-prototypes", "-U__BMI__", "-DZSTD_NO_INTRINSICS", "-DZSTD_DISABLE_ASM"] + ex)
    if head == "${ZLIB_C}":
        return "c", ["-c"] + cf + ["-Werror", "-Wno-cast-qual", "-Wno-deprecated-non-prototype",
                                    "-Wno-strict-prototypes"] + ex
    if head in ("${OFED_C}", "${MLXFW_C}"):
        noi = [w for w in cf if not w.startswith("-I")]
        onlyi = [w for w in cf if w.startswith("-I")]
        ofed = (noi + ["-DCONFIG_INFINIBAND_USER_MEM", "-I$S/ofed/include", "-I$S/ofed/include/uapi"]
                + LINUXKPI_INCLUDES + onlyi + ["-Wno-cast-qual", "-Wno-pointer-arith",
                                               "-Wno-unused-but-set-variable"])
        r = ["-c"] + ofed + ["-Werror"]
        if head == "${MLXFW_C}":
            r += ["-I$S/contrib/xz-embedded/freebsd", "-I$S/contrib/xz-embedded/linux/lib/xz"]
        return "c", r + ex
    if head == "${CC}":
        # a spelled-out command line: ${CC} -c [-o ${.TARGET}] <flags> ${.IMPSRC}
        out = []
        skip = 0
        for t in rest:
            if skip:
                skip -= 1
                continue
            if t == "-o":
                skip = 1
                continue
            if t == "${.IMPSRC}":
                continue
            out += expand_tok(t, ctx)
        kind = "c"
        return kind, out
    raise ValueError("unhandled recipe: " + recipe)


def q(x):
    return '"' + x.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    cfg, sysroot, outp = sys.argv[1:4]
    vars_, rules, order = parse(os.path.join(cfg, "Makefile"))
    machine = vars_["MACHINE"][0]
    cflags = base_cflags(cfg, vars_, sysroot)
    ctx = Ctx(cflags)
    objs = vars_["OBJS"][0].split()
    flagsets, fsidx = [], {}
    plan = []
    special = []
    for o in objs:
        if o not in rules:
            # generated C source (rpcgen output) compiled by the default .c.o rule: no -Werror
            gsrc = o[:-2] + ".c"
            if gsrc not in rules:
                raise SystemExit("no rule for " + o)
            k = tuple(["-c"] + cflags)
            if k not in fsidx:
                fsidx[k] = len(flagsets)
                flagsets.append(list(k))
            plan.append((o, "$GEN/" + gsrc, "c", fsidx[k]))
            continue
        deps, recipe = rules[o]
        src = [d for d in deps if d.startswith("$S/")]
        gen = [d for d in deps if not d.startswith("$S/")]
        rr = [r for r in recipe if "NORMAL_CTFCONVERT" not in r]
        if o in ("elf-vdso.so.o", "elf-vdso32.so.o", "tegra210_xusb.fwo") or not rr or rr[0].startswith(("env ", "sh ", "uudecode")) or "NORMAL_FWO" in rr[0]:
            special.append(o)
            plan.append((o, src[0][3:] if src else "", "special", -1))
            continue
        # the .m rules put the interface file first; the compile is of the generated .c
        kind, flags = classify(rr[0], ctx, machine)
        if len(rr) > 1:
            raise SystemExit("multi-line recipe for %s: %r" % (o, rr))
        if kind == "m":
            srcrel = src[0][3:]
        else:
            srcrel = src[0][3:] if src else ""
        # a source that is itself generated (not under $S) lives in the build directory
        if not src:
            srcrel = "$GEN/" + gen[0]
        k = tuple(flags)
        if k not in fsidx:
            fsidx[k] = len(flagsets)
            flagsets.append(flags)
        plan.append((o, srcrel, kind, fsidx[k]))
    # SYSTEM_OBJS = locore.o ${MDOBJS} ${OBJS} config.o env.o hints.o vnode_if.o force-dynamic-hack.pico, then vers.o
    # (kern.pre.mk, kern.post.mk).  config.o env.o hints.o vers.o vnode_if.o are `${NORMAL_C}` (kern.post.mk).
    def addfs(fl):
        k = tuple(fl)
        if k not in fsidx:
            fsidx[k] = len(flagsets)
            flagsets.append(list(fl))
        return fsidx[k]
    kind, flags = classify(rules["locore.o"][1][0], ctx, machine)
    pre = [("locore.o", rules["locore.o"][0][0][3:], kind, addfs(flags))]
    nc = addfs(["-c"] + cflags + ["-Werror"])
    post = [(x + ".o", "$GEN/" + x + ".c", "c", nc) for x in ("config", "env", "hints", "vnode_if")]
    vers = ("vers.o", "$GEN/vers.c", "c", nc)
    # objects the make rules do not run ${NORMAL_CTFCONVERT} on (locore.o: the assembler entry; vdso: special)
    noctf = ["locore.o"] + [o for o in objs if o in rules and not any("NORMAL_CTFCONVERT" in l for l in rules[o][1])]
    mfiles = [m[3:] for m in vars_["MFILES"][0].split()] if "MFILES" in vars_ else []
    out = []
    out.append("# Generated by sys/conf/kplan.py from config(8)'s output for %s/%s. Do not edit; //sys:kplan_check_%s" %
                (machine, vars_["KERN_IDENT"][0], machine))
    out.append("# regenerates it from config(8) and fails when it differs (python3 sys/conf/kplan.py DIR sys OUT.bzl).")
    out.append("KPLAN_%s = {" % machine.upper())
    out.append('    "ident": %r,' % vars_["KERN_IDENT"][0])
    out.append('    "machine": %r,' % machine)
    out.append('    "machine_arch": %r,' % vars_["MACHINE_ARCH"][0])
    out.append('    "base_cflags": [')
    for x in cflags:
        out.append("        " + q(x) + ",")
    out.append("    ],")
    out.append('    "flagsets": [')
    for fs in flagsets:
        out.append("        [")
        for x in fs:
            out.append("            " + q(x) + ",")
        out.append("        ],")
    out.append("    ],")
    out.append('    "objs": [')
    for o, s, k, i in plan:
        out.append('        ("%s", "%s", "%s", %d),' % (o, s, k, i))
    out.append("    ],")
    out.append('    "pre_objs": [')
    for o, sr, k, i in pre:
        out.append('        ("%s", "%s", "%s", %d),' % (o, sr, k, i))
    out.append("    ],")
    out.append('    "post_objs": [')
    for o, sr, k, i in post:
        out.append('        ("%s", "%s", "%s", %d),' % (o, sr, k, i))
    out.append("    ],")
    out.append('    "vers_obj": ("%s", "%s", "%s", %d),' % vers)
    out.append('    "noctf": %s,' % repr(noctf).replace("'", '"'))
    out.append('    "mfiles": [')
    for m in mfiles:
        out.append('        "%s",' % m)
    out.append("    ],")
    out.append('    "before_depend": %s,' % repr(vars_["BEFORE_DEPEND"][0].split()).replace("'", '"'))
    out.append('    "sfiles": %s,' % repr([s[3:] for s in vars_.get("SFILES", ("", ""))[0].split()]).replace("'", '"'))
    out.append("}")
    open(outp, "w").write("\n".join(out) + "\n")
    sys.stderr.write("%d objects, %d flagsets, special: %s\n" % (len(plan), len(flagsets), special))


if __name__ == "__main__":
    main()
