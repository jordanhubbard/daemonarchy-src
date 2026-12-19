"""libpam.a the way lib/libpam/static_libpam/Makefile builds it (NO_PIC, a static archive only).

The Makefile builds a static version of every module (modules.inc) and of openpam_static.c, then
  ${CC} -nostdlib ${LDFLAGS} -o openpam_static_modules.o -r -Wl,--whole-archive openpam_static.o <lib*.a of the modules>
links them into one relocatable object (none of the modules exports a symbol; each stores a pointer to its service
functions in a linker set that openpam_static.c walks), and that object, STATICOBJS, is added to the libpam objects in libpam.a.
libpam_objs are the objects of libpam.a (members renamed to <source>.o as bsd.lib.mk names them), merge are the
archives of the relocatable link, in the order the Makefile gives them.
"""

load("@rules_cc//cc:defs.bzl", "CcInfo")

def _own_archive(dep):
    for li in dep[CcInfo].linking_context.linker_inputs.to_list():
        if li.owner == dep.label:
            for l in li.libraries:
                return l.static_library or l.pic_static_library
    fail("no static library for " + str(dep.label))

def _impl(ctx):
    objs = _own_archive(ctx.attr.libpam_objs)
    merge = [_own_archive(d) for d in ctx.attr.merge]
    out = ctx.actions.declare_file(ctx.attr.out)
    ctx.actions.run_shell(
        inputs = [objs] + merge,
        outputs = [out],
        command = "\n".join([
            "set -e",
            "T=$(mktemp -d)",
            "trap 'rm -rf $T' EXIT",
            "/usr/bin/cc -nostdlib -o $T/openpam_static_modules.o -r -Wl,--whole-archive " + " ".join([m.path for m in merge]),
            "O=$PWD/" + objs.path,
            "(cd $T && /usr/bin/ar x $O && for f in *.pic.o; do [ -e \"$f\" ] && mv $f ${f%.pic.o}.o; done; ls *.o | grep -v '^openpam_static_modules.o$' | sort > members.txt)",
            "rm -f " + out.path,
            "(cd $T && /usr/bin/ar cr $OLDPWD/" + out.path + " $(cat members.txt) openpam_static_modules.o)",
            "/usr/bin/ranlib " + out.path,
        ]),
        mnemonic = "StaticLibpam",
        progress_message = "Archiving " + ctx.attr.out,
    )
    return [DefaultInfo(files = depset([out]))]

static_libpam = rule(
    implementation = _impl,
    attrs = {
        "libpam_objs": attr.label(providers = [CcInfo], mandatory = True),
        "merge": attr.label_list(providers = [CcInfo], mandatory = True),
        "out": attr.string(default = "libpam.a"),
    },
)
