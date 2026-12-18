"""A FreeBSD library the way bsd.lib.mk builds it: a static archive and a versioned shared object.

freebsd_lib(name = "jail", shlib_major = 1, srcs = [...]) defines :jail (cc_library, alwayslink, for static
linking into programs) and :libjail.so.1 (a cc_shared_library with soname libjail.so.1). Libraries this one
needs at run time are named in dynamic_deps (their shared targets); the code of those is then not copied in,
and they appear as NEEDED, as with LIBADD in bsd.lib.mk. With version_map set, that ready-made map is used as
it is. With symbol_map set, a version map is made from it and version_def (default libc/Versions.def) as
share/mk/bsd.symver.mk does. PIC comes from the toolchain feature, not from copts here.
"""

load("@rules_cc//cc:defs.bzl", "cc_library", "cc_shared_library")

def freebsd_lib(name, shlib_major, srcs, hdrs = [], copts = [], includes = ["."], deps = [], dynamic_deps = [], symbol_map = None, version_def = "//lib/libc:Versions.def", version_map = None, visibility = ["//visibility:public"]):
    cc_library(
        name = name,
        srcs = srcs + hdrs,
        hdrs = hdrs,
        copts = copts,
        includes = includes,
        deps = deps,
        alwayslink = True,
        visibility = visibility,
    )
    so = "lib%s.so.%s" % (name, shlib_major)
    linkopts = ["-Wl,-soname," + so]
    extra = []
    if version_map:
        linkopts.append("-Wl,--version-script=$(location %s)" % version_map)
        extra = [version_map]
    elif symbol_map:
        native.genrule(
            name = name + "_version_map",
            srcs = [symbol_map, version_def, "//share/mk:version_gen.awk"],
            outs = [name + "_Version.map"],
            cmd = "cat $(location %s) | /usr/bin/cpp -P - - | awk -v vfile=$(location %s) -f $(location //share/mk:version_gen.awk) > $@" % (symbol_map, version_def),
        )
        linkopts.append("-Wl,--version-script=$(location :%s_version_map)" % name)
        extra = [":" + name + "_version_map"]
    cc_shared_library(
        name = so,
        shared_lib_name = so,
        deps = [":" + name],
        dynamic_deps = dynamic_deps,
        user_link_flags = linkopts,
        additional_linker_inputs = extra,
        visibility = visibility,
    )
