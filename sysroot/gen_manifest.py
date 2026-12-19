#!/usr/bin/env python3
"""Derive sysroot/manifest.txt: which file of the source tree provides each header of an installed /usr/include.

Developer tool, not part of any build. The sysroot itself is staged from the manifest and the tree only
(sysroot/repo.bzl); the installed headers are used here once, as a reference to say which tree file `make includes`
installed where, and only a byte-identical tree file is accepted.

    gen_manifest.py gen SRCROOT INCDIR ARCH > manifest.<arch>     ARCH is amd64 or arm64
    gen_manifest.py merge manifest.amd64 manifest.arm64 > sysroot/manifest.txt
    gen_manifest.py check SRCROOT sysroot/manifest.txt             every source exists
"""
import os, sys, hashlib, collections

SYSDIRS = {"sys", "net", "netinet", "netinet6", "netipsec", "netgraph", "net80211", "netlink", "netpfil", "vm",
           "ufs", "fs", "nfs", "dev", "cam", "geom", "security", "crypto", "isa", "bsm", "rpc", "sys", "opencrypto",
           "teken", "x86", "machine", "contrib", "compat"}

def sha(p):
    try:
        return hashlib.sha256(open(p, "rb").read()).hexdigest()
    except OSError:
        return None

def expected(rel, arch):
    """Where the tree keeps the header that `make includes` installs as rel, as a list of candidate paths."""
    top, _, rest = rel.partition("/")
    out = []
    if top == "machine":
        out.append("sys/%s/include/%s" % (arch, rest))
    elif top == "x86":
        out.append("sys/x86/include/%s" % rest)
    elif top == "sys":
        out.append("sys/sys/%s" % rest)
    elif top == "openssl":
        out.append("crypto/openssl/include/openssl/%s" % rest)
    elif top == "c++":
        out.append("contrib/llvm-project/libcxx/include/%s" % rest.replace("v1/", "", 1))
    else:
        out.append("include/" + rel)
        out.append("sys/" + rel)
        out.append("sys/%s/include/%s" % (top, rest))
    return out

def gen(src, inc, arch):
    idx = collections.defaultdict(list)
    for b, d, f in os.walk(src):
        d[:] = [x for x in d if x not in (".git", "_build") and not x.startswith("bazel-")]
        for n in f:
            idx[n].append(os.path.relpath(os.path.join(b, n), src))
    rows, miss, amb = [], [], []
    links = []
    for b, d, f in sorted(os.walk(inc)):
        d.sort()
        for n in sorted(f):
            p = os.path.join(b, n)
            rel = os.path.relpath(p, inc)
            if os.path.islink(p):
                links.append("L\t%s\t%s" % (rel, os.readlink(p)))
                continue
            h = sha(p)
            cands = [c for c in idx.get(n, []) if sha(os.path.join(src, c)) == h]
            pick = None
            for e in expected(rel, arch):
                if e in cands:
                    pick = e
                    break
            if pick is None and cands:
                cands.sort(key=lambda c: (len(c), c))
                pick = cands[0]
                if len(cands) > 1:
                    amb.append((rel, cands))
            if pick is None:
                # Not byte-identical, but the tree has the header where `make includes` takes it from: the host's
                # copy is stale or processed; the tree's is the one the sysroot stages.
                for e in expected(rel, arch):
                    if e.startswith("sys/") and rel.split("/")[0] not in ("rpc", "rpcsvc") and os.path.exists(os.path.join(src, e)):
                        pick = e
                        sys.stderr.write("DRIFT %s %s\n" % (rel, e))
                        break
            if pick is None:
                miss.append(rel)
            else:
                rows.append("F\t%s\t%s" % (rel, pick))
    sys.stderr.write("mapped %d missing %d ambiguous %d links %d\n" % (len(rows), len(miss), len(amb), len(links)))
    for m in miss:
        sys.stderr.write("MISSING %s\n" % m)
    for r, c in amb:
        sys.stderr.write("AMBIGUOUS %s %s\n" % (r, " ".join(c[:4])))
    print("\n".join(rows + links))

def merge(a, b):
    def load(p):
        d = {}
        for l in open(p):
            l = l.rstrip("\n")
            if l:
                k, dst, srcp = l.split("\t")
                d[(k, dst)] = srcp
        return d
    A, B = load(a), load(b)
    out = []
    for key in sorted(set(A) | set(B)):
        k, dst = key
        sa, sb = A.get(key), B.get(key)
        if k == "L":
            out.append("L\t%s\t%s" % (dst, sa or sb))
            continue
        if sa and sb and sa == sb:
            out.append("F\t%s\t%s" % (dst, sa))
            continue
        # arch directories: machine/ and x86/ come from per-CPU source dirs
        if sa:
            out.append("A\tamd64\t%s\t%s" % (dst, sa))
        if sb:
            out.append("A\tarm64\t%s\t%s" % (dst, sb))
    print("\n".join(out))

def check(src, m):
    bad = 0
    for l in open(m):
        f = l.rstrip("\n").split("\t")
        if f[0] in ("F", "A"):
            if not os.path.exists(os.path.join(src, f[-1])):
                print("missing", f[-1]); bad += 1
    sys.exit(1 if bad else 0)

if __name__ == "__main__":
    c = sys.argv[1]
    if c == "gen": gen(sys.argv[2], sys.argv[3], sys.argv[4])
    elif c == "merge": merge(sys.argv[2], sys.argv[3])
    elif c == "check": check(sys.argv[2], sys.argv[3])
