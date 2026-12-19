#!/usr/bin/env python3
"""Coverage of native Bazel rules over the src tree (BAZEL-001): for each top-level directory, the Makefile directories
that build something (PROG, LIB, SHLIB_NAME, KMOD, SCRIPTS, FILES or MAN) and how many of them have a BUILD.bazel.

    python3 build/world-coverage.py [SRCROOT]
"""
import os,re,sys,json,collections
src=sys.argv[1] if len(sys.argv)>1 else "."; bz=src
have=set()
for b,d,f in os.walk(bz):
    d[:]=[x for x in d if not x.startswith("bazel-") and x!=".git"]
    if "BUILD.bazel" in f: have.add(os.path.relpath(b,bz))
rows=[]
pat={"prog":re.compile(r"^\s*PROG(_CXX)?\s*\??=",re.M),"lib":re.compile(r"^\s*(LIB|SHLIB_NAME)\s*\??=",re.M),
     "subdir":re.compile(r"^\s*SUBDIR(\.[^\s=+]*)?\s*[+?:]?=",re.M),"scripts":re.compile(r"^\s*SCRIPTS(\w*)\s*[+?:]?=",re.M),
     "kmod":re.compile(r"^\s*KMOD\s*\??=",re.M),"files":re.compile(r"^\s*(FILES|MAN)\w*\s*[+?:]?=",re.M)}
skip={".git","_build","sys","contrib","crypto","bazel-bin","bazel-out","bazel-testlogs","bazel-srcb"}
for b,d,f in os.walk(src):
    top=os.path.relpath(b,src).split("/")[0]
    d[:]=sorted(x for x in d if x not in (".git","_build") and not x.startswith("bazel-"))
    if "Makefile" not in f: continue
    rel=os.path.relpath(b,src)
    try: t=open(b+"/Makefile",errors="replace").read()
    except: continue
    kinds=[k for k,p in pat.items() if p.search(t)]
    rows.append((rel,kinds))
c=collections.Counter(); done=collections.Counter()
for rel,k in rows:
    top=rel.split("/")[0]
    leaf=("prog" in k or "lib" in k or "kmod" in k or "scripts" in k or "files" in k) 
    key=(top, "leaf" if leaf else "subdir-only")
    c[key]+=1
    if leaf and rel in have: done[key]+=1
print("makefile dirs",len(rows),"with BUILD.bazel in srcb (all)",len(have))
tops=sorted({t for t,_ in c})
for t in tops:
    print("%-12s leaf %5d (bazel %4d)  subdir-only %4d"%(t,c[(t,"leaf")],done[(t,"leaf")],c[(t,"subdir-only")]))
tot=sum(v for (t,k),v in c.items() if k=="leaf"); print("total leaf",tot,"done",sum(done.values()))

