"""The generated half of the sysroot: headers `make includes` installs that are made by build steps, not copied.

sysroot_overlay(name, hdrs = {label: "installed/path other/path"}) lays the files out like /usr/include in one tree
artifact. The toolchain puts it after the staged headers (-isystem). The generators (rpcgen, compile_et, ...) are
themselves compiled by this toolchain, so the overlay's dependencies are built with --//sysroot:gen_headers=False: a
toolchain that has the staged headers and no overlay, and (--//sysroot:link_sysroot=False) links against the host
rather than the staged libraries, which are themselves compiled with the overlay. That is the bootstrap stage; it breaks
the cycles (compile -> overlay -> generator -> compile, link -> libc -> compile -> overlay) and costs one extra build of
those few tools.
"""

def _stage_impl(settings, attr):
    return {"//sysroot:gen_headers": False, "//sysroot:link_sysroot": False}

_stage = transition(
    implementation = _stage_impl,
    inputs = [],
    outputs = ["//sysroot:gen_headers", "//sysroot:link_sysroot"],
)

def _impl(ctx):
    out = ctx.actions.declare_directory(ctx.label.name)
    inputs = []
    cmds = []
    for t, dests in ctx.attr.hdrs.items():
        fs = t[DefaultInfo].files.to_list()
        if len(fs) != 1:
            fail("%s: %s is not one file" % (ctx.label, t.label))
        inputs.append(fs[0])
        for dest in dests.split(" "):
            cmds.append("mkdir -p '%s/%s' && cp '%s' '%s/%s'" % (out.path, dest.rpartition("/")[0] or ".", fs[0].path, out.path, dest))
    ctx.actions.run_shell(
        outputs = [out],
        inputs = inputs,
        command = "set -e; mkdir -p '%s'; %s" % (out.path, "; ".join(cmds)),
        mnemonic = "SysrootOverlay",
    )
    return [DefaultInfo(files = depset([out]))]

sysroot_overlay = rule(
    implementation = _impl,
    attrs = {
        # generated file -> the installed paths (space separated) it is copied to
        "hdrs": attr.label_keyed_string_dict(allow_files = True, cfg = _stage),
    },
)
