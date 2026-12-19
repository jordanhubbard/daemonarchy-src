"""Generators of the kerberos5 Makefiles (ETSRCS rules of kerberos5/Makefile.inc, the ASN1_COMPILE rules and .x.c/.hx.h suffix rules of the library Makefiles), as genrules.

The tools write their outputs into the current directory and put the path of their input into a "Generated from" comment.
The genrules run them in a scratch directory on a copy of the input, given by its bare file name, so that no path of the
build machine ends up in the generated files."""

def et_gen(et, name = None):
    """compile_et on crypto/heimdal/<et>: kerberos5/Makefile.inc's `compile_et ${.ALLSRC}`, which writes <stem>.c and <stem>.h."""
    f = et.split("/")[-1]
    stem = f[:-3]
    native.genrule(
        name = name or ("gen_" + stem),
        srcs = ["//crypto/heimdal:" + et],
        outs = [stem + ".c", stem + ".h"],
        tools = ["//usr.bin/compile_et:compile_et_static"],
        cmd = "R=$$PWD; T=$(@D)/_t_%s; mkdir -p $$T && cp $(location //crypto/heimdal:%s) $$T/%s && (cd $$T && $$R/$(location //usr.bin/compile_et:compile_et_static) %s >/dev/null) && cp $$T/%s.c $$T/%s.h $(@D)/; rc=$$?; rm -rf $$T; exit $$rc" % (stem, et, f, f, stem, stem),
    )

def asn1_gen(name, asn1, base, xs = [], hxs = [], opts = [], opt_file = None, one_code_file = False, srcdir = "lib/asn1"):
    """asn1_compile on crypto/heimdal/<srcdir>/<asn1>: the Makefile's ${ASN1_COMPILE} [--one-code-file] [--option-file=..] <asn1> <base>
    rule. xs are the .x files it writes (copied to .c by the .x.c suffix rule), hxs the .hx files (copied to .h)."""
    srcs = ["//crypto/heimdal:%s/%s" % (srcdir, asn1)]
    args = (["--one-code-file"] if one_code_file else []) + opts
    cp = "cp $(location //crypto/heimdal:%s/%s) $$T/%s" % (srcdir, asn1, asn1)
    if opt_file:
        srcs.append("//crypto/heimdal:%s/%s" % (srcdir, opt_file))
        args.append("--option-file=%s" % opt_file)
        cp += " && cp $(location //crypto/heimdal:%s/%s) $$T/%s" % (srcdir, opt_file, opt_file)
    cps = " && ".join(["cp $$T/%s.x $(@D)/%s.c" % (x[:-2], x[:-2]) for x in xs] + ["cp $$T/%s.hx $(@D)/%s.h" % (h[:-3], h[:-3]) for h in hxs])
    native.genrule(
        name = name,
        srcs = srcs,
        outs = [x[:-2] + ".c" for x in xs] + [h[:-3] + ".h" for h in hxs],
        tools = ["//kerberos5/tools/asn1_compile"],
        cmd = "R=$$PWD; T=$(@D)/_t_%s; mkdir -p $$T && %s && (cd $$T && $$R/$(location //kerberos5/tools/asn1_compile) %s %s %s) && %s; rc=$$?; rm -rf $$T; exit $$rc" % (name, cp, " ".join(args), asn1, base, cps),
    )

def slc_gen(inp, name = None):
    """slc on crypto/heimdal/<inp> (a *-commands.in): the Makefiles' `${SLC} ${.ALLSRC:M*.in}`, which writes <stem>.c and <stem>.h."""
    f = inp.split("/")[-1]
    stem = f[:-3]
    native.genrule(
        name = name or ("gen_" + stem),
        srcs = ["//crypto/heimdal:" + inp],
        outs = [stem + ".c", stem + ".h"],
        tools = ["//kerberos5/tools/slc"],
        cmd = "R=$$PWD; T=$(@D)/_t_%s; mkdir -p $$T && cp $(location //crypto/heimdal:%s) $$T/%s && (cd $$T && $$R/$(location //kerberos5/tools/slc) %s >/dev/null) && cp $$T/%s.c $$T/%s.h $(@D)/; rc=$$?; rm -rf $$T; exit $$rc" % (stem, inp, f, f, stem, stem),
    )
