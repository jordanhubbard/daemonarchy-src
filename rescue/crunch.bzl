"""crunchgen as a native Bazel rule (BAZEL-001): one static executable made of several programs.

usr.sbin/crunch/crunchgen makes a Makefile that, for every program, builds its objects, links them (with a stub that calls the program's main)
into one relocatable object with `$(CC) -nostdlib -r`, hides every symbol of it but the stub with `crunchide -k _crunched_<ident>_stub`, and links
all of them with the entry table crunchgen writes (the `crunchgen -c` output, with crunched_main) and the common libraries into one executable
(bsd.crunchgen.mk, the rescue Makefile). This does the same without make:

  * an aspect on each program (a cc_binary of its own directory, which is unchanged) compiles the same sources with the same options and
    dependencies again, plus -DRESCUE and -fno-pie (CRUNCH_CFLAGS and MK_PIE=no of rescue/rescue/Makefile); the rule adds the stub and links them with
    `-nostdlib -r` into <name>.lo.o;
  * crunchide, the native one of //usr.sbin/crunch/crunchide, hides the symbols of that object;
  * the rule links the objects, the entry table (a label that the crunchgen genrule of the package makes), the static libraries of the programs'
    dependencies and CRUNCH_LIBS into the executable. The shared objects that the programs link by path (shared_link) are left out of the link: the
    static libraries come from `libs`, which names the host's static libraries as the Makefile's CRUNCH_LIBS does.
"""

load("@rules_cc//cc:find_cc_toolchain.bzl", "find_cpp_toolchain", "use_cc_toolchain")
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")
load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")

CrunchObjs = provider(
    doc = "The objects of a program (the sources of the rule and of the libraries of its own package) and what it links.",
    fields = {
        "objs": "list of object files",
        "linking_contexts": "list of LinkingContext of the dependencies of other packages",
        "linkopts": "linkopts of the program that name libraries (-lfoo)",
        "package": "package of the rule",
    },
)

_SRC = ["c", "cc", "cpp", "S", "s"]

# crunch has no Casper: the rescue Makefiles build without it (`!defined(RESCUE)` around MK_CASPER), and the code that uses it is under WITH_CASPER.
_DROP = ["-DWITH_CASPER", "-DHAVE_CAPSICUM", "-DWITH_STATS"]

def _ident(name):
    """crunchgen's genident: '-' becomes '_', other characters that are not identifier characters are dropped."""
    return "".join([c if (c.isalnum() or c == "_") else ("_" if c == "-" else "") for c in name.elems()])

def _toolchain(ctx):
    cc_toolchain = find_cpp_toolchain(ctx)
    fc = cc_common.configure_features(
        ctx = ctx,
        cc_toolchain = cc_toolchain,
        requested_features = ctx.features,
        unsupported_features = ctx.disabled_features + ["pie", "pic", "freebsd_exe_link_flags"],
    )
    return cc_toolchain, fc

def _prog_impl(target, ctx):
    r = ctx.rule
    if r.kind not in ["cc_binary", "cc_library"]:
        return []
    cc_toolchain, fc = _toolchain(ctx)
    name = ctx.label.name
    pkg = ctx.label.package
    files = r.files.srcs + (r.files.hdrs if hasattr(r.files, "hdrs") else []) + (r.files.textual_hdrs if hasattr(r.files, "textual_hdrs") else [])
    srcs = [f for f in r.files.srcs if f.extension in _SRC]
    hdrs = [f for f in files if f.extension not in _SRC]
    deps = [d for d in getattr(r.attr, "deps", []) if CcInfo in d]
    # copts are expanded and split like a cc_binary does (Bourne shell tokenization, so \" is a quote).
    copts = []
    for o in getattr(r.attr, "copts", []) + getattr(r.attr, "conlyopts", []):
        copts += [x for x in ctx.tokenize(ctx.expand_make_variables("copts", o, {})) if x not in _DROP]
    # includes of a rule name directories of the source tree and of the output tree.
    includes = []
    for i in getattr(r.attr, "includes", []):
        d = pkg + "/" + i if i != "." else pkg
        includes += [d, ctx.bin_dir.path + "/" + d]
    objs = []
    if srcs:
        _, outs = cc_common.compile(
            actions = ctx.actions,
            feature_configuration = fc,
            cc_toolchain = cc_toolchain,
            name = name + "_crunch",
            srcs = srcs,
            private_hdrs = hdrs,
            user_compile_flags = copts + ["-DRESCUE", "-fno-pie", "-fno-pic"],
            includes = includes,
            defines = [x for x in getattr(r.attr, "defines", []) if x not in _DROP],
            local_defines = [x for x in getattr(r.attr, "local_defines", []) if x not in _DROP],
            compilation_contexts = [d[CcInfo].compilation_context for d in deps],
        )
        objs = list(outs.objects if outs.objects else outs.pic_objects)
    contexts = []
    linkopts = [o for o in getattr(r.attr, "linkopts", []) if o.startswith("-l")]
    for d in getattr(r.attr, "deps", []):
        if CrunchObjs in d and d[CrunchObjs].package == pkg:
            # a library of the program's own directory (zfs_prog's <name>_objs): its objects belong to the program.
            objs += d[CrunchObjs].objs
            contexts += d[CrunchObjs].linking_contexts
            linkopts += [o for o in d[CrunchObjs].linkopts if o not in linkopts]
        elif CcInfo in d:
            contexts.append(d[CcInfo].linking_context)
    return [CrunchObjs(objs = objs, linking_contexts = contexts, linkopts = linkopts, package = pkg)]

