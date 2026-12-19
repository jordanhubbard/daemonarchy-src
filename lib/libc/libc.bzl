"""Local helpers for the native libc, libsys, libthr and OpenSSL rules (Daemonarchy 1.7 BAZEL-001).

build/lib.bzl's freebsd_lib builds one flat library from one Symbol.map. libc, libsys and libthr need several
symbol maps, per-file flags, a linker script's worth of options and, for libc, a shared object that is made
of several groups of objects. These macros do that and nothing else; they are local to lib/libc so that
build/lib.bzl stays as it is.
"""

load("@rules_cc//cc:defs.bzl", "CcInfo", "cc_binary", "cc_library")

def symver_map(name, maps, version_def = "//lib/libc:Versions.def", cppopts = []):
    """Version script from SYMBOL_MAPS and VERSION_DEF, as share/mk/bsd.symver.mk makes Version.map.

    cat ${SYMBOL_MAPS} | ${CPP} ${CFLAGS} - - | awk -v vfile=${VERSION_DEF} -f version_gen.awk
    """
    native.filegroup(name = name + "_maps", srcs = maps)
    native.genrule(
        name = name,
        srcs = [":" + name + "_maps", version_def, "//share/mk:version_gen.awk"],
        outs = [name + "_Version.map"],
        cmd = "cat $(locations :%s_maps) | /usr/bin/cpp -P %s - - | awk -v vfile=$(location %s) -f $(location //share/mk:version_gen.awk) > $@" % (name, " ".join(cppopts), version_def),
    )

# -nodefaultlibs leaves out the compiler-rt builtins (libgcc.a) the driver would link. clang on FreeBSD/aarch64 emits the
# __aarch64_* outline atomics helpers by default (as in the make build), so such a library must carry them statically, as the
# installed libraries do; without this they stay undefined and the shared object does not load.
AARCH64_BUILTINS = select({
    "@platforms//cpu:aarch64": ["-lgcc"],
    "//conditions:default": [],
})

def shared_object(name, soname, deps, version_map, linkopts = [], shared_deps = [], extra_inputs = []):
    """A shared object the way bsd.lib.mk links it: -shared -Wl,-soname, a version script, no default libraries.

    shared_deps are linked by file path, so each is NEEDED under its soname and no RUNPATH is added.
    The toolchain's -z now is switched off (libc and libsys are not linked with it); relro stays.
    """
    cc_binary(
        name = name,
        linkshared = True,
        features = ["-freebsd_link_flags"],
        linkopts = ["-Wl,-soname," + soname, "-Wl,-z,relro", "-nodefaultlibs", "-Wl,--version-script=$(location %s)" % version_map] + ["-Wl,$(location %s)" % d for d in shared_deps] + linkopts + AARCH64_BUILTINS,
        additional_linker_inputs = [version_map] + shared_deps + extra_inputs,
        deps = deps,
        visibility = ["//visibility:public"],
    )

def _static_archive_impl(ctx):
    archives = []
    for dep in ctx.attr.deps:
        for li in dep[CcInfo].linking_context.linker_inputs.to_list():
            if str(li.owner).startswith("@@//lib/") or str(li.owner).startswith("//lib/") or str(li.owner).startswith("@@//secure/") or str(li.owner).startswith("@@//crypto/"):
                for l in li.libraries:
                    if l.static_library:
                        archives.append(l.static_library)
                    elif l.pic_static_library:
                        archives.append(l.pic_static_library)
    out = ctx.actions.declare_file(ctx.attr.out)
    script = ctx.actions.declare_file(ctx.attr.out + ".mri")
    lines = ["CREATE " + out.path] + ["ADDLIB " + a.path for a in archives] + ["SAVE", "END"]
    ctx.actions.write(script, "\n".join(lines) + "\n")
    ctx.actions.run_shell(
        inputs = archives + [script],
        outputs = [out],
        command = "/usr/bin/ar -M < " + script.path + " && /usr/bin/ranlib " + out.path,
        mnemonic = "StaticArchive",
        progress_message = "Archiving " + ctx.attr.out,
    )
    return [DefaultInfo(files = depset([out]))]

static_archive = rule(
    implementation = _static_archive_impl,
    attrs = {
        "deps": attr.label_list(providers = [CcInfo]),
        "out": attr.string(mandatory = True),
    },
)

# Flags every Makefile.inc adds to the global CFLAGS (default options, amd64 and aarch64 alike).
COPTS = [
    "-w",
    "-D_FORTIFY_SOURCE_read=_read",
    "-DNO__SCCSID",
    "-DNO__RCSID",
    "-DNLS",
    "-DINET6",
    "-DYP",
    "-DNS_CACHING",
    "-DCRT_IRELOC_RELA",
    "-D__DBINTERFACE_PRIVATE",
    "-D_ACL_PRIVATE",
    "-DBROKEN_DES",
    "-DPORTMAP",
    "-DDES_BUILTIN",
    "-D_USE_LG_VADDR_WIDE",
    "-ftls-model=initial-exec",
    "-Ilib/libc/include",
    "-Ilib/libc/resolv",
    "-Ilib/libc/net",
    "-Ilib/libc/rpc",
    "-Ilib/libc/locale",
    "-Icontrib/gdtoa",
    "-Icontrib/libc-vis",
    "-Icontrib/jemalloc/include",
    "-Ilib/libc/stdlib/malloc/jemalloc/include",
    "-Ilib/libutil",
    "-Ilib/msun/src",
] + select({
    ":amd64": ["-Ilib/libc/amd64", "-Ilib/libsys/amd64", "-Ilib/libc/csu/amd64", "-Ilib/msun/amd64", "-Ilib/msun/x86"],
    ":aarch64": ["-Icontrib/arm-optimized-routines/string", "-DNO_COMPAT7", "-Ilib/libc/aarch64", "-Ilib/libsys/aarch64", "-Ilib/libc/csu/aarch64", "-Ilib/msun/aarch64"],
})

def grp(name, srcs, copts = [], extra_hdrs = [], shared = True):
    """One group of libc objects: a cc_library with libc's global flags plus copts.

    name is for the static libc.a (PIE objects). name_so is the same sources for libc.so.7: bsd.lib.mk compiles
    shared objects with -fPIC -DPIC and sources test PIC, so they get a group of their own.
    """
    for suffix, extra in [("", []), ("_so", ["-fPIC", "-DPIC"])]:
        if suffix and not shared:
            continue
        cc_library(
            name = name + suffix,
            srcs = srcs,
            textual_hdrs = ["//lib/libc:hdrs"] + extra_hdrs,
            copts = COPTS + copts + extra,
            alwayslink = True,
            visibility = ["//visibility:public"],
        )

SPECIAL = [
    "gen/arc4random.c", "gen/sysconf.c", "gen/dlfcn.c", "gen/tls.c", "gen/fts.c", "gen/glob.c",
    "secure/libc_stack_protector.c",
]

def not_special(l):
    return [s for s in l if s not in SPECIAL]


def flatten(ll):
    return [x for l in ll for x in l]
