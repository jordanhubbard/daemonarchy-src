"""Helper programs and shared objects of the library test directories (lib/*/tests), as bsd.prog.mk and bsd.lib.mk build them.

test_prog(name, srcs, copts, shared, deps) is a program linked against the shared objects named in shared (their :lib*.so.N labels, by path as
shipped, so each is NEEDED under its soname and no RUNPATH is added); deps are header-only targets.
test_so(name, soname, srcs, shared, copts, deps) is a shared object with the given soname (SHLIB_NAME without a major number has none).
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

def test_prog(name, srcs, copts = [], shared = [], deps = [], linkopts = [], features = []):
    cc_binary(
        name = name,
        srcs = srcs,
        copts = copts,
        deps = deps,
        linkopts = shared_link(shared)[0] + linkopts,
        additional_linker_inputs = shared_link(shared)[1],
        features = features,
        visibility = ["//visibility:public"],
    )

def test_so(name, soname, srcs, shared = [], copts = [], deps = []):
    cc_library(
        name = name + "_objs",
        srcs = srcs,
        copts = copts,
        deps = deps,
        alwayslink = True,
    )
    cc_binary(
        name = name,
        linkshared = True,
        linkopts = ["-Wl,-soname," + soname] + shared_link(shared)[0],
        additional_linker_inputs = shared_link(shared)[1],
        deps = [":" + name + "_objs"],
        visibility = ["//visibility:public"],
    )
