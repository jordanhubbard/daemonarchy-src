#!/usr/bin/env python3
"""Writes sys/modules/*/BUILD.bazel (kmod() calls) from the module Makefiles, without running make.

    gen_kmod.py SRCROOT --write            write BUILD.bazel for every module that builds, kernopts.bzl
    gen_kmod.py SRCROOT --list ARCH        the modules the default build of ARCH (amd64, arm64) installs
    gen_kmod.py SRCROOT --show MODULE...   print the resolved specification of modules (both architectures)

SRCROOT is the top of the source tree (the directory that holds sys/). It is a static reader of the subset of
make that sys/modules/**/Makefile uses (.if/.for/.include, ${VAR:M*} modifiers, SRCS/CFLAGS/KMOD ...), with
the architecture's MK_* option defaults of share/mk/src.opts.mk and kern.opts.mk and the KERN_OPTS of the
GENERIC kernel configuration (modules are built in the kernel build directory, KERNBUILDDIR, as
`make buildkernel` does). What it cannot read it reports as unsupported with the reason.
"""
import fnmatch
import os
import re
import shlex
import sys

ARCHS = {
    "amd64": dict(MACHINE="amd64", MACHINE_ARCH="amd64", MACHINE_CPUARCH="amd64", MACHINE_ABI="long64 ptr64 unaligned-access"),
    "arm64": dict(MACHINE="arm64", MACHINE_ARCH="aarch64", MACHINE_CPUARCH="aarch64", MACHINE_ABI="long64 ptr64"),
}
TOP = "/usr/src"

# MK_* defaults (share/mk/src.opts.mk, bsd.opts.mk, kern.opts.mk) for the options sys/modules reads.
MK_YES = """SOURCELESS_UCODE SOURCELESS_HOST INET INET6 INET_SUPPORT INET6_SUPPORT CRYPT OFED USB ZFS TESTS SSP PF
NETGRAPH ISCSI IPFILTER EFI DTRACE CUSE CCD BLUETOOTH BHYVE AUTOFS FORMAT_EXTENSIONS KERNEL_SYMBOLS
SPLIT_KERNEL_DEBUG CDDL IPSEC_SUPPORT SCTP_SUPPORT USB_GADGET_EXAMPLES NETGRAPH_SUPPORT""".split()
MK_NO = "IPFILTER_IPFS VERIEXEC CTF REPRODUCIBLE_PATHS KERNEL_RETPOLINE RATELIMIT BHYVE_SNAPSHOT".split()


class Unsupported(Exception):
    pass


def esc(s):
    return s.replace("$", "$$")


def shq(s):
    return s


