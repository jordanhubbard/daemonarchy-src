"""The native stage-1 compiler: clang and lld built from this tree, laid out as a tool directory the C toolchain runs.

native_cc_tools(name, clang, lld, libs) makes the files
  <name>/bin/clang  <name>/bin/ld.lld  <name>/lib/<shared libraries>
toolchain/native_cc.sh runs bin/clang with LD_LIBRARY_PATH pointing at lib/ and the linker pinned to bin/ld.lld. With
--//sysroot:native_cc the toolchain's compiler and linker are that script, so the compiler and linker binaries (and every
library they load from the tree) are inputs of each compile and link action and part of the tree digest.

The tools themselves are built by the bootstrap stage: the transition below turns native_cc off for them (the same way
overlay.bzl and libs.bzl break their cycles), so clang is compiled by the host compiler and everything else by clang.
"""

def _boot_impl(settings, attr):
    # The default configuration: the same graph as a build without native_cc, whatever stage asked for the tools.
    return {"//sysroot:native_cc": False, "//sysroot:gen_headers": True, "//sysroot:link_sysroot": True}

_boot = transition(
    implementation = _boot_impl,
    inputs = [],
    outputs = ["//sysroot:native_cc", "//sysroot:gen_headers", "//sysroot:link_sysroot"],
)


def _impl(ctx):
    clang = ctx.actions.declare_file(ctx.label.name + "/bin/clang")
    lld = ctx.actions.declare_file(ctx.label.name + "/bin/ld.lld")
    srcs_clang = ctx.attr.clang[0][DefaultInfo].files.to_list()[0]
    srcs_lld = ctx.attr.lld[0][DefaultInfo].files.to_list()[0]
    # Copies, not symlinks: clang looks for ld.lld next to its real path.
    ctx.actions.run_shell(
        outputs = [clang],
        inputs = [srcs_clang],
        command = "cp '%s' '%s'" % (srcs_clang.path, clang.path),
        mnemonic = "NativeCcTool",
    )
    ctx.actions.run_shell(
        outputs = [lld],
        inputs = [srcs_lld],
        command = "cp '%s' '%s'" % (srcs_lld.path, lld.path),
        mnemonic = "NativeCcTool",
    )
    outs = [clang, lld]
    for t in ctx.attr.libs:
        t = t[0] if type(t) == "list" else t
        for f in t[DefaultInfo].files.to_list():
            o = ctx.actions.declare_file("%s/lib/%s" % (ctx.label.name, f.basename))
            ctx.actions.symlink(output = o, target_file = f)
            outs.append(o)
    return [DefaultInfo(files = depset(outs))]

native_cc_tools = rule(
    implementation = _impl,
    attrs = {
        "clang": attr.label(allow_single_file = True, cfg = _boot),
        "lld": attr.label(allow_single_file = True, cfg = _boot),
        "libs": attr.label_list(allow_files = True, cfg = _boot),
    },
)
