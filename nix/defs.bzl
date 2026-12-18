"""Bazel emits Nix packages: stage Bazel-built files and a default.nix that installs them."""

def _nix_package_impl(ctx):
    d = ctx.label.name
    outs = []
    names = []
    for f in ctx.files.bins:
        o = ctx.actions.declare_file(d + "/" + f.basename)
        ctx.actions.run_shell(inputs = [f], outputs = [o], command = "cp $1 $2", arguments = [f.path, o.path])
        outs.append(o)
        names.append(f.basename)
    nix = ctx.actions.declare_file(d + "/default.nix")
    ctx.actions.expand_template(
        template = ctx.file._template,
        output = nix,
        substitutions = {
            "@PNAME@": ctx.attr.pname,
            "@VERSION@": ctx.attr.version,
            "@SYSTEM@": ctx.attr.system,
            "@BINS@": " ".join(names),
            "@COPIES@": " ".join(["cp ${./" + n + "} $out/bin/" + n + "; chmod 755 $out/bin/" + n + ";" for n in names]),
        },
    )
    return [DefaultInfo(files = depset(outs + [nix]))]

nix_package = rule(
    implementation = _nix_package_impl,
    attrs = {
        "bins": attr.label_list(allow_files = True, doc = "Built executables to install into $out/bin."),
        "pname": attr.string(mandatory = True),
        "version": attr.string(default = "0"),
        "system": attr.string(default = "x86_64-freebsd", doc = "Nix system: x86_64-freebsd or aarch64-freebsd."),
        "_template": attr.label(default = "//nix:default.nix.tpl", allow_single_file = True),
    },
)
