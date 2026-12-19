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
AREA_BIN = {"bin": "bin", "sbin": "sbin", "usr.bin": "usr/bin", "usr.sbin": "usr/sbin", "libexec": "usr/libexec",
            "secure": "usr/bin", "cddl": "usr/bin", "kerberos5": "usr/bin", "krb5": "usr/bin", "stand": "usr/bin"}

def members():
    out = {}
    for l in open(os.path.join(tree, "build/world_members.bzl")):
        m = re.match(r'\s*"//([^:]+):([^"]+)"', l)
        if m:
            out.setdefault(m.group(1), []).append(m.group(2))
    return out

def package_of(path):
    """Bazel package (dir with BUILD.bazel) that owns a tree-relative file path."""
    d = os.path.dirname(path)
    while d and not os.path.exists(os.path.join(tree, d, "BUILD.bazel")):
        d = os.path.dirname(d)
    return d

def label(path):
    p = package_of(path)
    rel = os.path.relpath(path, p) if p else path
    return "//%s:%s" % (p, rel)

def parse(mk):
    """-> (vars: name -> list of tokens, unconditional only; cond: set of names assigned conditionally; path: .PATH dirs)."""
    txt = open(mk, errors="replace").read().replace("\\\n", " ")
    v, cond, path, depth, loop = {}, set(), [], 0, 0
    for raw in txt.split("\n"):
        line = raw.split("#")[0].strip() if not raw.lstrip().startswith("#") else ""
        if not line:
            continue
        if line.startswith(".include") and "<" not in line and "bsd" not in line:
            cond.add("include:" + line.split(None, 1)[1].strip('"'))
        if line.startswith("."):
            d = line[1:].split()[0] if len(line) > 1 else ""
            if d in ("if", "ifdef", "ifndef", "ifmake", "ifnmake"): depth += 1
            elif d == "endif": depth -= 1
            elif d == "for": loop += 1
            elif d == "endfor": loop -= 1
            elif d == "PATH" or line.startswith(".PATH"):
                path += [p for p in re.sub(r"^\.PATH[^:]*:", "", line).split()]
            continue
        m = re.match(r"^([A-Za-z_][A-Za-z0-9_.${}\-]*)\s*([+?:!]?=)\s*(.*)$", line)
        if not m:
            continue
        name, op, val = m.groups()
        if depth or loop or op == "!=":
            cond.add(name)
            continue
        toks = val.split()
        if op == "+=": v.setdefault(name, []).extend(toks)
        elif op == "?=": v.setdefault(name, toks)
        else: v[name] = toks
    return v, cond, path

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
    if not os.path.exists(mkp):
        c["review"] = ["no Makefile"]; return c
    v, cond, ppath = parse(mkp)
    srcdir = lambda n: os.path.relpath(os.path.join(tree, pkg), tree)
    bindir = (v.get("BINDIR", [None])[0] or "/" + AREA_BIN.get(area, "usr/bin")).lstrip("/")
    binmode = v.get("BINMODE", ["555"])[0]
    libdir = (v.get("LIBDIR", ["/usr/lib"])[0]).lstrip("/")
    shlibdir = (v.get("SHLIBDIR", ["/" + libdir])[0]).lstrip("/")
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
        sd = (v.get("SCRIPTSDIR", ["/" + bindir])[0]).lstrip("/")
        src = os.path.join(pkg, s)
        if not os.path.exists(os.path.join(tree, src)):
            review.append("script %s not found" % s); continue
        c["files"][label(src)] = f"{sd}:{v.get('SCRIPTSMODE', [binmode])[0]}"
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
            review.append("man page %s not found (generated?)" % p)
    ml = [expand(x, v, dflt) for x in v.get("MLINKS", [])]
    if len(ml) % 2: review.append("odd MLINKS")
    else:
        for i in range(0, len(ml), 2):
            c["mlinks"].append(ml[i] + " " + ml[i + 1])
    for var, key in (("LINKS", "links"), ("SYMLINKS", "symlinks")):
        t = [expand(x, v, dflt) for x in v.get(var, [])]
        if len(t) % 2: review.append("odd " + var); continue
        for i in range(0, len(t), 2):
            s, d = t[i].lstrip("/"), t[i + 1].lstrip("/")
            if var == "SYMLINKS": s = t[i]  # a symlink target is kept as written
            c[key].append(d + ":" + s)
    # file groups
    groups = ["FILES", "INCS"] + v.get("CONFGROUPS", [])
    for g in groups:
        files = v.get(g, [])
        if not files: continue
        conf = g in v.get("CONFGROUPS", [])
        gdir = v.get(g + "DIR", ["/usr/include" + ("/private/" + v["LIB"][0] if "PRIVATELIB" in v and v.get("LIB") else "") if g == "INCS" else "/etc" if conf else None])[0]
        if not gdir: review.append(g + " has no " + g + "DIR"); continue
        gdir = expand(gdir, v, dflt).lstrip("/")
        mode = v.get(g + "MODE", ["644" if conf else "444"])[0]
        for f in files:
            if "$" in f: review.append(g + " token " + f); continue
            src = None
            for d in [pkg] + [r for r in (resolve(x, v, pkg) for x in ppath) if r]:
                if os.path.exists(os.path.join(tree, d, f)): src = os.path.join(d, f); break
            if not src: review.append("%s %s not found (generated?)" % (g, f)); continue
            l = label(src)
            fdir = expand(v.get("%sDIR_%s" % (g, os.path.basename(f)), [gdir])[0], v, dflt).lstrip("/")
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

areas = ["bin", "sbin", "usr.bin", "usr.sbin", "lib", "libexec", "secure", "cddl", "kerberos5", "krb5", "stand"] if which == "all" else [which]
only = os.environ.get("ONLY")
for a in areas:
    comps = [component(p, m) for p, m in run(a) if not only or p in only.split(",")]
    if os.environ.get("EXPORTS_OUT"):
        import json
        ex = exports(comps)
        path = os.environ["EXPORTS_OUT"]
        old = json.load(open(path)) if os.path.exists(path) else {}
        for k, vv in ex.items(): old[k] = sorted(set(old.get(k, [])) | vv)
        json.dump(old, open(path, "w"), indent=1, sort_keys=True)
    sys.stdout.write("== %s\n" % a)
    sys.stdout.write(emit(comps, a))