class Make:
    def __init__(self, root, arch, kern_opts):
        self.root = root
        self.arch = arch
        a = ARCHS[arch]
        self.v = {}
        self.v.update(a)
        for k in MK_YES:
            self.v["MK_" + k] = "yes"
        for k in MK_NO:
            self.v["MK_" + k] = "no"
        if arch == "arm64":
            pass
        self.v["MK_FDT"] = "yes" if arch == "arm64" else "no"
        self.v["OPT_FDT"] = "FDT" if arch == "arm64" else ""
        self.v["SRCTOP"] = TOP
        self.v["SYSDIR"] = TOP + "/sys"
        self.v["COMPILER_TYPE"] = "clang"
        self.v["COMPILER_VERSION"] = "210108"
        self.v["LINKER_TYPE"] = "lld"
        self.v["KERN_OPTS"] = " ".join(sorted(kern_opts))
        self.v["KERNBUILDDIR"] = "@KERNBUILDDIR@"
        self.v["COMPAT_FREEBSD32_ENABLED"] = "yes"  # amd64 GENERIC has COMPAT_FREEBSD32
        self.v["KCSAN_ENABLED"] = ""
        self.v["KASAN_ENABLED"] = ""
        self.v["KMSAN_ENABLED"] = ""
        self.v["KUBSAN_ENABLED"] = ""
        self.v["COVERAGE_ENABLED"] = ""
        self.v["OPT_INIT_ALL"] = "none"
        self.v[".OBJDIR"] = "@OBJ@"
        self.v[".CURDIR"] = ""
        self.v["LD_EMULATION"] = "x"
        self.v["S"] = TOP + "/sys"
        # kern.mk, clang 21
        self.v.update({
            "NO_WCONSTANT_CONVERSION": "-Wno-error=constant-conversion",
            "NO_WSHIFT_COUNT_NEGATIVE": "-Wno-shift-count-negative",
            "NO_WSHIFT_COUNT_OVERFLOW": "-Wno-shift-count-overflow",
            "NO_WSELF_ASSIGN": "-Wno-self-assign",
            "NO_WUNNEEDED_INTERNAL_DECL": "-Wno-error=unneeded-internal-declaration",
            "NO_WSOMETIMES_UNINITIALIZED": "-Wno-error=sometimes-uninitialized",
            "NO_WCAST_QUAL": "-Wno-error=cast-qual",
            "NO_WTAUTOLOGICAL_POINTER_COMPARE": "-Wno-tautological-pointer-compare",
            "NO_WMISLEADING_INDENTATION": "-Wno-misleading-indentation",
            "NO_WUNUSED_BUT_SET_VARIABLE": "-Wno-unused-but-set-variable",
            "NO_WBITWISE_INSTEAD_OF_LOGICAL": "-Wno-bitwise-instead-of-logical",
            "NO_WSTRICT_PROTOTYPES": "-Wno-strict-prototypes",
            "NO_WDEPRECATED_NON_PROTOTYPE": "-Wno-deprecated-non-prototype",
            "NO_WDEFAULT_CONST_INIT_FIELD_UNSAFE": "-Wno-default-const-init-field-unsafe",
            "FORMAT_EXTENSIONS": "-D__printf__=__freebsd_kprintf__",
            "WERROR": "-Werror",
            "INLINE_LIMIT": "8000",
            "AWK": "awk", "SED": "sed", "ECHO": "echo", "CC": "cc", "LD": "ld", "NM": "nm", "OBJCOPY": "objcopy", "CAT": "cat", "SH": "sh",
            "ZINCDIR": "/usr/src/sys/contrib/openzfs/include",
            "OPENZFS_CFLAGS": "-D_SYS_VMEM_H_ -D__KERNEL__ -nostdinc -DSMP -I${ZINCDIR} -I${ZINCDIR}/os/freebsd -I${ZINCDIR}/os/freebsd/spl -I${ZINCDIR}/os/freebsd/zfs -I${SYSDIR}/cddl/compat/opensolaris -I${SYSDIR}/cddl/contrib/opensolaris/uts/common -include ${ZINCDIR}/os/freebsd/spl/sys/ccompile.h",
            "LINUXKPI_GENSRCS": "backlight_if.h bus_if.h device_if.h iicbus_if.h iicbb_if.h lkpi_iic_if.c lkpi_iic_if.h pci_if.h pci_iov_if.h pcib_if.h vnode_if.h opt_stack.h usb_if.h opt_usb.h",
            "LINUXKPI_INCLUDES": "-I/usr/src/sys/compat/linuxkpi/common/include -I/usr/src/sys/compat/linuxkpi/dummy/include -include /usr/src/sys/compat/linuxkpi/common/include/linux/kconfig.h",
        })
        self.defined_override = set()
        self.busy = set()
        self.reset_module()

    def reset_module(self):
        self.path = [""]  # .PATH directories (absolute /usr/src/... strings); "" is the module's own dir
        self.rules = []   # make targets the Makefile defines itself
        self.recipes = {}  # target -> [shell lines]
        self.rule_deps = {}
        self.cur_rule = None
        self.kmod_included = False
        self.snap = None
        self.warnings = []
        self.errors = []

    # -- filesystem --
    def real(self, p):
        if p.startswith(TOP + "/"):
            return os.path.join(self.root, p[len(TOP) + 1:])
        if p == TOP:
            return self.root
        return p

    def exists(self, p):
        return os.path.exists(self.real(p))

    # -- expansion --
    def get(self, name):
        if name in self.v:
            if name in self.busy:
                return ""
            self.busy.add(name)
            try:
                return self.expand(self.v[name])
            finally:
                self.busy.discard(name)
        return None

    def val(self, name, default=""):  # value, expanded
        r = self.get(name)
        return default if r is None else r

    def expand(self, s):
        out = []
        i = 0
        n = len(s)
        while i < n:
            c = s[i]
            if c != "$":
                out.append(c)
                i += 1
                continue
            if i + 1 >= n:
                out.append("$")
                break
            d = s[i + 1]
            if d == "$":
                out.append("$")
                i += 2
            elif d in "{(":
                close = "}" if d == "{" else ")"
                depth = 1
                j = i + 2
                while j < n and depth:
                    if s[j] in "{(":
                        depth += 1
                    elif s[j] in "})":
                        depth -= 1
                    j += 1
                inner = s[i + 2:j - 1]
                out.append(self.evalvar(inner))
                i = j
            else:
                out.append(self.evalvar(d))
                i += 2
        return "".join(out)

    def split_mods(self, inner):
        # name, then :mod:mod ... respecting nested ${}
        depth = 0
        parts = []
        cur = []
        k = 0
        while k < len(inner):
            c = inner[k]
            if c in "{(":
                depth += 1
            elif c in "})":
                depth -= 1
            if c == ":" and depth == 0:
                parts.append("".join(cur))
                cur = []
            else:
                cur.append(c)
            k += 1
        parts.append("".join(cur))
        return parts

    def evalvar(self, inner):
        # modifiers like :S/a/b/ may contain ':' only in rare cases; not handled.
        if "@" in inner and ":@" in inner:
            raise Unsupported("variable modifier :@ in " + inner)
        parts = self.split_mods(inner)
        name = self.expand(parts[0])
        val = self.get(name)
        undefined = val is None
        if val is None:
            val = ""
        for m in parts[1:]:
            m = self.expand(m) if not m.startswith(("S", "C")) else m
            val, undefined = self.apply_mod(val, m, undefined)
        return val

    def apply_mod(self, val, m, undefined):
        words = val.split()
        if m.startswith("M"):
            pat = m[1:]
            return " ".join(w for w in words if fnmatch.fnmatchcase(w, pat)), False
        if m.startswith("N"):
            pat = m[1:]
            return " ".join(w for w in words if not fnmatch.fnmatchcase(w, pat)), False
        if m.startswith("U"):
            return (m[1:] if undefined else val), False
        if m.startswith("D"):
            return ("" if undefined else m[1:]), False
        if m == "Q":
            return val, False
        if m == "R":
            return " ".join(os.path.splitext(w)[0] for w in words), False
        if m == "E":
            return " ".join(os.path.splitext(w)[1][1:] for w in words), False
        if m == "T":
            return " ".join(w.rsplit("/", 1)[-1] for w in words), False
        if m == "H":
            return " ".join(w.rsplit("/", 1)[0] if "/" in w else "." for w in words), False
        if m == "O":
            return " ".join(sorted(words)), False
        if m == "u":
            seen = []
            for w in words:
                if w not in seen:
                    seen.append(w)
            return " ".join(seen), False
        if m in ("tl", "tu", "tA", "tw"):
            if m == "tl":
                return val.lower(), False
            if m == "tu":
                return val.upper(), False
            return val, False
        if m.startswith("S") or m.startswith("C"):
            d = m[1]
            body = m[2:]
            segs = body.split(d)
            pat, rep = segs[0], segs[1] if len(segs) > 1 else ""
            flags = segs[2] if len(segs) > 2 else ""
            g = "g" in flags
            cnt = 0 if g else 1
            if m[0] == "S":
                anch_s = pat.startswith("^")
                anch_e = pat.endswith("$")
                lit = pat.lstrip("^").rstrip("$")
                res = []
                for w in words:
                    if anch_s and anch_e:
                        res.append(rep if w == lit else w)
                    elif anch_s:
                        res.append(rep + w[len(lit):] if w.startswith(lit) else w)
                    elif anch_e:
                        res.append(w[:-len(lit)] + rep if w.endswith(lit) else w)
                    else:
                        res.append(w.replace(lit, rep) if g else w.replace(lit, rep, 1))
                return " ".join(res), False
            rx = re.compile(pat)
            rep2 = re.sub(r"\\(\d)", r"\\\1", rep)
            return " ".join(rx.sub(rep2, w, count=cnt) for w in words), False
        if re.fullmatch(r"\[\d+\]", m):
            k = int(m[1:-1])
            return (words[k - 1] if 0 < k <= len(words) else ""), False
        raise Unsupported("make modifier :" + m)

    # -- conditions --
    def cond(self, s):
        toks = []
        i = 0
        s = s.strip()
        n = len(s)
        while i < n:
            c = s[i]
            if c.isspace():
                i += 1
            elif s.startswith("&&", i) or s.startswith("||", i):
                toks.append(("op", s[i:i + 2]))
                i += 2
            elif s.startswith(("==", "!=", "<=", ">="), i):
                toks.append(("cmp", s[i:i + 2]))
                i += 2
            elif c in "<>":
                toks.append(("cmp", c))
                i += 1
            elif c == "!":
                toks.append(("op", "!"))
                i += 1
            elif c in "()":
                toks.append(("op", c))
                i += 1
            elif c == '"':
                j = s.index('"', i + 1)
                toks.append(("str", self.expand(s[i + 1:j])))
                i = j + 1
            elif c == "$":
                j = self.match_close(s, i)
                toks.append(("str", self.expand(s[i:j])))
                i = j
            else:
                m = re.match(r"(defined|empty|exists|make|target|commands)\(", s[i:])
                if m:
                    j = self.match_paren(s, i + m.end() - 1)
                    arg = s[i + m.end():j - 1]
                    f = m.group(1)
                    if f == "defined":
                        v = self.expand(arg)
                        toks.append(("bool", v in self.v and not v.startswith("@") or False))
                    elif f == "empty":
                        toks.append(("bool", self.evalvar(arg).strip() == ""))
                    elif f == "exists":
                        toks.append(("bool", self.exists(self.expand(arg))))
                    else:
                        toks.append(("bool", False))
                    i = j
                else:
                    m = re.match(r"[^\s()=!<>&|]+", s[i:])
                    if not m:
                        raise Unsupported("condition " + s)
                    toks.append(("str", m.group(0)))
                    i += m.end()
        self.ct = toks
        self.cp = 0
        r = self.c_or()
        if self.cp != len(toks):
            raise Unsupported("condition parse " + s)
        return r

    def match_close(self, s, i):
        d = s[i + 1]
        if d not in "{(":
            return i + 2
        depth = 0
        j = i + 1
        while j < len(s):
            if s[j] in "{(":
                depth += 1
            elif s[j] in "})":
                depth -= 1
                if depth == 0:
                    return j + 1
            j += 1
        raise Unsupported("unbalanced " + s)

    def match_paren(self, s, i):
        depth = 0
        j = i
        while j < len(s):
            if s[j] == "(":
                depth += 1
            elif s[j] == ")":
                depth -= 1
                if depth == 0:
                    return j + 1
            j += 1
        raise Unsupported("unbalanced " + s)

    def peek(self):
        return self.ct[self.cp] if self.cp < len(self.ct) else (None, None)

    def c_or(self):
        v = self.c_and()
        while self.peek() == ("op", "||"):
            self.cp += 1
            r = self.c_and()
            v = v or r
        return v

    def c_and(self):
        v = self.c_not()
        while self.peek() == ("op", "&&"):
            self.cp += 1
            r = self.c_not()
            v = v and r
        return v

    def c_not(self):
        if self.peek() == ("op", "!"):
            self.cp += 1
            return not self.c_not()
        return self.c_atom()

    def c_atom(self):
        t = self.peek()
        if t == ("op", "("):
            self.cp += 1
            v = self.c_or()
            if self.peek() != ("op", ")"):
                raise Unsupported("paren")
            self.cp += 1
            return v
        if t[0] == "bool":
            self.cp += 1
            return t[1]
        if t[0] == "str":
            self.cp += 1
            nt = self.peek()
            if nt[0] == "cmp":
                self.cp += 1
                rt = self.peek()
                self.cp += 1
                a, b = t[1], rt[1]
                if nt[1] == "==":
                    return a == b
                if nt[1] == "!=":
                    return a != b
                try:
                    x, y = float(a), float(b)
                except ValueError:
                    raise Unsupported("compare")
                return {"<": x < y, ">": x > y, "<=": x <= y, ">=": x >= y}[nt[1]]
            a = t[1].strip()
            if a == "":
                return False
            try:
                return float(a) != 0
            except ValueError:
                return True
        raise Unsupported("condition atom")

    # -- Makefile processing --
    def read_lines(self, path):
        with open(path, encoding="latin-1") as f:
            raw = f.read().split("\n")
        lines = []
        cur = ""
        for l in raw:
            if cur:
                l = cur + " " + l.lstrip()
                cur = ""
            if l.endswith("\\") and not l.endswith("\\\\"):
                cur = l[:-1].rstrip() + " "
                continue
            lines.append(l)
        return lines

    def strip_comment(self, l):
        # '#' starts a comment unless escaped; none of the module Makefiles quote it otherwise
        i = l.find("#")
        while i >= 0:
            if i > 0 and l[i - 1] == "\\":
                l = l[:i - 1] + l[i:]
                i = l.find("#", i)
                continue
            return l[:i]
        return l

    ASSIGN = re.compile(r"^([A-Za-z_.][A-Za-z0-9_.${}\-:\[\]]*?)\s*(\+|\?|:|!)?=\s*(.*)$")

    def run_file(self, path, dirstack=None):
        self.cur_makefile = path
        self.run(self.read_lines(path), path)

    def run(self, lines, path):
        # conditional stack: list of (parent_active, taken, active)
        stack = []
        idx = 0
        active = True

        def cur_active():
            return all(s[2] for s in stack)

        while idx < len(lines):
            raw = lines[idx]
            idx += 1
            if raw.startswith("\t") and self.cur_rule is not None and not raw.strip().startswith("#") and not re.match(r"\s*\.(if|ifdef|ifndef|elif|else|endif|for|endfor)\b", raw):
                if cur_active():
                    self.cur_rule.append(raw.strip().lstrip("@+-").strip())
                continue
            line = self.strip_comment(raw)
            ls = line.strip()
            if not ls:
                continue
            if line.startswith("\t") and not ls.startswith("."):
                if self.cur_rule is not None and cur_active():
                    r = ls.lstrip("@+-").strip()
                    self.cur_rule.append(r)
                continue  # recipe line
            if ls.startswith(".") and re.match(r"\.\s*(if|ifdef|ifndef|elif|else|endif|for|endfor|include|-include|sinclude|warning|error|undef|export|info|PATH|MAKEFLAGS|NOTMAIN|PHONY|MAIN|SUFFIXES|OBJDIR|ORDER|NOPATH|WAIT|MAKE)", ls):
                m = re.match(r"\.\s*([A-Za-z-]+(?:\.[A-Za-z]+)?)\s*(.*)", ls)
                d, rest = m.group(1), m.group(2)
                if d in ("if", "ifdef", "ifndef"):
                    parent = cur_active()
                    if not parent:
                        stack.append((False, True, False))
                        continue
                    if d == "if":
                        r = self.cond(rest)
                    elif d == "ifdef":
                        r = self.expand(rest.strip()) in self.v
                    else:
                        r = self.expand(rest.strip()) not in self.v
                    stack.append((parent, r, r))
                elif d == "elif":
                    parent, taken, act = stack.pop()
                    if not parent or taken:
                        stack.append((parent, taken or not parent, False))
                    else:
                        r = self.cond(rest)
                        stack.append((parent, r, r))
                elif d == "else":
                    parent, taken, act = stack.pop()
                    stack.append((parent, True, parent and not taken))
                elif d == "endif":
                    stack.pop()
                elif d == "for":
                    # gather the body
                    depth = 1
                    body = []
                    while idx < len(lines):
                        l2 = lines[idx]
                        idx += 1
                        s2 = self.strip_comment(l2).strip()
                        if re.match(r"\.\s*for\b", s2):
                            depth += 1
                        elif re.match(r"\.\s*endfor\b", s2):
                            depth -= 1
                            if depth == 0:
                                break
                        body.append(l2)
                    if cur_active():
                        fm = re.match(r"(.+?)\s+in\s+(.*)", rest)
                        vs = fm.group(1).split()
                        items = self.expand(fm.group(2)).split()
                        for k in range(0, len(items), len(vs)):
                            for vn, vv in zip(vs, items[k:k + len(vs)]):
                                self.v[vn] = esc(vv)
                            self.run(body, path)
                        for vn in vs:
                            self.v.pop(vn, None)
                elif not cur_active():
                    continue
                elif d in ("include", "-include", "sinclude"):
                    self.do_include(rest.strip(), path, d != "include")
                elif d == "warning" or d == "info":
                    continue
                elif d == "error":
                    self.errors.append(".error " + self.expand(rest))
                elif d == "undef":
                    self.v.pop(self.expand(rest.strip()), None)
                elif d == "PATH":
                    dirs = self.expand(rest.lstrip(":")).split()
                    self.path.extend(dirs)
                continue
            if not cur_active():
                continue
            # .PATH: handled as a rule
            mm = re.match(r"^\.PATH(\.\w+)?\s*:\s*(.*)$", ls)
            if mm:
                if not mm.group(1):
                    dirs = self.expand(mm.group(2)).split()
                    if dirs:
                        self.path.extend(dirs)
                continue
            self.cur_rule = None
            am = self.ASSIGN.match(line.strip())
            if am and not re.match(r"^[^\s=]*:\s", ls.split("=")[0] + " ") or (am and am.group(2) == ":"):
                self.assign(am.group(1), am.group(2), am.group(3))
                continue
            if am:
                self.assign(am.group(1), am.group(2), am.group(3))
                continue
            # a rule (target: deps)
            if re.match(r"^[^\s=:][^=]*:", ls):
                tg = self.expand(ls.split(":")[0]).split()
                deps = self.expand(ls.split(":", 1)[1]).split()
                self.rules.extend(tg)
                self.cur_rule = []
                for t in tg:
                    self.recipes[t] = self.cur_rule
                    self.rule_deps[t] = deps
                continue
            self.cur_rule = None
            self.warnings.append("unread line: " + ls[:80])

    def assign(self, name, op, val):
        name = self.expand(name)
        if op == "!":
            m = re.match(r"^cat\s+(\$\{KERNBUILDDIR\}|@KERNBUILDDIR@)/(opt_\w+\.h)\s*$", val.strip())
            if not m:
                raise Unsupported("shell assignment to " + name)
            self.v[name] = esc(" ".join(KHEADERS.get(m.group(2), [])))
            return
        if op == "?":
            if name not in self.v:
                self.v[name] = val.strip()
            return
        if op == ":":
            self.v[name] = esc(self.expand(val).strip())
        elif op == "+":
            old = self.v.get(name, "")
            self.v[name] = (old + " " + val.strip()).strip() if old else val.strip()
        else:
            self.v[name] = val.strip()
        if name == "CWARNEXTRA" or name == "CWARNFLAGS":
            if not self.kmod_included:
                self.defined_override.add(name)

    def do_include(self, arg, path, soft):
        m = re.match(r'[<"](.*)[>"]', arg)
        target = self.expand(m.group(1) if m else arg)
        base = os.path.basename(target)
        if base in ("bsd.kmod.mk",):
            # bsd.init.mk includes ../Makefile.inc at this point
            inc = os.path.join(os.path.dirname(os.path.dirname(self.cur_makefile)), "Makefile.inc")
            if os.path.exists(inc) and "/modules/" in self.cur_makefile:
                self.run(self.read_lines(inc), inc)
            self.kmod_included = True
            self.snap = {"CFLAGS": self.val("CFLAGS"), "EXPORT_SYMS": self.val("EXPORT_SYMS", "NO"), "PREFIX_SYMS": self.val("PREFIX_SYMS")}
            return
        if base.startswith("bsd.") or base in ("kmod.mk", "kern.opts.mk", "config.mk", "kern.pre.mk", "kern.post.mk", "kmod.opts.mk", "src.opts.mk", "local.kmod.mk"):
            return
        if base.endswith(".mk") or base == "Makefile.inc" or True:
            if target.startswith("/"):
                p = self.real(target)
            else:
                p = os.path.join(os.path.dirname(path), target)
            if os.path.exists(p):
                self.run_file(p)
            elif not soft:
                raise Unsupported("include of missing " + target)


