#!/usr/bin/env python3
"""Draft nix/comp_<area>.bzl from the Makefiles of the converted directories (NIX-004). Reads text; runs no make.

usage: gen-components.py TREE area|all      (TREE is a checkout of the src repository)

For each directory that owns members of build/world_members.bzl, the Makefile is read for the variables that decide what
`make install` puts where (PROG, PROGNAME, BINDIR, BINMODE, LIB, SHLIB_MAJOR, SHLIBDIR, MAN, MLINKS, LINKS, SYMLINKS,
SCRIPTS, INCS, FILES and the other file groups with their DIR/MODE/NAME) and each component is written as a dict for
nix_component. Assignments inside .if, .for or with an unexpanded ${} are not guessed: they go in the `review` list of the
component, which the writer then settles by reading the Makefile (see nix/README entries in the component file).
"""
import os, re, sys

tree, which = sys.argv[1], sys.argv[2]
AREAS = ["bin", "sbin", "usr.bin", "usr.sbin", "lib", "libexec", "secure", "cddl", "kerberos5", "krb5", "stand", "share", "tests", "contrib"]
AREA_BIN = {"bin": "bin", "sbin": "sbin", "usr.bin": "usr/bin", "usr.sbin": "usr/sbin", "libexec": "usr/libexec",
            "secure": "usr/bin", "cddl": "usr/bin", "kerberos5": "usr/bin", "krb5": "usr/bin", "stand": "usr/bin", "share": "usr/share"}

def calls(txt, fns="cc_binary|freebsd_lib"):
    """(function, argument text) of the top-level cc_binary( and freebsd_lib( calls of a BUILD file, with balanced parentheses."""
    for m in re.finditer(r"^(%s)\(" % fns, txt, re.M):
        i, d, q = m.end(), 1, None
        while i < len(txt) and d:
            ch = txt[i]
            if q:
                if ch == "\\": i += 1
                elif ch == q: q = None
            elif ch in "\"'": q = ch
            elif ch == "(": d += 1
            elif ch == ")": d -= 1
            i += 1
        yield m.group(1), txt[m.end():i - 1]

def members():
    """package -> output names: the labels of build/world_members.bzl, plus what the BUILD.bazel of every other converted
    directory declares itself (cc_binary programs and shared objects, freebsd_lib libraries)."""
    out = {}
    for l in open(os.path.join(tree, "build/world_members.bzl")):
        m = re.match(r'\s*"//([^:]+):([^"]+)"', l)
        if m:
            out.setdefault(m.group(1), []).append(m.group(2))
    for area in AREAS:
        for root, dirs, files in os.walk(os.path.join(tree, area)):
            dirs[:] = [d for d in dirs if d != "tests" and not d.startswith("bazel-")]
            if "BUILD.bazel" not in files or "Makefile" not in files:
                continue
            pkg = os.path.relpath(root, tree)
            txt = open(os.path.join(root, "BUILD.bazel"), errors="replace").read()
            found = []
            allpub = re.search(r"default_visibility\s*=\s*\[[^\]]*public", txt) is not None
            public = {n.group(1) for fn, body in calls(txt, r"\w+") if "//visibility:public" in body for n in [re.search(r'\bname\s*=\s*"([^"]+)"', body)] if n}
            for fn, body in calls(txt):
                n = re.search(r'\bname\s*=\s*"([^"]+)"', body)
                if not n:
                    continue
                if fn == "cc_binary":
                    if "linkshared" not in body or ".so." in n.group(1):
                        found.append(n.group(1))
                elif fn == "freebsd_lib":
                    mj = re.search(r"shlib_major\s*=\s*(\d+)", body)
                    st = re.search(r'so_stem\s*=\s*"([^"]+)"', body)
                    if mj: found.append("lib%s.so.%s" % (st.group(1) if st else n.group(1), mj.group(1)))
            v0 = parse(os.path.join(root, "Makefile"), pkg)[0]
            if "INTERNALLIB" not in v0:
                for pr in v0.get("PROG", []) + v0.get("PROGS", []) + v0.get("PROG_CXX", []):
                    if re.search(r'name\s*=\s*"%s"' % re.escape(pr), txt): found.append(pr)
                if v0.get("LIB") and v0.get("SHLIB_MAJOR"):
                    so = "lib%s%s.so.%s" % ("private" if "PRIVATELIB" in v0 else "", v0["LIB"][0], v0["SHLIB_MAJOR"][0])
                    if so in txt: found.append(so)
            if not found and re.search(r"^(SCRIPTS|FILES|INCS|MAN|CONFGROUPS)\b[^=]*=", open(os.path.join(root, "Makefile"), errors="replace").read(), re.M):
                out.setdefault(pkg, [])
            have = set(out.get(pkg, []))
            found = [f for f in found if allpub or ".so." in f or f in public or f in have]
            for f in found:
                if f not in have and not f.startswith("mk") :
                    out.setdefault(pkg, []).append(f)
    return out

