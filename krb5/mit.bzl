"""Macros for the MIT krb5 slice (krb5/), the way krb5/Makefile.inc and the leaf Makefiles build it.

mit_lib   a library of krb5/lib or krb5/util: freebsd_lib from //build:lib.bzl with the krb5 defaults (the warning flags and the
          -I crypto/krb5/src/include -I krb5/include that krb5/Makefile.inc and every leaf Makefile give, the vendored headers as compile
          inputs, -Wl,--no-undefined and -Wl,--no-undefined-version for the libraries that have a VERSION_MAP). With `so` set the shared
          object is the PLUGIN kind of the plugins Makefile.inc (SHLIB_NAME=${LIB}.so.${SHLIB_MAJOR}, so no lib prefix).
mit_archive  an INTERNALLIB that only programs link: cc_library without alwayslink (the linker takes from it what is referenced, as from an archive).
mit_prog  a program: cc_binary with the shared libraries linked by path (NEEDED, no RUNPATH) as shipped.
mit_et    compile_et on an .et file, as krb5/Makefile.et and the leaf Makefiles' ${COMPILE_ET} rules do: <stem>.c and <stem>.h.
mit_ct    mk_cmds on a .ct file (the leaf Makefiles' ${MAKE_COMMANDS} rule): <stem>.c.
The generators run in a scratch directory on a copy of the input, given by its bare file name, so that no path of the build machine
ends up in the generated files.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "freebsd_lib", "shared_link")

_S = "//crypto/krb5:src/"
_COMMON_SRCS = ["//crypto/krb5:headers", "//krb5/include:static_headers"]
_COPTS = [
    "-Wno-deprecated-non-prototype",
    "-Wno-unused-parameter",
    "-Icrypto/krb5/src/include",
    "-Ikrb5/include",
]

def _uniq(l):
    r = []
    for x in l:
        if x not in r:
            r.append(x)
    return r

def mit_et(et, stem = None, name = None):
    """compile_et -d <src/util/et> --textdomain mit-krb5 on et (a label of an .et file): writes <stem>.c and <stem>.h."""
    f = et.split("/")[-1]
    stem = stem or f[:-3]
    native.genrule(
        name = name or ("gen_" + stem),
        srcs = [et, _S + "util/et/et_c.awk", _S + "util/et/et_h.awk"],
        outs = [stem + ".c", stem + ".h"],
        tools = ["//krb5/util/compile_et:compile_et"],
        cmd = ("R=$$PWD; T=$(@D)/_t_%s; mkdir -p $$T && cp $(location %s) $$T/%s.et && " +
               "(cd $$T && sh $$R/$(location //krb5/util/compile_et:compile_et) -d $$R/$$(dirname $(location %sutil/et/et_h.awk)) --textdomain mit-krb5 %s.et) && " +
               "cp $$T/%s.c $$T/%s.h $(@D)/; rc=$$?; rm -rf $$T; exit $$rc") % (stem, et, stem, _S, stem, stem, stem),
    )

def mit_ct(ct, stem = None, name = None):
    """mk_cmds on ct (a label of a .ct file): the util/ss/config_script and mk_cmds.sh of krb5/util/ss/Makefile with the directory of
    ct_c.awk and ct_c.sed as the work directory. Writes <stem>.c."""
    f = ct.split("/")[-1]
    stem = stem or f[:-3]
    native.genrule(
        name = name or ("gen_" + stem),
        srcs = [ct, _S + "util/ss/config_script", _S + "util/ss/mk_cmds.sh", _S + "util/ss/ct_c_awk.in", _S + "util/ss/ct_c_sed.in"],
        outs = [stem + ".c"],
        cmd = ("R=$$PWD; T=$(@D)/_t_%s; mkdir -p $$T && cp $(location %s) $$T/%s.ct && " +
               "cp $(location %sutil/ss/ct_c_awk.in) $$T/ct_c.awk && sed -e '/^#/d' $(location %sutil/ss/ct_c_sed.in) > $$T/ct_c.sed && " +
               "sh $(location %sutil/ss/config_script) $(location %sutil/ss/mk_cmds.sh) $$T awk sed > $$T/mk_cmds && " +
               "(cd $$T && sh mk_cmds %s.ct) && cp $$T/%s.c $(@D)/; rc=$$?; rm -rf $$T; exit $$rc") % (stem, ct, stem, _S, _S, _S, _S, stem, stem),
    )

def mit_lib(name, srcs, shlib_major = 122, so = None, shared_deps = [], static_deps = [], hdr_deps = [], hdrs = [], copts = [], includes = ["."], extra_srcs = [], version_map = None, no_undefined = True, openssl = False, extra_linkopts = [], base_copts = True, com_err = True, textual_hdrs = []):
    """srcs: the labels of the sources. shared_deps: the shared objects the library needs (LIBADD, in order). static_deps: INTERNALLIB
    archives (mit_archive) linked into the shared object. hdr_deps: header-only targets of the libraries it compiles against.
    shlib_major = None: no shared object. so: the file name and soname of a plugin."""
    link = list(extra_linkopts)
    if no_undefined:
        link = ["-Wl,--no-undefined"] + link
        if version_map:
            link.append("-Wl,--no-undefined-version")
    allsrcs = srcs + extra_srcs + _COMMON_SRCS
    allcopts = (_COPTS if base_copts else []) + (["-Icrypto/openssl/include"] if openssl else []) + copts
    deps = _uniq(hdr_deps + ["//krb5/include:headers"] + (["//krb5/util/et:com_err_headers"] if com_err else []) + (["//krb5/include:openssl_headers"] if openssl else []))
    freebsd_lib(name = name, shlib_major = None, srcs = allsrcs, hdrs = hdrs, textual_hdrs = textual_hdrs, copts = allcopts, includes = includes, deps = deps)
    if not (shlib_major or so):
        return

    # The shared object is made here, not by freebsd_lib: the INTERNALLIB archives (static_deps) must be linked into it only,
    # not into whatever links the library's header target.
    so = so or ("lib%s.so.%s" % (name, shlib_major))
    linkopts, extra = shared_link(shared_deps)
    linkopts = ["-Wl,-soname," + so] + linkopts + link
    if version_map:
        linkopts.append("-Wl,--version-script=$(location %s)" % version_map)
        extra.append(version_map)
    cc_binary(
        name = so,
        linkshared = True,
        linkopts = linkopts,
        additional_linker_inputs = extra,
        deps = [":" + name] + static_deps,
        visibility = ["//visibility:public"],
    )

def mit_prog(name, srcs, shared_deps = [], static_deps = [], hdr_deps = [], copts = [], extra_srcs = [], openssl = False, textual_hdrs = [], extra_linkopts = []):
    """A program: srcs are the labels of the sources; the libraries are linked as the Makefile's LIBADD lists them."""
    linkopts, extra = shared_link(shared_deps)
    if textual_hdrs:
        cc_library(name = name + "_textual", textual_hdrs = textual_hdrs)
        static_deps = static_deps + [":" + name + "_textual"]
    cc_binary(
        name = name,
        srcs = srcs + extra_srcs + _COMMON_SRCS,
        copts = _COPTS + (["-Icrypto/openssl/include"] if openssl else []) + copts,
        deps = _uniq(hdr_deps + ["//krb5/include:headers", "//krb5/util/et:com_err_headers"] + static_deps),
        linkopts = linkopts + extra_linkopts,
        additional_linker_inputs = extra,
        visibility = ["//visibility:public"],
    )

def mit_archive(name, srcs, hdrs = [], copts = [], includes = ["."], hdr_deps = [], extra_srcs = [], textual_hdrs = []):
    """An INTERNALLIB that only programs link (a static archive in the Makefile): cc_library without alwayslink, so that the linker takes
    from it only the objects the program refers to, as it does from an archive. :<name>_headers is its header-only form."""
    cc_library(
        name = name,
        srcs = srcs + hdrs + extra_srcs + _COMMON_SRCS,
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        copts = _COPTS + copts,
        includes = includes,
        deps = _uniq(hdr_deps + ["//krb5/include:headers", "//krb5/util/et:com_err_headers"]),
        visibility = ["//visibility:public"],
    )
    cc_library(
        name = name + "_headers",
        hdrs = hdrs,
        textual_hdrs = textual_hdrs,
        includes = includes,
        deps = _uniq(hdr_deps + ["//krb5/include:headers", "//krb5/util/et:com_err_headers"]),
        visibility = ["//visibility:public"],
    )
