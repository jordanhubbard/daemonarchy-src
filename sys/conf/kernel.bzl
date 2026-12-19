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

def _kernel_objs_impl(ctx):
    plan = _plan(ctx)
    gen = ctx.attr.gen[DefaultInfo].files.to_list()[0]
    rsps = [_rsp(ctx, "fs%d.rsp" % i, fs, gen) for i, fs in enumerate(plan["flagsets"])]
    force_c = ctx.actions.declare_file(ctx.label.name + "_force-dynamic-hack.c")
    ctx.actions.write(force_c, "")
    base_rsp = _rsp(ctx, "base.rsp", plan["base_cflags"], gen)
    outs = []
    noctf = {x: True for x in plan["noctf"]}
    entries = list(plan["pre_objs"]) + list(plan["objs"]) + list(plan["post_objs"]) + [plan["vers_obj"]]
    for (obj, src, kind, fs) in entries:
        if kind == "special":
            continue  # made by kernel_gen (the vdso and firmware wrappers)
        o = ctx.actions.declare_file("%s/%s" % (ctx.label.name, obj))
        outs.append(o)
        if kind == "m":
            s = "%s/%s.c" % (gen.path, src.split("/")[-1][:-2])
        elif src.startswith("$GEN/"):
            s = gen.path + src[4:]
        else:
            s = "sys/" + src
        if obj in noctf:
            ctx.actions.run(
                executable = "/usr/bin/cc",
                arguments = ["@" + rsps[fs].path, "-o", o.path, s],
                inputs = [rsps[fs], gen, ctx.file._stamp],
                outputs = [o],
                env = {"PATH": _PATH},
                execution_requirements = _NOSB,
                mnemonic = "KernelCc",
                progress_message = "Compiling kernel object %s" % obj,
            )
        else:
            # NORMAL_CTFCONVERT: ${CTFCONVERT} ${CTFFLAGS} ${.TARGET} with CTFFLAGS=-L VERSION -g.
            ctx.actions.run_shell(
                command = "/usr/bin/cc \"$@\" && VERSION=$(cat \"$GEN/ctf.version\") \"$CTFCONVERT\" -L VERSION -g \"$OBJ\"",
                arguments = ["@" + rsps[fs].path, "-o", o.path, s],
                inputs = [rsps[fs], gen, ctx.file._stamp],
                outputs = [o],
                tools = [ctx.executable._ctfconvert],
                env = {"PATH": _PATH, "CTFCONVERT": ctx.executable._ctfconvert.path, "OBJ": o.path, "GEN": gen.path},
                execution_requirements = _NOSB,
                mnemonic = "KernelCc",
                progress_message = "Compiling kernel object %s" % obj,
            )
    # force-dynamic-hack.pico: an empty shared object that makes ld(1) keep the dynamic section.
    hack = ctx.actions.declare_file("%s/force-dynamic-hack.pico" % ctx.label.name)
    outs.append(hack)
    ctx.actions.run(
        executable = "/usr/bin/cc",
        arguments = ["-shared", "@" + base_rsp.path, "-nostdlib", force_c.path, "-o", hack.path],
        inputs = [base_rsp, force_c, gen],
        outputs = [hack],
        env = {"PATH": _PATH},
        execution_requirements = _NOSB,
        mnemonic = "KernelCc",
        progress_message = "Linking force-dynamic-hack.pico",
    )
    return [DefaultInfo(files = depset(outs))]

kernel_objs = rule(
    implementation = _kernel_objs_impl,
    attrs = {
        "arch": attr.string(mandatory = True, values = ["amd64", "arm64"]),
        "gen": attr.label(mandatory = True),
        "_stamp": attr.label(default = "@ksys_stamp//:stamp", allow_single_file = True),
        "_ctfconvert": attr.label(default = "//cddl/usr.bin/ctfconvert:ctfconvert", executable = True, cfg = "exec"),
    },
)