def package_of(path):
    """Bazel package (dir with BUILD.bazel) that owns a tree-relative file path."""
    d = os.path.dirname(path)
    while d and not os.path.exists(os.path.join(tree, d, "BUILD.bazel")):
        d = os.path.dirname(d)
    return d

def generated(pkg, name):
    """True if a rule of pkg's BUILD.bazel has `name` among its outs and is public (a generated file is addressed by that
    name, and a file of another package needs the rule's visibility)."""
    b = os.path.join(tree, pkg, "BUILD.bazel")
    if not os.path.exists(b):
        return False
    for fn, body in calls(open(b, errors="replace").read(), "genrule"):
        if re.search(r'outs\s*=\s*\[[^\]]*"%s"' % re.escape(name), body):
            return "//visibility:public" in body
    return False

def man_extra():
    """man pages that nix/BUILD.bazel makes with genrules (the Makefile recipes: cat, sed)"""
    f = os.path.join(os.path.dirname(os.path.abspath(__file__)), "man_extra.txt")
    return {l.split("=")[0]: (l.split("=")[1] if "=" in l else "//nix:" + l) for l in open(f).read().split()} if os.path.exists(f) else {}

_MANIDX = {}
def man_index():
    """basename -> [paths] of every man page source in the vendored trees (used when the Makefile's .PATH is not resolvable)."""
    if not _MANIDX:
        for top in ("contrib", "crypto", "sys/contrib", "cddl", "lib", "usr.bin", "usr.sbin", "libexec", "secure", "kerberos5", "krb5"):
            for r, ds, fs in os.walk(os.path.join(tree, top)):
                ds[:] = [d for d in ds if d not in ("tests", "test", ".git")]
                for n in fs:
                    if re.search(r"\.[1-9][a-z]*$", n): _MANIDX.setdefault(n, []).append(os.path.relpath(os.path.join(r, n), tree))
        _MANIDX[""] = []
    return _MANIDX

def label(path):
    path = os.path.normpath(path)
    p = package_of(path)
    rel = os.path.relpath(path, p) if p else path
    return "//%s:%s" % (p, rel)

def parse(mk, pkg=None):
    """-> (vars: name -> list of tokens, unconditional only; cond: set of names assigned conditionally; path: .PATH dirs).
    Like bsd.init.mk, the Makefile.inc of the parent directory is read first; local .include "file" lines are followed."""
    st = ({}, set(), [])
    par = os.path.join(tree, pkg, "..", "Makefile.inc") if pkg else None
    if par and os.path.exists(par):
        _parse(par, st, pkg, 0)
    _parse(mk, st, pkg, 0)
    return st