_prog_aspect = aspect(
    implementation = _prog_impl,
    attr_aspects = ["deps"],
    fragments = ["cpp"],
    toolchains = use_cc_toolchain(),
)

def _no_casper_impl(settings, attr):
    return {"//config:mk_casper": False}

# MK_CASPER is off for what the rescue Makefile builds (`.if ${MK_CASPER} != "no" && !defined(RESCUE)` in the programs' Makefiles).
_no_casper = transition(
    implementation = _no_casper_impl,
    inputs = [],
    outputs = ["//config:mk_casper"],
)

def _crunch_impl(ctx):
    cc_toolchain, fc = _toolchain(ctx)
    entry = ctx.file.entry
    _, eouts = cc_common.compile(
        actions = ctx.actions,
        feature_configuration = fc,
        cc_toolchain = cc_toolchain,
        name = ctx.label.name + "_entry",
        srcs = [entry],
        user_compile_flags = ["-fno-pie", "-fno-pic", "-w"],
    )
    objs = list(eouts.objects if eouts.objects else eouts.pic_objects)
    contexts = []
    flags = ["-static", "-no-pie", "-Wl,-z,relro", "-Wl,--allow-multiple-definition"] + ctx.attr.libs
    for target, name in ctx.attr.progs.items():
        p = target[CrunchObjs]
        ident = _ident(name)
        # crunchgen.c: the stub calls the program's main; the program's objects and the stub are linked with `cc -nostdlib -r`, and crunchide
        # hides everything but _crunched_<ident>_stub.
        stub = ctx.actions.declare_file("%s_crunch/%s_stub.c" % (ctx.label.name, name))
        ctx.actions.write(stub, "extern int main(int argc, char **argv, char **envp); int _crunched_%s_stub(int argc, char **argv, char **envp);\nint _crunched_%s_stub(int argc, char **argv, char **envp) {return main(argc,argv,envp);}\n" % (ident, ident))
        _, souts = cc_common.compile(
            actions = ctx.actions,
            feature_configuration = fc,
            cc_toolchain = cc_toolchain,
            name = "%s_crunch/%s_stub" % (ctx.label.name, name),
            srcs = [stub],
            user_compile_flags = ["-fno-pie", "-fno-pic", "-w"],
        )
        sobjs = souts.objects if souts.objects else souts.pic_objects
        # CRUNCH_LIBS_<prog>: libraries that are linked into the program's object (so that what only the program defines, like ipf's `opts`, is seen by them).
        lolibs = []
        for lib, progs in ctx.attr.lo_libs.items():
            if name in progs.split(","):
                for li in lib[CcInfo].linking_context.linker_inputs.to_list():
                    for l in li.libraries:
                        lolibs.append(l.pic_static_library if l.pic_static_library else l.static_library)
        lo = ctx.actions.declare_file("%s_crunch/%s.lo.o" % (ctx.label.name, name))
        ctx.actions.run_shell(
            inputs = sobjs + p.objs + lolibs,
            outputs = [lo],
            tools = [ctx.executable._crunchide],
            command = "set -e; %s -nostdlib -r -o $1 $2 && $3 -k _crunched_%s_stub $1" % (cc_toolchain.compiler_executable, ident),
            arguments = [lo.path, " ".join([o.path for o in sobjs + p.objs + lolibs]), ctx.executable._crunchide.path],
            mnemonic = "CrunchObj",
            progress_message = "Crunching %s" % name,
        )
        objs.append(lo)
        contexts += p.linking_contexts
        for o in p.linkopts:
            if o not in flags:
                flags.append(o)
    for d in ctx.attr.statics:
        contexts.append(d[CcInfo].linking_context)
    all_objs = cc_common.create_compilation_outputs(objects = depset(objs), pic_objects = depset(objs))
    out = cc_common.link(
        name = ctx.label.name,
        actions = ctx.actions,
        feature_configuration = fc,
        cc_toolchain = cc_toolchain,
        compilation_outputs = all_objs,
        linking_contexts = contexts,
        user_link_flags = flags,
        output_type = "executable",
    )
    return [DefaultInfo(files = depset([out.executable]), executable = out.executable)]

crunch = rule(
    implementation = _crunch_impl,
    attrs = {
        "progs": attr.label_keyed_string_dict(cfg = _no_casper, aspects = [_prog_aspect], doc = "The programs (cc_binary targets), each with the name it has in the crunched binary."),
        "entry": attr.label(allow_single_file = [".c"], mandatory = True, doc = "The C file `crunchgen -c` writes: the entry table and crunched_main."),
        "lo_libs": attr.label_keyed_string_dict(providers = [CcInfo], doc = "Static libraries linked into the objects of programs (CRUNCH_LIBS_<prog>): the library and the comma separated names of the programs."),
        "statics": attr.label_list(providers = [CcInfo], doc = "Static libraries linked after the programs."),
        "libs": attr.string_list(doc = "CRUNCH_LIBS of the host that are linked as -lfoo."),
        "_allowlist_function_transition": attr.label(default = "@bazel_tools//tools/allowlists/function_transition_allowlist"),
        "_crunchide": attr.label(default = "//usr.sbin/crunch/crunchide", executable = True, cfg = "exec"),
    },
    fragments = ["cpp"],
    toolchains = use_cc_toolchain(),
    executable = True,
)
