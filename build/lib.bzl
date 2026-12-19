"""A FreeBSD library the way bsd.lib.mk builds it: a static archive and a versioned shared object.

freebsd_lib(name = "jail", shlib_major = 1, srcs = [...]) defines
  :jail          the objects as a cc_library (alwayslink), for static linking into a program;
  :jail_headers  a header-only cc_library, for code that compiles against the library but links the shared one;
  :libjail.so.1  the shared object, soname libjail.so.1.
Libraries this one needs at run time are named in shared_deps (their :lib*.so.N targets). They are linked by
file path, so each appears as NEEDED under its soname and, unlike dynamic_deps, no RUNPATH into the build tree
is added. deps are header-only targets (the :x_headers of those libraries). With version_map set, that
ready-made map is used as it is. With symbol_map set, a version map is made from it and version_def (default
libc/Versions.def) as share/mk/bsd.symver.mk does. extra_linkopts are added to the link line of the shared object (system libraries such as -lthr). With
shlib_major = None no shared object is defined (INTERNALLIB in the Makefile). so_stem names the file and soname of the
shared object when it is not lib<name> (PRIVATELIB libraries: so_stem = "privateucl" gives libprivateucl.so.1). PIC comes
from the toolchain feature.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")

def shared_link(shared_deps):
    """(linkopts, additional_linker_inputs) that link the given shared objects by path."""
    return (["-Wl,$(location %s)" % d for d in shared_deps], list(shared_deps))

def freebsd_lib(name, shlib_major, srcs, hdrs = [], textual_hdrs = [], copts = [], includes = ["."], deps = [], shared_deps = [], symbol_map = None, version_def = "//lib/libc:Versions.def", version_map = None, extra_linkopts = [], so_stem = None, target_compatible_with = [], visibility = ["//visibility:public"]):
    cc_library(
        name = name,
        srcs = srcs + hdrs,
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        copts = copts,
        includes = includes,
        deps = deps,
        alwayslink = True,
        target_compatible_with = target_compatible_with,
        visibility = visibility,
    )
    cc_library(
        name = name + "_headers",
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        includes = includes,
        deps = deps,
        target_compatible_with = target_compatible_with,
        visibility = visibility,
    )
    if shlib_major == None:
        return
    so = "lib%s.so.%s" % (so_stem or name, shlib_major)
    linkopts, extra = shared_link(shared_deps)
    linkopts = ["-Wl,-soname," + so] + linkopts + extra_linkopts
    if version_map:
        linkopts.append("-Wl,--version-script=$(location %s)" % version_map)
        extra.append(version_map)
    elif symbol_map:
        native.genrule(
            name = name + "_version_map",
            srcs = [symbol_map, version_def, "//share/mk:version_gen.awk"],
            outs = [name + "_Version.map"],
            cmd = "cat $(location %s) | /usr/bin/cpp -P - - | awk -v vfile=$(location %s) -f $(location //share/mk:version_gen.awk) > $@" % (symbol_map, version_def),
        )
        linkopts.append("-Wl,--version-script=$(location :%s_version_map)" % name)
        extra.append(":" + name + "_version_map")
    cc_binary(
        name = so,
        linkshared = True,
        linkopts = linkopts,
        additional_linker_inputs = extra,
        deps = [":" + name],
        target_compatible_with = target_compatible_with,
        visibility = visibility,
    )