_OPTS = None
def mk_default(name):
    """True/False: the default of MK_<name> in share/mk/src.opts.mk, None when it is not a plain option."""
    global _OPTS
    if _OPTS is None:
        t = open(os.path.join(tree, "share/mk/src.opts.mk"), errors="replace").read().replace("\\\n", " ")
        y = re.search(r"^__DEFAULT_YES_OPTIONS\s*=([^\n]*)", t, re.M)
        n = re.search(r"^__DEFAULT_NO_OPTIONS\s*=([^\n]*)", t, re.M)
        _OPTS = ({w for w in (y.group(1).split() if y else [])}, {w for w in (n.group(1).split() if n else [])})
    if name in _OPTS[0]: return True
    if name in _OPTS[1]: return False
    return None

def cond_value(expr):
    """Value of a .if expression made only of ${MK_X} ==/!= "yes"/"no" clauses joined by && or ||, else None."""
    ors = []
    for part in expr.split("||"):
        ands = []
        for cl in part.split("&&"):
            m = re.match(r'^\s*\$\{MK_([A-Z0-9_]+)\}\s*(==|!=)\s*"?(yes|no)"?\s*$', cl)
            if not m: return None
            d = mk_default(m.group(1))
            if d is None: return None
            val = "yes" if d else "no"
            ands.append((val == m.group(3)) == (m.group(2) == "=="))
        ors.append(all(ands))
    return any(ors)

def _parse(mk, st, pkg, nest):
    v, cond, path = st
    txt = open(mk, errors="replace").read().replace("\\\n", " ")
    depth = loop = 0
    stk = []  # per open .if: [value True/False/None, some earlier branch of the chain was taken]
    for raw in txt.split("\n"):
        line = raw.split("#")[0].strip() if not raw.lstrip().startswith("#") else ""
        if not line:
            continue
        if re.match(r"^\.s?-?include\b", line) and "<" not in line:
            target = line.split(None, 1)[1].strip().strip('"')
            r = resolve(target, v, pkg) if pkg else None
            if r is not None:
                cur = os.path.relpath(os.path.dirname(mk), tree)
                for base_dir in (cur, pkg):
                    cand = os.path.normpath(os.path.join(base_dir, r))
                    if os.path.isfile(os.path.join(tree, cand)) and not r.startswith(("usr", "lib", "sys", "share", "contrib", "krb5", "secure", "cddl", "kerberos5")):
                        r = cand; break
                else:
                    r = os.path.normpath(r)
            if r and os.path.isfile(os.path.join(tree, r)) and nest < 8 and not any(x[0] is not True for x in stk) and not loop:
                _parse(os.path.join(tree, r), st, pkg, nest + 1)
            elif "bsd." not in target and not target.startswith("../Makefile.inc"):
                cond.add("include:" + target)
        if line.startswith("."):
            d = line[1:].split()[0] if len(line) > 1 else ""
            if d in ("if", "ifdef", "ifndef", "ifmake", "ifnmake"):
                val = cond_value(line[1 + len(d):]) if d == "if" else None
                stk.append([val, val is True])
            elif d == "elif":
                val = cond_value(line[5:]) if stk else None
                if stk:
                    if stk[-1][1]: stk[-1][0] = False
                    else: stk[-1][0] = val; stk[-1][1] = val is True
            elif d == "else":
                if stk:
                    if stk[-1][1]: stk[-1][0] = False
                    elif stk[-1][0] is False: stk[-1][0] = True
                    elif stk[-1][0] is True: stk[-1][0] = False
            elif d == "endif":
                if stk: stk.pop()
            elif d == "for": loop += 1
            elif d == "endfor": loop -= 1
            elif d == "PATH" or line.startswith(".PATH"):
                path += [p for p in re.sub(r"^\.PATH[^:]*:", "", line).split()]
            continue
        m = re.match(r"^([A-Za-z_][A-Za-z0-9_.${}\-]*)\s*([+?:!]?=)\s*(.*)$", line)
        if not m:
            continue
        name, op, val = m.groups()
        if any(x[0] is False for x in stk) and not loop:
            continue
        if any(x[0] is None for x in stk) or loop or op == "!=":
            cond.add(name)
            continue
        toks = val.split()
        if op == "+=": v.setdefault(name, []).extend(toks)
        elif op == "?=": v.setdefault(name, toks)
        else: v[name] = toks