def _kernel_link_impl(ctx):
    plan = _plan(ctx)
    gen = ctx.attr.gen[DefaultInfo].files.to_list()[0]
    objs = {f.basename: f for f in ctx.attr.objs[DefaultInfo].files.to_list()}
    order = []
    for (obj, _, kind, _) in list(plan["pre_objs"]) + list(plan["objs"]) + list(plan["post_objs"]):
        order.append(gen.path + "/" + obj if kind == "special" else objs[obj].path)
    order.append(objs["force-dynamic-hack.pico"].path)
    order.append(objs["vers.o"].path)
    out = ctx.actions.declare_directory(ctx.label.name)
    rsp = ctx.actions.declare_file(ctx.label.name + ".link.rsp")
    ctx.actions.write(rsp, "\n".join(order) + "\n")
    machine = plan["machine"]
    ld = ["/usr/bin/ld", "-m", _LD_EMULATION[machine], "-Bdynamic", "-L", "sys/conf",
          "-T", "sys/conf/ldscript." + machine, "--build-id=sha1"]
    if machine == "amd64":
        ld += ["-z", "max-page-size=2097152", "-z", "notext", "-z", "ifunc-noplt"]
    else:
        # bsd.cpu.mk: MACHINE_CPU defaults to cortexa53, so LDFLAGS gets --fix-cortex-a53-843419 (erratum veneers).
        ld += ["--fix-cortex-a53-843419", "-zbti-report=error", "--defsym=text_start=kernbase + SIZEOF_HEADERS"]
    ld += ["--no-warn-mismatch", "--warn-common", "--export-dynamic", "--dynamic-linker", "/red/herring", "-X",
           "-o", out.path + "/kernel.full", "@" + rsp.path]
    script = " ".join(["'%s'" % a for a in ld])
    if machine == "arm64":
        # Strip the ARM mapping symbols ($a.0, $d.2 ...), as Makefile.arm64's SYSTEM_LD does.
        script += " && /usr/bin/objcopy --wildcard --strip-symbol='$[adtx]*' %s/kernel.full" % out.path
    # kern.post.mk, MK_CTF: ${CTFMERGE} ${CTFFLAGS} -o ${.TARGET} ${SYSTEM_OBJS} vers.o (CTFFLAGS=-L VERSION -g).
    script += " && VERSION=$(cat %s/ctf.version) '%s' -L VERSION -g -o %s/kernel.full $(cat %s)" % (gen.path, ctx.executable._ctfmerge.path, out.path, rsp.path)
    script += " && /usr/bin/size %s/kernel.full && chmod 755 %s/kernel.full" % (out.path, out.path)
    # kern.post.mk, DEBUG defined: kernel.debug holds the debug info, kernel is stripped with a debuglink.
    script += " && /usr/bin/objcopy --only-keep-debug {d}/kernel.full {d}/kernel.debug".format(d = out.path)
    script += " && /usr/bin/objcopy --strip-debug --add-gnu-debuglink={d}/kernel.debug {d}/kernel.full {d}/kernel".format(d = out.path)
    ctx.actions.run_shell(
        outputs = [out],
        inputs = [rsp, gen, ctx.file._stamp] + objs.values(),
        tools = [ctx.executable._ctfmerge],
        command = "mkdir -p %s && %s" % (out.path, script),
        env = {"PATH": _PATH},
        execution_requirements = _NOSB,
        mnemonic = "KernelLink",
        progress_message = "Linking the %s kernel" % machine,
    )
    return [DefaultInfo(files = depset([out]))]

kernel_link = rule(
    implementation = _kernel_link_impl,
    attrs = {
        "arch": attr.string(mandatory = True, values = ["amd64", "arm64"]),
        "gen": attr.label(mandatory = True),
        "objs": attr.label(mandatory = True),
        "_stamp": attr.label(default = "@ksys_stamp//:stamp", allow_single_file = True),
        "_ctfmerge": attr.label(default = "//cddl/usr.bin/ctfmerge:ctfmerge", executable = True, cfg = "exec"),
    },
)

def kernel_build(name, arch, tags = []):
    """The three rules chained: <name>_gen, <name>_objs and <name> (bazel-bin/<pkg>/<name>/{kernel,kernel.debug,kernel.full})."""
    vis = ["//visibility:public"]
    kernel_gen(name = name + "_gen", arch = arch, visibility = vis, tags = tags)
    kernel_objs(name = name + "_objs", arch = arch, gen = ":" + name + "_gen", visibility = vis, tags = tags)
    kernel_link(name = name, arch = arch, gen = ":" + name + "_gen", objs = ":" + name + "_objs", visibility = vis, tags = tags)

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