KHEADERS = {}
KHEADERS_BY_ARCH = {}


def load_kernel_opts(root, arch):
    """config(8) in miniature: the opt_*.h files the GENERIC configuration of ARCH makes -> {header: [defines]}."""
    sysd = os.path.join(root, "sys")
    optmap = {}
    for fn in ("options", "options." + arch):
        p = os.path.join(sysd, "conf", fn)
        if not os.path.exists(p):
            continue
        for l in open(p, encoding="latin-1"):
            l = l.split("#")[0].split()
            if not l:
                continue
            name = l[0]
            hdr = l[1] if len(l) > 1 else "opt_" + name.lower() + ".h"
            optmap[name] = hdr
    opts = {}
    devices = set()
    seen = set()

    def parse(path):
        if path in seen:
            return
        seen.add(path)
        for l in open(path, encoding="latin-1"):
            l = l.split("#")[0].strip()
            if not l:
                continue
            w = l.split(None, 1)
            k = w[0]
            rest = w[1] if len(w) > 1 else ""
            if k == "include":
                inc = rest.strip().strip('"')
                for cand in (os.path.join(os.path.dirname(path), inc), os.path.join(sysd, "conf", inc)):
                    if os.path.exists(cand):
                        parse(cand)
                        break
                else:
                    raise SystemExit("config include not found: " + inc)
            elif k == "options":
                for o in rest.split(","):
                    o = o.strip()
                    if not o:
                        continue
                    if "=" in o:
                        a, b = o.split("=", 1)
                        opts[a.strip()] = b.strip().strip('"')
                    else:
                        opts[o.split()[0]] = "1"
            elif k == "nooptions":
                opts.pop(rest.split()[0], None)
            elif k == "device":
                devices.add(rest.split()[0])
            elif k == "nodevice":
                devices.discard(rest.split()[0])

    cdir = os.path.join(sysd, arch, "conf")
    parse(os.path.join(cdir, "DEFAULTS"))
    parse(os.path.join(cdir, "GENERIC"))
    for d in devices:
        opts["DEV_" + d.upper()] = "1"
    if arch == "arm64":
        pass
    headers = {}
    for h in set(optmap.values()):
        headers[h] = []
    for o, v in opts.items():
        if o.startswith("DEV_") and o not in optmap:
            continue
        h = optmap.get(o)
        if h is None:
            h = "opt_global.h" if o in () else "opt_" + o.lower() + ".h"
            if o not in optmap:
                # config puts options it does not know into opt_global.h? no: warns. Keep the default header name.
                pass
        headers.setdefault(h, []).append("#define %s %s" % (o, v))
    return {h: sorted(v) for h, v in headers.items()}, opts


