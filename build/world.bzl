"""The world as one Bazel target, laid out like /usr/obj (BAZEL-001).

obj_stage(name = "world", members = [...], machine = "amd64.amd64") builds every member and collects its outputs in a
tree artifact shaped like the FreeBSD object tree:

    <name>/usr/src/<machine>/<package of the member>/<file>

so bin/ls's program is <name>/usr/src/amd64.amd64/bin/ls/ls, where `make buildworld` puts it under /usr/obj. The package
of the member's label is the src directory it comes from, and the file is what its rule produces (the program, or a
versioned shared object), so a native rule needs nothing extra to appear here: its label goes in WORLD_MEMBERS.
Copying the tree onto /usr/obj is a plain recursive copy of `bazel-bin/<name>`.
"""

def _obj_stage_impl(ctx):
    out = ctx.actions.declare_directory(ctx.label.name)
    rows = []
    inputs = []
    used = {}
    for member in ctx.attr.members:
        for f in member[DefaultInfo].files.to_list():
            inputs.append(f)
            dst = "%s/usr/src/%s/%s/%s" % (out.path, ctx.attr.machine, member.label.package, f.basename)
            if dst in used:
                # Two members of one package produce a file of the same name (test variants): keep both, the later one under its target name.
                dst = "%s/usr/src/%s/%s/%s.%s" % (out.path, ctx.attr.machine, member.label.package, member.label.name, f.basename)
            used[dst] = True
            rows.append("%s\t%s" % (f.path, dst))
    manifest = ctx.actions.declare_file(ctx.label.name + ".manifest")
    ctx.actions.write(manifest, "\n".join(rows) + "\n")
    ctx.actions.run_shell(
        inputs = inputs + [manifest],
        outputs = [out],
        command = """set -e
mkdir -p "$1"
while IFS="$(printf '\\t')" read -r src dst; do
  mkdir -p "$(dirname "$dst")"
  cp -p "$src" "$dst"
done < "$2"
""",
        arguments = [out.path, manifest.path],
        mnemonic = "ObjStage",
        progress_message = "Staging %d outputs as an object tree" % len(rows),
    )
    return [DefaultInfo(files = depset([out]))]

obj_stage = rule(
    implementation = _obj_stage_impl,
    attrs = {
        "members": attr.label_list(doc = "Targets whose outputs go into the object tree."),
        "machine": attr.string(mandatory = True, doc = "MACHINE.MACHINE_ARCH directory, e.g. amd64.amd64."),
    },
    doc = "Collects the outputs of native rules in a tree laid out like /usr/obj.",
)
