"""Native Bazel rules for the FreeBSD kernel (Daemonarchy 1.7, BAZEL-001, sys/).

See sys/conf/README.bazel.md.  Three rules, chained:

  kernel_gen   config(8) plus the generators of kern.post.mk: the kernel build directory without objects
               (opt_*.h, vnode_if.[ch], *_if.[ch], assym.inc, ...), one tree artifact.
  kernel_objs  one compile action per object of the plan that sys/conf/kplan.py wrote from config(8)'s
               own Makefile (kplan_<arch>.bzl).
  kernel_link  the final ld(1) of kernel.full, kernel.debug and kernel, as make's ${FULLKERNEL} rules do.

The kernel sources are read straight from the workspace's sys/ directory through the execution root.  That is
what makes one action per object possible (sys/ holds dozens of sub-packages, so the files cannot be listed as
labels); the actions therefore run without the sandbox (`no-sandbox`) and depend on the digest of the sources
(@ksys_stamp, //sys/conf:ksrc.bzl), so any change under sys/ outside sys/modules rebuilds the objects.
"""

load(":kplan_amd64.bzl", "KPLAN_AMD64")
load(":kplan_arm64.bzl", "KPLAN_ARM64")

_PLANS = {"amd64": KPLAN_AMD64, "arm64": KPLAN_ARM64}
_NOSB = {"no-sandbox": "1", "local": "1"}
_PATH = "/usr/bin:/bin:/usr/sbin:/sbin"
_LD_EMULATION = {"amd64": "elf_x86_64_fbsd", "arm64": "aarch64elf"}

def _sub(s, gen):
    return s.replace("$S", "sys").replace("$GEN", gen.path)

def _rsp(ctx, name, flags, gen):
    f = ctx.actions.declare_file("%s_rsp/%s" % (ctx.label.name, name))
    ctx.actions.write(f, "\n".join([_sub(x, gen) for x in flags]) + "\n")
    return f

def _plan(ctx):
    return _PLANS[ctx.attr.arch]

def _kernel_gen_impl(ctx):
    plan = _plan(ctx)
    gen = ctx.actions.declare_directory(ctx.label.name)
    rsp = ctx.actions.declare_file(ctx.label.name + ".cflags.rsp")
    ctx.actions.write(rsp, "\n".join([_sub(x, gen) for x in plan["base_cflags"]]) + "\n")
    mfiles = ctx.actions.declare_file(ctx.label.name + ".mfiles")
    ctx.actions.write(mfiles, "\n".join(plan["mfiles"]) + "\n")
    ctx.actions.run_shell(
        outputs = [gen],
        inputs = [rsp, mfiles, ctx.file._stamp, ctx.file._kgen, ctx.file._kvers],
        tools = [ctx.executable._config, ctx.executable._rpcgen, ctx.executable._file2c],
        command = "mkdir -p %s && sh %s" % (gen.path, ctx.file._kgen.path),
        env = {
            "PATH": _PATH,
            "S": "sys",
            "G": gen.path,
            "CONFIG": ctx.executable._config.path,
            "RPCGEN": ctx.executable._rpcgen.path,
            "FILE2C": ctx.executable._file2c.path,
            "CFRSP": rsp.path,
            "MFILES": mfiles.path,
            "MACHINE": plan["machine"],
            "MACHINE_ARCH": plan["machine_arch"],
            "IDENT": plan["ident"],
        },
        execution_requirements = _NOSB,
        mnemonic = "KernelGen",
        progress_message = "Generating the %s/%s kernel build directory" % (plan["machine"], plan["ident"]),
    )
    return [DefaultInfo(files = depset([gen]))]

kernel_gen = rule(
    implementation = _kernel_gen_impl,
    attrs = {
        "arch": attr.string(mandatory = True, values = ["amd64", "arm64"]),
        "_stamp": attr.label(default = "@ksys_stamp//:stamp", allow_single_file = True),
        "_kgen": attr.label(default = "//sys/conf:kgen.sh", allow_single_file = True),
        "_kvers": attr.label(default = "//sys/conf:kvers.sh", allow_single_file = True),
        "_config": attr.label(default = "//usr.sbin/config:config", executable = True, cfg = "exec"),
        "_rpcgen": attr.label(default = "//usr.bin/rpcgen:rpcgen", executable = True, cfg = "exec"),
        "_file2c": attr.label(default = "//usr.bin/file2c:file2c", executable = True, cfg = "exec"),
    },
)

def kernel_build(name, arch, tags = []):
    """The kernel build directory <name>_gen (stage 1: objects and link follow)."""
    vis = ["//visibility:public"]
    kernel_gen(name = name + "_gen", arch = arch, visibility = vis, tags = tags)

def kplan_check(name, arch, ident = "GENERIC"):
    """Fails when kplan_<arch>.bzl is not what kplan.py makes from config(8)'s output (reads sys/ unsandboxed)."""
    native.genrule(
        name = name,
        srcs = ["//sys/conf:kplan_%s.bzl" % arch, "//sys/conf:kplan.py", "@ksys_stamp//:stamp"],
        outs = [name + ".ok"],
        tools = ["//usr.sbin/config:config", "//sys/conf:kplan_check.sh"],
        cmd = "sh $(location //sys/conf:kplan_check.sh) $(location //usr.sbin/config:config) %s %s $(location //sys/conf:kplan_%s.bzl) $@" % (arch, ident, arch),
        tags = ["no-sandbox", "local"],
        visibility = ["//visibility:public"],
    )