def kern_opts_of(headers):
    s = set()
    for h, lines in headers.items():
        for l in lines:
            p = l.split()
            if len(p) >= 2:
                s.add(p[1])
    return s


# -------------------------------------------------------------------------------------------------------------

def module_dirs(root):
    out = []
    base = os.path.join(root, "sys", "modules")
    for dp, dn, fn in os.walk(base):
        if "Makefile" in fn:
            rel = os.path.relpath(dp, base)
            if rel != ".":
                out.append(rel)
    return sorted(out)


def new_make(root, arch, kern_opts, rel):
    KHEADERS.clear()
    KHEADERS.update({h: [l.split(None, 1)[1] if " " in l else l for l in ls] for h, ls in KHEADERS_BY_ARCH[arch].items()})
    mk = Make(root, arch, kern_opts)
    mk.v[".CURDIR"] = TOP + "/sys/modules/" + rel if rel else TOP + "/sys/modules"
    return mk


def default_subdirs(root, arch, kern_opts):
    """SUBDIR of sys/modules/Makefile for ARCH, recursively to leaves (relative to sys/modules)."""
    leaves = []

    def walk(rel):
        mk = new_make(root, arch, kern_opts, rel)
        mk.v["SUBDIR"] = ""
        p = os.path.join(root, "sys", "modules", rel, "Makefile")
        try:
            mk.run_file(p)
        except Unsupported:
            leaves.append(rel)
            return
        subs = [x for x in mk.val("SUBDIR").split() if not x.startswith(".")]
        if subs and not mk.kmod_included:
            for s in subs:
                walk(os.path.join(rel, s) if rel else s)
        elif subs:
            for s in subs:
                walk(os.path.join(rel, s) if rel else s)
            if mk.val("KMOD"):
                leaves.append(rel)
        elif mk.kmod_included:
            leaves.append(rel)

    walk("")
    return sorted(set(l for l in leaves if l))


