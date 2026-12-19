"""OpenZFS libraries and programs of cddl/, as the Makefiles there build them.

zfs_lib is freebsd_lib from //build:lib.bzl plus per-source-group compiler flags (the Makefiles' CFLAGS.file.c and
CFLAGS.file.S variables, which a single cc_library cannot express): each group is its own cc_library with its
own copts, linked into the library with the rest. The shared object is lib<name>.so.<shlib_major>, linked
against the shared objects of shared_deps by path (NEEDED, no RUNPATH) and the system libraries of
extra_linkopts (-lthr and others that have no Bazel target).
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

# Headers every OpenZFS compile of cddl/ reads: OpenZFS include trees, the generated zfs_config.h, and the
# opensolaris compat headers.
HDRS = [
    "//sys/contrib/openzfs:hdrs",
    "//sys/modules/zfs:hdrs",
    "//cddl/compat/opensolaris/include:hdrs",
    "//sys:rpc_hdrs",
]

# C files that are included as text (module/icp/include/generic_impl.c), so they must not be compiled on their own.
# Headers of the DTrace and CTF libraries and tools: the opensolaris userland and kernel trees (-I of their Makefiles) on top of HDRS.
CTF_HDRS = HDRS + [
    "//cddl/contrib/opensolaris:hdrs",
    "//sys/cddl/contrib/opensolaris:hdrs",
    "//sys/cddl/compat/opensolaris:hdrs",
]

TEXTUAL = ["//sys/contrib/openzfs:module/icp/include/generic_impl.c"]

def zfs_lib(name, shlib_major, srcs, copts, groups = {}, deps = [], shared_deps = [], extra_linkopts = [], so_stem = None, hdrs = HDRS):
    gdeps = []
    for g, spec in groups.items():
        cc_library(
            name = name + "_" + g,
            srcs = spec["srcs"] + hdrs,
            textual_hdrs = TEXTUAL,
            copts = copts + spec.get("copts", []),
            deps = deps,
            alwayslink = True,
            visibility = ["//visibility:private"],
        )
        gdeps.append(":" + name + "_" + g)
    cc_library(
        name = name,
        srcs = srcs + hdrs,
        textual_hdrs = TEXTUAL,
        copts = copts,
        deps = deps + gdeps,
        alwayslink = True,
        visibility = ["//visibility:public"],
    )
    if shlib_major == None:
        return
    so = "lib%s.so.%s" % (so_stem or name, shlib_major)
    linkopts, extra = shared_link(shared_deps)
    cc_binary(
        name = so,
        linkshared = True,
        linkopts = ["-Wl,-soname," + so] + linkopts + extra_linkopts,
        additional_linker_inputs = extra,
        deps = [":" + name],
        visibility = ["//visibility:public"],
    )

def zfs_prog(name, srcs, copts, shared_deps, deps = [], groups = {}, linkopts = [], hdrs = HDRS, visibility = ["//visibility:public"]):
    """A program of cddl/ linked, as shipped, against the shared objects named in shared_deps (NEEDED, no RUNPATH).
    groups are source files that have their own CFLAGS.<file>.c in the Makefile (copts adds to the program's, own_copts replaces them)."""
    gdeps = []
    for g, spec in groups.items():
        cc_library(
            name = name + "_" + g,
            srcs = spec["srcs"] + hdrs,
            textual_hdrs = TEXTUAL,
            copts = spec["own_copts"] if "own_copts" in spec else copts + spec.get("copts", []),
            deps = deps,
            alwayslink = True,
            visibility = ["//visibility:private"],
        )
        gdeps.append(":" + name + "_" + g)
    cc_library(
        name = name + "_objs",
        srcs = srcs + hdrs,
        textual_hdrs = TEXTUAL,
        copts = copts,
        deps = deps,
        alwayslink = True,
        visibility = ["//visibility:private"],
    )
    lo, extra = shared_link(shared_deps)
    cc_binary(
        name = name,
        deps = [":" + name + "_objs"] + gdeps,
        linkopts = lo + linkopts,
        additional_linker_inputs = extra,
        visibility = visibility,
    )
