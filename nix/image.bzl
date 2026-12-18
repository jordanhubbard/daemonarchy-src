"""Assemble an unsigned filesystem image from Bazel outputs (RELENG-170, step 4 of the plan).

Every build output is unsigned. The manifest lists the SHA-256 of each file and of the image, so a later,
separate signing step has something exact to sign. No keys are involved here.
"""

def _fs_image_impl(ctx):
    img = ctx.actions.declare_file(ctx.label.name + ".img")
    man = ctx.actions.declare_file(ctx.label.name + ".manifest")
    stage = ctx.label.name + "_root"
    cmds = ["set -e", "S=$(mktemp -d)"]
    inputs = []
    for dest, label in ctx.attr.files.items():
        f = label[DefaultInfo].files.to_list()[0]
        inputs.append(f)
        cmds.append("mkdir -p $S/%s && cp %s $S/%s && chmod %s $S/%s" % (dest.rpartition("/")[0] or ".", f.path, dest, ctx.attr.mode, dest))
    cmds.append("(cd $S && find . -type f | sort | xargs /sbin/sha256 -r) > " + man.path)
    cmds.append("find $S -exec env TZ=UTC touch -h -t 197001010000 {} +; /usr/sbin/makefs -T 0 -t ffs -s %s -o version=2 %s $S >/dev/null" % (ctx.attr.fs_size, img.path))
    cmds.append("echo \"$(/sbin/sha256 -q %s)  image\" >> %s" % (img.path, man.path))
    cmds.append("rm -rf $S")
    ctx.actions.run_shell(inputs = inputs, outputs = [img, man], command = "\n".join(cmds), mnemonic = "FsImage")
    return [DefaultInfo(files = depset([img, man]))]

fs_image = rule(
    implementation = _fs_image_impl,
    attrs = {
        "files": attr.string_keyed_label_dict(allow_files = True, doc = "Destination path -> file label."),
        "fs_size": attr.string(default = "4m"),
        "mode": attr.string(default = "755"),
    },
)