GEN_RE = re.compile(r"^(opt_.*\.h|\w+_if\.[ch]|vnode_if(_newproto|_typedef)?\.[ch]|(usb|sdio|mii)devs(_data)?\.h|acpi_quirks\.h|bhnd_nvram_map(_data)?\.h)$")


def find_m_files(root, arch):
    """name -> path below sys/ of every *_if.m for ARCH (kern/ first, then ARCH's own directories)."""
    res = {}
    base = os.path.join(root, "sys")
    other = {"amd64": ("arm", "arm64", "i386", "powerpc", "riscv"), "arm64": ("amd64", "arm", "i386", "powerpc", "riscv", "x86")}[arch]
    for dp, dn, fn in sorted(os.walk(base)):
        rel = os.path.relpath(dp, base)
        if rel.split("/")[0] in other or rel.startswith("modules"):
            continue
        for f in fn:
            if f.endswith("_if.m"):
                res.setdefault(f[:-2], os.path.join(rel, f))
    return res


def spec_of(root, arch, rel, kern_opts, mfiles):
    mk = new_make(root, arch, kern_opts, rel)
    mk.v["KMOD"] = ""
    mk.v["CPP"] = "cpp"
    mk.run_file(os.path.join(root, "sys", "modules", rel, "Makefile"))
    if mk.errors:
        raise Unsupported("; ".join(mk.errors))
    if not mk.kmod_included:
        raise Unsupported("no bsd.kmod.mk include")
    V = mk.val
    kmod = V("KMOD").split()
    if not kmod:
        raise Unsupported("no KMOD")
    if len(kmod) > 1:
        raise Unsupported("several KMOD")
    # SRCS.<opt> for each KERN_OPT, as kmod.mk
    srcs = V("SRCS").split()
    for o in V("KERN_OPTS").split():
        srcs += V("SRCS." + o).split()
    mod_dir = TOP + "/sys/modules/" + rel
    bad = []
    gen_rules = {}
    file_copts_rules = {}
    mapflags_early = lambda x: x.replace(TOP + "/sys", "$S").replace("@OBJ@", "$W")
    firmws = V("FIRMWS").split()
    fwfiles = {w.split(":")[0] for w in firmws}
    srcset = set(srcs) | fwfiles
    for t, rec in mk.recipes.items():
        if not rec:
            continue
        if t in srcset:
            lines = []
            for ln in rec:
                mk.v[".TARGET"] = esc(t)
                mk.v["@"] = esc(t)
                deps = []
                for d in mk.rule_deps.get(t, []):
                    found = [(x or mod_dir) + "/" + d for x in mk.path if mk.exists((x or mod_dir) + "/" + d)]
                    deps.append(found[0] if found else d)
                mk.v[".ALLSRC"] = esc(" ".join(deps))
                mk.v[".IMPSRC"] = esc(deps[0] if deps else "")
                mk.v[">"] = mk.v[".ALLSRC"]
                mk.v["<"] = mk.v[".IMPSRC"]
                lines.append(mk.expand(ln).replace(TOP + "/sys", "$S").replace("@OBJ@", "."))
            gen_rules[t] = "\n".join(lines)
        elif t.endswith(".o") and t[:-2] + ".S" in srcset | set(x[:-2] + ".S" for x in []) or (t.endswith(".o") and t[:-2] + ".c" in srcset):
            stem = t[:-2]
            srcname = stem + ".S" if stem + ".S" in srcset else stem + ".c"
            raw = " ".join(rec)
            if "${CFLAGS:" in raw or len(rec) > 2 or (len(rec) == 2 and "CTFCONVERT_CMD" not in rec[1]):
                bad.append(t)
                continue
            mk.v["CFLAGS@@"] = "x"
            saved = {k: mk.v.get(k) for k in ("CFLAGS", ".IMPSRC", ".TARGET", "WERROR", "PROF")}
            mk.v["CFLAGS"] = "@@CFLAGS@@"
            mk.v[".IMPSRC"] = "@@SRC@@"
            mk.v[".TARGET"] = "@@OBJ@@"
            mk.v["PROF"] = ""
            words = shl(mk.expand(rec[0]))
            for k2, v2 in saved.items():
                if v2 is None:
                    mk.v.pop(k2, None)
                else:
                    mk.v[k2] = v2
            mk.v.pop("CFLAGS@@", None)
            if not words or words[0] != "cc":
                bad.append(t)
                continue
            extra = [w for w in words[1:] if w not in ("-c", "-o", "@@CFLAGS@@", "@@SRC@@", "@@OBJ@@", "-Werror")]
            file_copts_rules[srcname] = [mapflags_early(w) for w in extra]
        elif t.startswith(".") or t in ("all", "clean", "cleanall", "cscope", "clean_cscope") or t.endswith(".ko"):
            if t.endswith(".ko"):
                bad.append(t)
        else:
            bad.append(t)
    for k in ("BLOB_OBJS", "DTS", "DTSO", "OBJS", "SRCS_IN"):
        if V(k).strip():
            raise Unsupported("uses " + k)
    mod_dir = TOP + "/sys/modules/" + rel

    # resolve sources
    items = []
    seen = set()
    dps = [d for d in V("DPSRCS").split() if d != "offset.inc"]
    for s, isdp in [(x, False) for x in srcs] + [(x, True) for x in dps]:
        if s in seen:
            continue
        seen.add(s)
        if s == "assym.inc":
            items.append("g:assym.inc")
            continue
        if s in gen_rules:
            items.append("g:" + s)
            continue
        real_path = None
        for d in mk.path:
            if mk.exists((d or mod_dir) + "/" + s):
                real_path = (d or mod_dir) + "/" + s
                break
        if GEN_RE.match(s) and not (real_path and s.endswith(".c")):
            if re.match(r"^\w+_if\.[ch]$", s) and not s.startswith("vnode_if") and s[:-2] not in mfiles:
                raise Unsupported("no .m for " + s)
            items.append("g:" + s)
            continue
        if s.endswith(".h"):
            # a real header listed in SRCS only for dependency tracking
            found = [d for d in mk.path if mk.exists((d or mod_dir) + "/" + s)]
            if found:
                continue
            raise Unsupported("generated header %s" % s)
        if not s.endswith((".c", ".S")):
            if isdp:
                raise Unsupported("DPSRCS entry " + s)
            raise Unsupported("source type " + s)
        found = None
        for d in mk.path:
            dd = d or mod_dir
            if mk.exists(dd + "/" + s):
                found = dd + "/" + s
                break
        if not found:
            if s.endswith(".c") and s in mk.rules:
                raise Unsupported("generated source " + s)
            raise Unsupported("source not found: " + s)
        assert found.startswith(TOP + "/sys/")
        items.append(("d:" if isdp else "s:") + found[len(TOP + "/sys/"):] + ("=" + s if "/" in s else ""))
    fw_paths = {}
    for w in firmws:
        f = w.split(":")[0]
        if f in gen_rules:
            fw_paths[f] = "$W/" + f
            continue
        found = [(x or mod_dir) + "/" + f for x in mk.path if mk.exists((x or mod_dir) + "/" + f)]
        if not found:
            raise Unsupported("firmware file not found: " + f)
        fw_paths[f] = found[0].replace(TOP + "/sys", "$S")
    if firmws:
        items.append("g:%s.c" % kmod[0])
    if not items:
        raise Unsupported("no sources")

    # flags
    def mapflags(s):
        s = s.replace(TOP + "/sys", "$S").replace("@OBJ@", "$W")
        if TOP in s:
            raise Unsupported("flag outside sys: " + s)
        return s

    pre_cflags = (mk.snap or {"CFLAGS": V("CFLAGS")})["CFLAGS"]
    post_cflags = V("CFLAGS")
    # post-include additions are those after the snapshot value
    snap_cf = shl(pre_cflags)
    all_cf = shl(post_cflags)
    post = all_cf[len(snap_cf):] if all_cf[:len(snap_cf)] == snap_cf else []
    flags = [mapflags(f) for f in snap_cf]
    pre = [f for f in flags if not f.startswith("-I")]
    incs = [f for f in flags if f.startswith("-I")]
    postf = [mapflags(f) for f in post]

    # CWARNFLAGS / CWARNEXTRA as kern.mk leaves them
    cw_before = "CWARNFLAGS" in mk.defined_override
    cwe_before = "CWARNEXTRA" in mk.defined_override
    cw_mod = shl(V("CWARNFLAGS"))
    cwe_mod = shl(V("CWARNEXTRA"))
    cwarn = None
    if cw_mod or cwe_mod:
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        base = [
            "-Wall", "-Wstrict-prototypes", "-Wmissing-prototypes", "-Wpointer-arith", "-Wcast-qual", "-Wundef",
            "-Wno-pointer-sign", "-D__printf__=__freebsd_kprintf__", "-Wmissing-include-dirs", "-fdiagnostics-show-option",
            "-Wno-unknown-pragmas", "-Wswitch"]
        extra_default = ["-Wno-error=tautological-compare", "-Wno-error=empty-body", "-Wno-error=parentheses-equality",
                         "-Wno-error=unused-function", "-Wno-error=pointer-sign"]
        always = ["-Wno-error=shift-negative-value", "-Wno-address-of-packed-member"]
        if cwe_before:
            cwextra = cwe_mod[:]  # ?= default lost; module's flags come first, the += of kern.mk after
            idx = 0
            cwextra = cwe_mod + always
        else:
            cwextra = extra_default + always + cwe_mod
        if cw_before:
            cwf = cw_mod + ["-Wno-format-zero-length"]
        else:
            cwf = base + cwextra + ["-Wno-format-zero-length"] + cw_mod
        default = base + extra_default + always + ["-Wno-format-zero-length"]
        if cwf != default:
            cwarn = cwf
    file_copts = {}
    for k in list(mk.v):
        m = re.match(r"^(CFLAGS|CWARNFLAGS)\.(.+\.[cS])$", k)
        if m:
            fl = [mapflags(f) for f in shl(V(k))]
            file_copts.setdefault(m.group(2), []).extend(fl)
    for k, vv in file_copts_rules.items():
        file_copts.setdefault(k, []).extend(vv)
    es = (mk.snap or {}).get("EXPORT_SYMS", "NO").strip()
    es_kind, es_items = "no", []
    if es == "YES":
        es_kind = "yes"
    elif es == "NO" or es == "":
        es_kind = "no"
    else:
        words = es.split()
        if len(words) == 1 and mk.exists(mod_dir + "/" + words[0]):
            es_kind, es_items = "file", [words[0]]
        elif len(words) == 1 and mk.exists(TOP + "/sys/" + words[0]) and "/" in words[0]:
            es_kind, es_items = "file", [words[0]]
        else:
            es_kind, es_items = "list", words
    unk = [r for r in bad]
    if unk:
        raise Unsupported("Makefile rules: " + " ".join(unk[:4]))
    gens_m = {}
    for it in items:
        if it.startswith("g:") and re.match(r"^\w+_if\.[ch]$", it[2:]) and not it.startswith("g:vnode_if"):
            gens_m[it[2:-2]] = mfiles[it[2:-2]]
    return dict(
        kmod=kmod[0], rel=rel, srcs=items, copts_pre=pre, incs=incs, copts=postf, cwarn=cwarn, file_copts=file_copts,
        acflags=[mapflags(f) for f in shl(V("ACFLAGS"))], gen_rules=gen_rules, firmws=firmws, firmw_paths=fw_paths, license=V("FIRMWARE_LICENSE").strip(), export_kind=es_kind, export_items=es_items, prefix_syms=(mk.snap or {}).get("PREFIX_SYMS", "").strip(), m_files=gens_m,
        warnings=mk.warnings,
    )


