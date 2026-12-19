"""A bsnmpd module the way share/mk/bsd.snmpmod.mk builds it: snmp_<mod>.so.6 from the sources, with <mod>_oid.h and
<mod>_tree.c/.h made from <mod>_tree.def by gensnmptree.

snmp_module(mod, srcs, xsym, tree_def, ...) defines :snmp_<mod>.so.6 (soname snmp_<mod>.so.6, SHLIB_MAJOR=6). The shared libraries
in shared_deps are linked by path; deps are header-only or static libraries."""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

_GEN = "//usr.sbin/bsnmpd/gensnmptree"

def snmp_module(mod, srcs, xsym, tree_def, hdrs = [], copts = [], deps = [], shared_deps = [], extra_defs = [], gensnmptree_flags = "", gen_inputs = []):
    defs = [tree_def] + extra_defs
    native.genrule(
        name = mod + "_oid_h",
        srcs = defs + gen_inputs,
        outs = [mod + "_oid.h"],
        cmd = "cat %s | $(location %s) %s -e %s > $@" % (" ".join(["$(location %s)" % d for d in defs]), _GEN, gensnmptree_flags, xsym),
        tools = [_GEN],
    )
    native.genrule(
        name = mod + "_tree_c",
        srcs = defs + gen_inputs,
        outs = [mod + "_tree.c", mod + "_tree.h"],
        cmd = "R=$$PWD; cat %s > $$R/$(@D)/%s_tree.all && cd $(@D) && $$R/$(location %s) -f %s -p %s_ < %s_tree.all && rm %s_tree.all" % (" ".join(["$$R/$(location %s)" % d for d in defs]), mod, _GEN, gensnmptree_flags.replace("-I ", "-I $$R/"), mod, mod, mod),
        tools = [_GEN],
    )
    cc_library(
        name = "snmp_" + mod,
        srcs = srcs + hdrs + [":%s_oid_h" % mod, ":%s_tree_c" % mod],
        copts = ["-DHAVE_STRLCPY"] + copts,
        includes = ["."],
        deps = deps,
        alwayslink = True,
    )
    so = "snmp_%s.so.6" % mod
    linkopts, extra = shared_link(shared_deps)
    cc_binary(
        name = so,
        linkshared = True,
        linkopts = ["-Wl,-soname," + so] + linkopts,
        additional_linker_inputs = extra,
        deps = [":snmp_" + mod],
        visibility = ["//visibility:public"],
    )
