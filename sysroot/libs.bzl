"""The link half of the sysroot: startup objects and the base libraries, built natively and laid out like /usr/lib and /lib.

sysroot_libs(name, files = {label: "dest dest"}, texts = {dest: contents}, links = {dest: target}) makes a tree
artifact usable as `--sysroot=<tree>`: clang then finds crt1.o, Scrt1.o, crti.o, libc.so, libm.so and friends in
<tree>/usr/lib and <tree>/lib, and lld resolves the absolute paths inside the libc.so linker script
(GROUP ( /lib/libc.so.7 ... )) against the sysroot too. The host's /usr/lib and /lib are not consulted.

The libraries are linked by this toolchain, so the tree's dependencies are built with --//sysroot:link_sysroot=False,
a toolchain that links against the host (the bootstrap stage; overlay.bzl does the same for headers). libc.so.7 and
its siblings from that stage are the ones every program then links against.
"""

def _stage_impl(settings, attr):
    return {"//sysroot:link_sysroot": False}

_stage = transition(
    implementation = _stage_impl,
    inputs = [],
    outputs = ["//sysroot:link_sysroot"],
)

def _impl(ctx):
    out = ctx.actions.declare_directory(ctx.label.name)
    inputs = []
    cmds = ["set -e", "mkdir -p '%s/usr/lib' '%s/lib'" % (out.path, out.path)]
    for t, dests in ctx.attr.files.items():
        fs = t[DefaultInfo].files.to_list()
        if len(fs) != 1:
            fail("%s: %s is not one file" % (ctx.label, t.label))
        inputs.append(fs[0])
        for dest in dests.split(" "):
            cmds.append("cp '%s' '%s/%s'" % (fs[0].path, out.path, dest))
    for dest, text in ctx.attr.texts.items():
        cmds.append("printf '%%s\\n' '%s' > '%s/%s'" % (text, out.path, dest))
    for dest, target in ctx.attr.links.items():
        cmds.append("ln -s '%s' '%s/%s'" % (target, out.path, dest))
    ctx.actions.run_shell(
        outputs = [out],
        inputs = inputs,
        command = "; ".join(cmds),
        mnemonic = "SysrootLibs",
    )
    return [DefaultInfo(files = depset([out]))]

sysroot_libs = rule(
    implementation = _impl,
    attrs = {
        "files": attr.label_keyed_string_dict(allow_files = True, cfg = _stage),
        "texts": attr.string_dict(),
        "links": attr.string_dict(),
    },
)