def shl(v):
    try:
        return shlex.split(v)
    except ValueError:
        raise Unsupported("unbalanced quotes in flags: " + v[:60])


def q(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def ql(lst, ind="    "):
    if not lst:
        return "[]"
    if len(lst) <= 3 and sum(len(x) for x in lst) < 60:
        return "[" + ", ".join(q(x) for x in lst) + "]"
    return "[\n" + "".join(ind + "    " + q(x) + ",\n" for x in lst) + ind + "]"


def qd(d, ind="    "):
    if not d:
        return "{}"
    return "{\n" + "".join(ind + "    " + q(k) + ": " + ql(v, ind + "    ") + ",\n" for k, v in sorted(d.items())) + ind + "}"


def render(name, specs):
    """specs: {arch: spec or None}. One kmod() call; attributes that differ between architectures use select()."""
    have = [a for a in ("amd64", "arm64") if specs.get(a)]
    a0 = specs[have[0]]
    out = ['load("//sys/modules:kmod.bzl", "kmod")', "", "kmod("]
    out.append("    name = %s," % q(name))
    if a0["kmod"] != name:
        out.append("    kmod = %s," % q(a0["kmod"]))

    def attr(key, fmt):
        vals = {a: specs[a][key] for a in have}
        if len(have) == 2 and vals["amd64"] != vals["arm64"]:
            return ("    %s = select({\n        \"@platforms//cpu:aarch64\": %s,\n        \"//conditions:default\": %s,\n    }),"
                    % (key, fmt(vals["arm64"], "        "), fmt(vals["amd64"], "        ")))
        v = vals[have[0]]
        if not v:
            return None
        return "    %s = %s," % (key, fmt(v, "    "))
    for key, fmt in (("srcs", ql), ("copts_pre", ql), ("incs", ql), ("copts", ql), ("acflags", ql), ("cwarn", ql), ("file_copts", qd), ("export_syms_kind", None)):
        if key == "export_syms_kind":
            vals = {a: specs[a]["export_kind"] for a in have}
            if len(set(vals.values())) == 1 and vals[have[0]] != "no":
                out.append("    export_syms_kind = %s," % q(vals[have[0]]))
            elif len(set(vals.values())) > 1:
                out.append("    export_syms_kind = select({\"@platforms//cpu:aarch64\": %s, \"//conditions:default\": %s})," % (q(vals.get("arm64", "no")), q(vals.get("amd64", "no"))))
            continue
        specs_k = key
        s = None
        vals = {a: specs[a][key] for a in have}
        if key == "cwarn":
            vals = {a: specs[a][key] or [] for a in have}
        if len(have) == 2 and vals["amd64"] != vals["arm64"]:
            s = ("    %s = select({\n        \"@platforms//cpu:aarch64\": %s,\n        \"//conditions:default\": %s,\n    })," % (key, fmt(vals["arm64"], "        "), fmt(vals["amd64"], "        ")))
        elif vals[have[0]]:
            s = "    %s = %s," % (key, fmt(vals[have[0]], "    "))
        if s:
            out.append(s)
    ev = {a: specs[a]["export_items"] for a in have}
    if any(ev.values()):
        if len(have) == 2 and ev["amd64"] != ev["arm64"]:
            out.append("    export_syms = select({\"@platforms//cpu:aarch64\": %s, \"//conditions:default\": %s})," % (ql(ev["arm64"]), ql(ev["amd64"])))
        else:
            out.append("    export_syms = %s," % ql(ev[have[0]]))
    if a0["prefix_syms"]:
        out.append("    prefix_syms = %s," % q(a0["prefix_syms"]))
    mf = {}
    for a in have:
        mf.update(specs[a]["m_files"])
    if mf:
        out.append("    m_files = {")
        for k, v in sorted(mf.items()):
            out.append("        %s: %s," % (q(k), q(v)))
        out.append("    },")
    gr = {}
    for a in have:
        gr.update(specs[a]["gen_rules"])
    fwv = {a: specs[a]["firmws"] for a in have}
    if any(fwv.values()):
        out.append("    firmws = %s," % ql(fwv[have[0]]))
        out.append("    firmw_paths = {")
        for k, v in sorted(specs[have[0]]["firmw_paths"].items()):
            out.append("        %s: %s," % (q(k), q(v)))
        out.append("    },")
        if specs[have[0]]["license"]:
            out.append("    firmw_license = %s," % q(specs[have[0]]["license"]))
    if gr:
        out.append("    gen_rules = {")
        for k, v in sorted(gr.items()):
            out.append("        %s: %s," % (q(k), q(v)))
        out.append("    },")
    if have != ["amd64", "arm64"]:
        out.append("    archs = %s," % ql(have))
    out.append(")")
    return "\n".join(out) + "\n"


def main():
    args = sys.argv[1:]
    root = args[0]
    mode = args[1]
    kopts = {}
    kheaders = {}
    for a in ARCHS:
        kheaders[a], _ = load_kernel_opts(root, a)
        kopts[a] = kern_opts_of(kheaders[a])
    KHEADERS_BY_ARCH.update(kheaders)
    mfiles_by_arch = {a: find_m_files(root, a) for a in ARCHS}
    mfiles = mfiles_by_arch["amd64"]
    if mode == "--list":
        arch = args[2]
        for d in default_subdirs(root, arch, kopts[arch]):
            print(d)
        return
    if mode == "--show":
        for rel in args[2:]:
            for arch in ARCHS:
                try:
                    s = spec_of(root, arch, rel, kopts[arch], mfiles_by_arch[arch])
                    print(arch, rel, s)
                except Unsupported as e:
                    print(arch, rel, "UNSUPPORTED:", e)
        return
    if mode == "--write":
        built = {}
        report = {}
        mods = {a: set(default_subdirs(root, a, kopts[a])) for a in ARCHS}
        allm = sorted(set().union(*mods.values()))
        written = 0
        for rel in allm:
            specs = {}
            reasons = []
            for a in ARCHS:
                if rel not in mods[a]:
                    continue
                try:
                    specs[a] = spec_of(root, a, rel, kopts[a], mfiles_by_arch[a])
                except Unsupported as e:
                    reasons.append("%s: %s" % (a, e))
                except Exception as e:  # noqa
                    reasons.append("%s: internal %r" % (a, e))
            if reasons:
                report[rel] = reasons
                if not specs:
                    continue
                # one arch fails: keep only the other
            if not specs:
                continue
            name = rel.rsplit("/", 1)[-1]
            body = render(name, specs)
            p = os.path.join(root, "sys", "modules", rel, "BUILD.bazel")
            if os.path.exists(p) and not open(p).read().startswith('load("//sys/modules:kmod.bzl"'):
                report[rel] = report.get(rel, []) + ["existing hand-written BUILD.bazel kept"]
                continue
            open(p, "w").write(body)
            written += 1
        for rel, rs in sorted(report.items()):
            print("UNSUPPORTED", rel, " | ".join(rs))
        print("written", written, "of", len(allm))
        b = ['load(":kmod.bzl", "kernel_build_dir")', "",
             "# Written by gen_kmod.py: KERNBUILDDIR of the GENERIC kernel of each architecture (opt_*.h and interface headers).",
             'exports_files(["kmod.bzl", "systree.bzl", "gen_kmod.py"], visibility = ["//visibility:public"])', ""]
        for a in ARCHS:
            b.append("kernel_build_dir(")
            b.append('    name = "kernbuild_%s",' % a)
            b.append("    m_files = {")
            for k, v in sorted(mfiles_by_arch[a].items()):
                b.append("        %s: %s," % (q(k), q(v)))
            b.append("    },")
            b.append("    headers = {")
            for h, ls in sorted(kheaders[a].items()):
                b.append("        %s: %s," % (q(h), q("\n".join(ls))))
            b.append("    },")
            b.append('    visibility = ["//visibility:public"],')
            b.append(")")
            b.append("")
        open(os.path.join(root, "sys", "modules", "BUILD.bazel"), "w").write("\n".join(b))
        return


if __name__ == "__main__":
    main()
