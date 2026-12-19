"""freebsd_lib from //build:lib.bzl with one more parameter, extra_linkopts (for example -lpthread, which the
Makefile's LIBADD names but which has no Bazel target) and obj_deps (cc_libraries linked into the library only, for sources that need their own copts) and private (PRIVATELIB: the shared object is libprivate<name>.so.N,
as bsd.lib.mk names it). Same targets and same behaviour otherwise. Libraries of
the zlib/xz/zstd/archive group load it from here until //build:lib.bzl takes the parameter itself."""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

def freebsd_lib_ex(name, shlib_major, srcs, hdrs = [], textual_hdrs = [], copts = [], includes = ["."], deps = [], shared_deps = [], extra_linkopts = [], private = False, obj_deps = [], symbol_map = None, version_def = "//lib/libc:Versions.def", version_map = None, visibility = ["//visibility:public"]):
    cc_library(
        name = name,
        srcs = srcs + hdrs,
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        copts = copts,
        includes = includes,
        deps = deps + obj_deps,
        alwayslink = True,
        visibility = visibility,
    )
    cc_library(
        name = name + "_headers",
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        includes = includes,
        deps = deps,
        visibility = visibility,
    )
    so = "lib%s%s.so.%s" % ("private" if private else "", name, shlib_major)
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
        visibility = visibility,
    )
