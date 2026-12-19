"""PAM modules of lib/libpam/modules, as lib/libpam/modules/Makefile.inc and the leaf Makefiles build them.

Makefile.inc: LIB=pam_<x>, SHLIB_NAME=${LIB}.so.${SHLIB_MAJOR} (no lib prefix, SHLIB_MAJOR=6 from ../Makefile.inc), LIBADD+=pam first, then the
module's own LIBADD, CFLAGS -DOPENPAM_DEBUG -I contrib/openpam/include -I lib/libpam. MK_INSTALLLIB=no: no static archive is installed. The
shared object is pam_<x>.so.6 with that soname, linked by path against the shared objects of shared_deps (NEEDED, no RUNPATH).
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

PAM_MAJOR = 6

def pam_module(name, srcs, shared_deps = [], deps = [], copts = [], textual_hdrs = [], extra_linkopts = []):
    """pam_<name>.so.6. shared_deps are the module's LIBADD (libpam is added in front, as Makefile.inc does) as :lib*.so.N labels."""
    cc_library(
        name = name,
        srcs = srcs,
        textual_hdrs = textual_hdrs,
        copts = ["-DOPENPAM_DEBUG", "-Icontrib/openpam/include", "-Ilib/libpam"] + copts,
        deps = ["//lib/libpam/libpam:pam_headers"] + deps,
        alwayslink = True,
        visibility = ["//visibility:private"],
    )
    # The static module that lib/libpam/static_libpam links into libpam.a (STATIC_CFLAGS+=-DOPENPAM_STATIC_MODULES, MK_INSTALLLIB=no keeps
    # the module's own lib<x>.a out of /usr/lib).
    cc_library(
        name = name + "_static",
        srcs = srcs,
        textual_hdrs = textual_hdrs,
        copts = ["-DOPENPAM_DEBUG", "-DOPENPAM_STATIC_MODULES", "-fno-pic", "-fno-PIE", "-Icontrib/openpam/include", "-Ilib/libpam"] + copts,
        deps = ["//lib/libpam/libpam:pam_headers"] + deps,
        alwayslink = True,
        visibility = ["//visibility:public"],
    )
    so = "%s.so.%d" % (name, PAM_MAJOR)
    sd = ["//lib/libpam/libpam:libpam.so.6"] + shared_deps
    linkopts, extra = shared_link(sd)
    cc_binary(
        name = so,
        linkshared = True,
        linkopts = ["-Wl,-soname," + so] + linkopts + extra_linkopts,
        additional_linker_inputs = extra,
        deps = [":" + name],
        visibility = ["//visibility:public"],
    )
