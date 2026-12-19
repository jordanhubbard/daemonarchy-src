"""The hermetic sysroot (daemonarchy 1.7, ag-hs): the base-system headers staged from this source tree, not from the host.

`make includes` installs headers from include/, sys/sys, sys/<arch>/include and the libraries into /usr/include. This
repository does the same with symlinks into the workspace, following sysroot/manifest.txt, so C compile actions see
`<sys/param.h>` from sys/sys/param.h and never from the host's /usr/include. Per CPU it provides

    <arch>/include/...     the headers; machine/ is sys/<arch>/include, x86/ is sys/x86/include (amd64 only)
    compiler/include/*.h   the compiler's own headers (stddef.h, intrin.h and friends), searched before the base headers
    <arch>.digest          sha256 of every staged file's (path, content)
    compiler.id            version string, target and binary sha256 of the compiler; the compiler is still the host's
    <arch>.fingerprint     sha256 over <arch>.digest and compiler.id, the single ABI input of a shared build cache

osreldate.h is the only generated header here: include/mk-osreldate.sh's output, computed in Starlark from
sys/sys/param.h and COPYRIGHT so that no date or host tool enters it.
"""

_ARCHES = ["amd64", "arm64"]

def _osreldate(rctx, ws):
    param = rctx.read(ws.get_child("sys", "sys", "param.h"))
    reldate = None
    for l in param.splitlines():
        t = [x for x in l.replace("\t", " ").split(" ") if x]
        if len(t) >= 3 and t[0] == "#define" and t[1] == "__FreeBSD_version":
            reldate = t[2]
            break
    if not reldate:
        fail("no __FreeBSD_version in sys/sys/param.h")
    year = None
    for l in rctx.read(ws.get_child("COPYRIGHT")).splitlines():
        if l.startswith("Copyright ") and "The FreeBSD Project" in l:
            year = l.split("1992-")[1].split(" ")[0]
    tmpl = rctx.read(ws.get_child("share", "examples", "etc", "bsd-style-copyright")).splitlines()
    out = []
    for l in tmpl:
        if "[id for your version control system, if any]" in l:
            continue
        l = l.replace("[year]", "1992-" + year)
        l = l.replace("[your name here]. ", "The FreeBSD Project.").replace("[your name here] ", "The FreeBSD Project.")
        l = l.replace("[your name]", "The FreeBSD Project.")
        out.append(l)
    return "\n".join(out) + "\n#ifdef _KERNEL\n" + \
           '#error "<osreldate.h> cannot be used in the kernel, use <sys/param.h>"\n' + \
           "#else\n#undef __FreeBSD_version\n#define __FreeBSD_version " + reldate + "\n#endif\n"

def _impl(rctx):
    ws = rctx.path(Label("//:MODULE.bazel")).dirname
    manifest = rctx.read(Label("//sysroot:manifest.txt"))
    staged = {a: {} for a in _ARCHES}
    links = []
    for line in manifest.splitlines():
        f = line.split("\t")
        if f[0] == "F":
            for a in _ARCHES:
                staged[a][f[1]] = f[2]
        elif f[0] == "A":
            staged[f[1]][f[2]] = f[3]
        elif f[0] == "L":
            links.append((f[1], f[2]))
    osrel = _osreldate(rctx, ws)
    for a in _ARCHES:
        for dst, src in staged[a].items():
            rctx.symlink(ws.get_child(src), "%s/include/%s" % (a, dst))

        # Installed symlinks (stdint.h -> sys/stdint.h): link to the same tree file as their target.
        for dst, tgt in links:
            t = tgt
            if "/" in dst:
                t = dst.rsplit("/", 1)[0] + "/" + tgt
            if t in staged[a]:
                rctx.symlink(ws.get_child(staged[a][t]), "%s/include/%s" % (a, dst))
        rctx.file("%s/include/osreldate.h" % a, osrel)
        rctx.file("%s/ROOT" % a, "")

    # Tree files the generators of the overlay read that their own packages do not export: tree/<path>.
    for e in rctx.attr.extras:
        rctx.symlink(ws.get_child(e), "tree/" + e)

    cc = rctx.attr.cc
    ver = rctx.execute([cc, "--version"])
    res = rctx.execute([cc, "-print-resource-dir"])
    real = rctx.execute(["/bin/realpath", cc])
    if ver.return_code or res.return_code or real.return_code:
        fail("cannot identify the compiler %s: %s" % (cc, ver.stderr + res.stderr + real.stderr))
    resdir = res.stdout.strip()
    binhash = rctx.execute(["/sbin/sha256", "-q", real.stdout.strip()])
    ls = rctx.execute(["/bin/sh", "-c", "ls '%s/include' | grep '\\.h$'" % resdir])
    hdrhash = rctx.execute(["/bin/sh", "-c", "cd '%s/include' && ls | grep '\\.h$' | LC_ALL=C sort | xargs /sbin/sha256 -r | /sbin/sha256 -q" % resdir])

    # The compiler's own headers, linked so that they are declared inputs of every compile action.
    for n in ls.stdout.splitlines():
        rctx.symlink(resdir + "/include/" + n, "compiler/include/" + n)
    rctx.file("compiler/ROOT", "")
    rctx.file("compiler.id", "%s\nbinary-sha256 %s\nresource-headers-sha256 %s\n" % (ver.stdout.strip(), binhash.stdout.strip(), hdrhash.stdout.strip()))

    for a in _ARCHES:
        d = rctx.execute(["/bin/sh", "-c", "cd '%s' && find -L include -type f | LC_ALL=C sort | xargs /sbin/sha256 -r | /sbin/sha256 -q" % rctx.path(a)])
        if d.return_code != 0:
            fail("cannot digest the sysroot: " + d.stderr)
        rctx.file(a + ".digest", d.stdout)
        fp = rctx.execute(["/bin/sh", "-c", "cat '%s' '%s' | /sbin/sha256 -q" % (rctx.path(a + ".digest"), rctx.path("compiler.id"))])
        rctx.file(a + ".fingerprint", fp.stdout)
    rctx.file("BUILD.bazel", """package(default_visibility = ["//visibility:public"])
exports_files(glob(["tree/**"]) + ["compiler.id", "amd64.digest", "arm64.digest", "amd64.fingerprint", "arm64.fingerprint", "amd64/ROOT", "arm64/ROOT", "compiler/ROOT"])
filegroup(name = "include_amd64", srcs = glob(["amd64/include/**"]) + ["amd64/ROOT"])
filegroup(name = "include_arm64", srcs = glob(["arm64/include/**"]) + ["arm64/ROOT"])
filegroup(name = "compiler_include", srcs = glob(["compiler/include/*.h"]) + ["compiler/ROOT"])
""")
    rctx.file("REPO.bazel", "")

freebsd_sysroot = repository_rule(
    implementation = _impl,
    attrs = {
        "cc": attr.string(default = "/usr/bin/cc"),
        "extras": attr.string_list(),
    },
    local = True,
)
