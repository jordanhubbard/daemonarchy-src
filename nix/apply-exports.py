#!/usr/bin/env python3
"""Make the source files that nix packages install visible to //nix (NIX-004).

usage: apply-exports.py TREE exports.json [OUTDIR]

exports.json maps a Bazel package to the source files its Makefile installs (man pages, scripts, headers, data) that the
package's BUILD.bazel does not declare. Each BUILD.bazel gets one block at its end,
    # nix: source files installed by the Makefile (nix/gen-components.py)
    exports_files([...])
and a block of an earlier run is replaced, so the tool can be run again. With OUTDIR the changed BUILD.bazel files are
written there under their tree-relative paths and TREE is left alone.
"""
import json, os, re, sys
tree, ex = sys.argv[1], json.load(open(sys.argv[2]))
out = sys.argv[3] if len(sys.argv) > 3 else None
MARK = "# nix: source files installed by the Makefile (nix/gen-components.py)\n"
for pkg, files in sorted(ex.items()):
    p = os.path.join(tree, pkg, "BUILD.bazel") if pkg else os.path.join(tree, "BUILD.bazel")
    t = open(p).read()
    i = t.find(MARK)
    if i >= 0:  # drop only the block itself: later lines of the file are someone else's
        j = t.find("])\n", i)
        t = (t[:i].rstrip("\n") + "\n" + t[j + 3:].lstrip("\n")).rstrip("\n") + "\n"
        t = t.replace("\n\n\n", "\n\n")
    have = set(re.findall(r'"([^"]+)"', "".join(re.findall(r"exports_files\(\[[^\]]*\]", t))))
    names = [f for f in sorted(files) if f not in have]
    if not names:
        continue
    t = t.rstrip("\n") + "\n\n" + MARK + "exports_files([\n" + "".join('    "%s",\n' % n for n in names) + "])\n"
    dst = p if not out else os.path.join(out, os.path.relpath(p, tree))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    open(dst, "w").write(t)