def resolve(x, v, pkg):
    """Expand ${SRCTOP}, ${.CURDIR}[:H...] and single-valued Makefile variables in a path; None if not fully resolved."""
    for _ in range(6):
        y = re.sub(r"\$\{\.CURDIR((?::H)*)\}", lambda m: pkg if not m.group(1) else "/".join(pkg.split("/")[:-len(m.group(1)) // 2] or [""]), x)
        y = y.replace("${SRCTOP}/", "").replace("${SRCTOP}", "").replace("${.CURDIR}", pkg)
        y = re.sub(r"\$\{([A-Za-z0-9_]+)\}", lambda m: v[m.group(1)][0] if m.group(1) in v and len(v[m.group(1)]) == 1 else m.group(0), y)
        if y == x: break
        x = y
    return None if "$" in x else x.lstrip("/")

def run(area):
    mem = members()
    for pkg in sorted(mem):
        if pkg.split("/")[0] == area:
            yield pkg, mem[pkg]

def expand(tok, v, dflt={}):
    for k in ("BINDIR", "SHAREDIR", "LIBDIR", "SHLIBDIR", "INCLUDEDIR", "CONFDIR"):
        if "${%s}" % k in tok:
            tok = tok.replace("${%s}" % k, v[k][0] if k in v else dflt.get(k, "${%s}" % k))
    return tok

def component(pkg, mems):
    area = pkg.split("/")[0]
    mkp = os.path.join(tree, pkg, "Makefile")
    c = {"dir": pkg, "files": {}, "renames": {}, "man": [], "mlinks": [], "links": [], "symlinks": []}
    review = []
    bp = os.path.join(tree, pkg, "BUILD.bazel")
    if os.path.exists(bp):
        bt = open(bp, errors="replace").read()
        if re.search(r'^tests_tree\(\s*name\s*=\s*"tree"', bt, re.M):
            # a tests directory modelled as one directory artifact (build/ltest.bzl); /usr/tests/<path without its "tests" parts>
            c["tests_tree"] = f"//{pkg}:tree"
            c["tests_dir"] = "usr/tests/" + "/".join(x for x in pkg.split("/") if x != "tests")
            c["review"] = []
            return c
        m = re.search(r'^atf_tests\((.*?)^\)', bt, re.S | re.M)
        td = re.search(r'testsdir\s*=\s*"([^"]+)"', m.group(1)) if m else None
        if td:  # tests directory: bsd.test.mk installs every test, helper, Kyuafile and data file in testsdir
            c["tests"] = [f"//{pkg}:install", f"//{pkg}:data", td.group(1).strip("/")]
            c["review"] = []
            return c
    if not os.path.exists(mkp):
        c["review"] = ["no Makefile"]; return c
    v, cond, ppath = parse(mkp, pkg)
    srcdir = lambda n: os.path.relpath(os.path.join(tree, pkg), tree)
    bvars = {"LIBEXECDIR": "/usr/libexec", "LIBDIR_BASE": "/usr/lib", "SHAREDIR": "/usr/share", "INCLUDEDIR": "/usr/include", "CONFDIR": "/etc", "SRCTOP": ""}
    def sub(x):
        for _ in range(8):
            y = re.sub(r"\$\{([A-Za-z0-9_]+)\}", lambda m: (v[m.group(1)][0] if m.group(1) in v and len(v[m.group(1)]) == 1 else bvars.get(m.group(1), m.group(0))), x)
            if y == x: break
            x = y
        return x
    bindir = sub(v.get("BINDIR", ["/" + AREA_BIN.get(area, "usr/bin")])[0]).lstrip("/")
    binmode = v.get("BINMODE", ["555"])[0]
    libdir = sub(v.get("LIBDIR", ["${LIBDIR_BASE}"])[0]).lstrip("/")
    bvars["LIBDIR"] = "/" + libdir
    shlibdir = sub(v.get("SHLIBDIR", ["${LIBDIR}"])[0]).lstrip("/")
    dflt = {"BINDIR": "/" + bindir, "LIBDIR": "/" + libdir, "SHLIBDIR": "/" + shlibdir, "INCLUDEDIR": "/usr/include", "CONFDIR": "/etc", "SHAREDIR": "/usr/share"}
    names = set(v.get("PROG", []) + v.get("PROGS", []) + v.get("PROG_CXX", []) + v.get("PROG_CXX", []))
    progs = [m for m in mems if ".so." not in m and (m in names or not names)]
    for m in mems:
        if ".so." not in m and m not in progs: review.append("member %s is not a PROG of the Makefile (build tool or test): not installed" % m)
    shlibs = [m for m in mems if ".so." in m]
    pn = v.get("PROGNAME", [None])[0]
    for m in progs:
        name = pn if pn and len(progs) == 1 else m
        c["files"][f"//{pkg}:{m}"] = f"{bindir}:{binmode}"
        if name != m: c["renames"][m] = name
    for m in shlibs:
        c["files"][f"//{pkg}:{m}"] = f"{shlibdir}:{v.get('LIBMODE', ['444'])[0]}"
        if "PRIVATELIB" in v or True:
            dev = m.split(".so.")[0] + ".so"
            if shlibdir == libdir:
                tgt = m
            else:
                up = "../" * (len(libdir.split("/")))
                tgt = up + shlibdir + "/" + m
            c["symlinks"].append(f"{libdir}/{dev}:{tgt}")
    # scripts
    for s in v.get("SCRIPTS", []):
        base = os.path.basename(s); name = v.get("SCRIPTSNAME", [os.path.splitext(base)[0]])[0]
        sd = sub(v.get("SCRIPTSDIR", ["/" + bindir])[0]).lstrip("/")
        src = os.path.join(pkg, s)
        if not os.path.exists(os.path.join(tree, src)) and not generated(pkg, s):
            review.append("script %s not found" % s); continue
        c["files"][label(src) if os.path.exists(os.path.join(tree, src)) else f"//{pkg}:{s}"] = f"{sd}:{v.get('SCRIPTSMODE', [binmode])[0]}"
        if name != base: c["renames"][base] = name
    # man pages
    mans = list(v.get("MAN", []))
    for n in range(1, 10): mans += v.get("MAN%d" % n, [])
    if not mans and v.get("PROG") and not any(k.startswith("MAN") for k in list(v) + list(cond)): mans = [v["PROG"][0] + ".1"]
    if "MANDIR" in v: review.append("MANDIR set")
    for p in mans:
        if "$" in p:
            review.append("MAN token " + p); continue
        for d in [pkg] + [r for r in (resolve(x, v, pkg) for x in ppath) if r]:
            if os.path.exists(os.path.join(tree, d, p)):
                c["man"].append(label(os.path.join(d, p))); break
        else:
            if generated(pkg, p): c["man"].append(f"//{pkg}:{p}")
            else:
                idx = man_index(); cand = idx.get(p, [])
                if len(cand) == 1:
                    c["man"].append(label(cand[0]))
                else:
                    var = []
                    for sfx in ("x",):  # ncurses: .3x is cat'd to .3 by the Makefile
                        var = idx.get(p + sfx, []) if p.endswith(".3") else []
                        if var: break
                    if len(var) == 1:
                        c["man"].append(label(var[0])); c["renames"][os.path.basename(var[0])] = p
                    elif p in man_extra(): c["man"].append(man_extra()[p])
                    else: review.append("man page %s not found (generated?)" % p)
    ml = [sub(expand(x, v, dflt)) for x in v.get("MLINKS", [])]
    if len(ml) % 2: review.append("odd MLINKS")
    else:
        for i in range(0, len(ml), 2):
            c["mlinks"].append(ml[i] + " " + ml[i + 1])
    for var, key in (("LINKS", "links"), ("SYMLINKS", "symlinks")):
        t = [sub(expand(x, v, dflt)) for x in v.get(var, [])]
        if len(t) % 2: review.append("odd " + var); continue
        for i in range(0, len(t), 2):
            s, d = t[i].lstrip("/"), t[i + 1].lstrip("/")
            if var == "SYMLINKS": s = t[i]  # a symlink target is kept as written
            c[key].append(d + ":" + s)
    # locale data (share/*def): every locale L has a generated file installed as LOCALEDIR/L/FILESNAME; SAME pairs are links
    if v.get("FILESNAME") and v.get("LOCALEDIR") and v.get("LOCALES"):
        ld = sub(expand(v["LOCALEDIR"][0], v, dflt)).lstrip("/")
        ext = ".LC_COLLATE" if "colldef" in pkg else ".LC_CTYPE" if "ctypedef" in pkg else ".out"
        names = list(v["LOCALES"])
        mp = v.get("LOCALES_MAPPED", [])
        names += mp[1::2]
        sp = v.get("SYMPAIRS", [])
        names += [x[:-4] for x in sp[1::2] if x.endswith(".src")]
        fname = v["FILESNAME"][0]
        for n in sorted(set(names)):
            c["files"][f"//{pkg}:{n}{ext}"] = f"{ld}/{n}:444"
            c["renames"][f"{n}{ext}"] = fname
        same = v.get("SAME", [])
        for i in range(0, len(same) - 1, 2):
            c["symlinks"].append(f"{ld}/{same[i + 1]}/{fname}:../{same[i]}/{fname}")
    # file groups
    groups = ["FILES", "INCS"] + v.get("CONFGROUPS", [])
    for g in groups:
        files = v.get(g, [])
        if not files or (g == "FILES" and v.get("FILESNAME") and v.get("LOCALES")): continue
        conf = g in v.get("CONFGROUPS", [])
        gdir = v.get(g + "DIR", ["/usr/include" + ("/private/" + v["LIB"][0] if "PRIVATELIB" in v and v.get("LIB") else "") if g == "INCS" else "/etc" if conf else None])[0]
        if not gdir: review.append(g + " has no " + g + "DIR"); continue
        gdir = sub(expand(gdir, v, dflt)).lstrip("/")
        mode = v.get(g + "MODE", ["644" if conf else "444"])[0]
        for f in files:
            if "$" in f: review.append(g + " token " + f); continue
            src = None
            for d in [pkg] + [r for r in (resolve(x, v, pkg) for x in ppath) if r]:
                if os.path.exists(os.path.join(tree, d, f)): src = os.path.join(d, f); break
            if not src and not generated(pkg, f): review.append("%s %s not found (generated?)" % (g, f)); continue
            l = label(src) if src else f"//{pkg}:{f}"
            fdir = sub(expand(v.get("%sDIR_%s" % (g, os.path.basename(f)), [gdir])[0], v, dflt)).lstrip("/")
            if l in c["files"]: review.append("duplicate " + l); continue
            c["files"][l] = f"{fdir}:{mode}"
            nm = v.get(f"{g}NAME_{os.path.basename(f)}", v.get(g + "NAME", [None]))[0]
            if nm: c["renames"][os.path.basename(f)] = nm
    for x in sorted(cond):
        if x.startswith("include:"): review.append("includes " + x[8:])
        elif re.match(r"^(MAN|MLINKS|LINKS|SYMLINKS|SCRIPTS|FILES|INCS|PROG|PROGS|PROG_CXX|BINDIR|BINMODE|PROGNAME|LIB|SHLIB_MAJOR|SHLIBDIR|CONFGROUPS)(_.*)?$", x):
            review.append("conditional " + x)
    for x in ("PROGS", "INTERNALLIB"):
        if x in v: review.append("has " + x)
    if "$" in bindir: review.append("BINDIR " + bindir)
    if v.get("PROG") and not progs: review.append("PROG %s has no member" % v["PROG"])
    for l in [l for l, d in c["files"].items() if "$" in d]:
        review.append("%s dropped: install dir %s has an unresolved variable" % (l, c["files"].pop(l)))
    for key in ("links", "symlinks", "mlinks"):
        bad = [x for x in c[key] if "$" in x]
        c[key] = [x for x in c[key] if "$" not in x]
        review += ["%s dropped: %s" % (key, x) for x in bad]
    for l in [l for l in c["files"] if os.path.isdir(os.path.join(tree, l[2:].replace(":", "/")))]:
        review.append("%s dropped: a directory" % l); c["files"].pop(l)
    for key in ("links", "symlinks", "mlinks", "man"):
        c[key] = list(dict.fromkeys(c[key]))
    c["review"] = review
    return c

def q(s): return '"%s"' % s.replace("\\", "\\\\").replace('"', '\\"')

def emit(comps, area):
    out = ['"""Install layouts of the %s/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""\n' % area,
           "COMPONENTS = [\n"]
    for c in comps:
        for r in c.get("review", []):
            out.append("    # review: %s\n" % r)
        out.append("    {\n        \"dir\": %s,\n" % q(c["dir"]))
        if c["files"]:
            out.append("        \"files\": {\n")
            for k in sorted(c["files"]): out.append("            %s: %s,\n" % (q(k), q(c["files"][k])))
            out.append("        },\n")
        if c.get("tests_tree"):
            out.append("        \"tests_tree\": %s,\n        \"tests_dir\": %s,\n" % (q(c["tests_tree"]), q(c["tests_dir"])))
        if c.get("tests"):
            out.append("        \"tests\": [%s],\n" % ", ".join(q(x) for x in c["tests"]))
        for key in ("renames",):
            if c[key]:
                out.append("        \"renames\": {%s},\n" % ", ".join("%s: %s" % (q(a), q(b)) for a, b in sorted(c[key].items())))
        for key in ("man", "mlinks", "links", "symlinks"):
            if c[key]:
                out.append("        \"%s\": [\n%s        ],\n" % (key, "".join("            %s,\n" % q(x) for x in c[key])))
        out.append("    },\n")
    out.append("]\n")
    return "".join(out)

def exports(comps):
    """package -> source files that components install through labels, for apply-exports.py"""
    ex = {}
    for c in comps:
        labs = list(c["files"]) + list(c["man"])
        for l in labs:
            pkg, _, name = l[2:].partition(":")
            if os.path.isfile(os.path.join(tree, pkg, name)):
                b = open(os.path.join(tree, pkg, "BUILD.bazel")).read()
                if not re.search(r'name\s*=\s*"%s"' % re.escape(name), b):
                    ex.setdefault(pkg, set()).add(name)
    return ex

areas = AREAS if which == "all" else [which]
only = os.environ.get("ONLY")
outdir = os.environ.get("OUTDIR")      # write comp_<area>.bzl and exports.json there instead of stdout
import json
allex = {}
for a in areas:
    comps = [component(p, m) for p, m in run(a) if not only or p in only.split(",")]
    empty = [c["dir"] for c in comps if not (c["files"] or c["man"] or c.get("tests") or c.get("tests_tree"))]
    comps = [c for c in comps if (c["files"] or c["man"] or c.get("tests") or c.get("tests_tree")) and c["dir"] not in os.environ.get("EXCLUDE", "").split(",")]
    if outdir: open(os.path.join(outdir, "empty.txt"), "a").write("".join(e + "\n" for e in empty))
    for k, vv in exports(comps).items(): allex.setdefault(k, set()).update(vv)
    if outdir:
        open(os.path.join(outdir, "comp_%s.bzl" % a.replace(".", "_")), "w").write(emit(comps, a))
        print("%s: %d components, %d with review notes" % (a, len(comps), sum(1 for c in comps if c.get("review"))))
    else:
        sys.stdout.write("== %s\n" % a)
        sys.stdout.write(emit(comps, a))
if outdir:
    json.dump({k: sorted(v) for k, v in allex.items()}, open(os.path.join(outdir, "exports.json"), "w"), indent=1, sort_keys=True)
