"""The ath tools' Makefile.inc: BINDIR=/usr/local/bin, MAN=, WARNS=0, ATH_DEFAULT=ath0, and
CFLAGS += -I<dir> -I../common -I sys -I sys/dev/ath -I sys/dev/ath/ath_hal -I sys/contrib/dev/ath/ath_hal -I<objdir>.

ath_prog() is one PROG of tools/tools/ath. opt_ah is the text the Makefile's opt_ah.h target echoes (None when the program
has no such target); osdep is the text of the ah_osdep.h target (None when absent); common names files of ../common that SRCS
reaches through .PATH.c; hal names sys/dev/ath/ath_hal sources on .PATH."""

load("@rules_cc//cc:defs.bzl", "cc_binary")
load("//build:lib.bzl", "shared_link")

def ath_prog(name, srcs = [], common = [], hal = [], opt_ah = None, osdep = None, copts = [], shared = [], deps = [], linkopts = [], extra = []):
    pkg = native.package_name()
    gen = []
    if opt_ah != None:
        native.genrule(
            name = "gen_opt_ah",
            outs = ["opt_ah.h"],
            cmd = "{ " + "".join(["echo '%s'; " % l for l in opt_ah]) + "} > $@" if opt_ah else "touch $@",
        )
        gen.append(":opt_ah.h")
    if osdep != None:
        native.genrule(
            name = "gen_ah_osdep",
            outs = ["ah_osdep.h"],
            cmd = "{ " + "".join(["echo '%s'; " % l for l in osdep]) + "} > $@",
        )
        gen.append(":ah_osdep.h")
    cc_binary(
        name = name,
        srcs = srcs + ["//tools/tools/ath:common/" + c for c in common] + ["//sys/dev/ath:ath_hal/" + h for h in hal] + gen + extra +
               ["//tools/tools/ath:common_hdrs", "//sys/dev/ath:hdrs", "//sys/contrib/dev/ath:hdrs"],
        copts = [
            "-DATH_DEFAULT=\\\"ath0\\\"",
            "-I" + pkg,
            "-Itools/tools/ath/common",
            "-Isys",
            "-Isys/dev/ath",
            "-Isys/dev/ath/ath_hal",
            "-Isys/contrib/dev/ath/ath_hal",
            "-I$(BINDIR)/" + pkg,
        ] + copts,
        deps = deps,
        linkopts = linkopts + shared_link(shared)[0],
        additional_linker_inputs = shared_link(shared)[1],
        visibility = ["//visibility:public"],
    )
