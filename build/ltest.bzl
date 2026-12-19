"""Helper programs, shared objects and ATF test programs of the library test directories (lib/*/tests), as bsd.prog.mk, bsd.lib.mk and
bsd.test.mk build them, under the layout the make build installs into /usr/tests.

test_prog(name, srcs, copts, shared, deps) is a program linked against the shared objects named in shared (their :lib*.so.N labels, by path as
shipped, so each is NEEDED under its soname and no RUNPATH is added); deps are header-only targets.
test_so(name, soname, srcs, shared, copts, deps) is a shared object with the given soname (SHLIB_NAME without a major number has none).

atf_tests(dir, ...) defines, for one tests directory, every test program the Makefile names, each as a target called <dir>/<program> so that
bazel-bin/<package>/<dir>/<program> is the file /usr/tests/<package-less path>/<dir>/<program> is installed from; the Kyuafile bsd.test.mk
writes is the target <dir>/Kyuafile (same text: syntax(2), test_suite("FreeBSD"), one *_test_program line per test in sorted order, then the
include() lines of TESTS_SUBDIRS).
  c / cxx / sh        ATF_TESTS_C, ATF_TESTS_CXX, ATF_TESTS_SH (sources <name>.c / .cc / .sh next to the Makefile)
  netbsd_c / netbsd_sh NETBSD_ATF_TESTS_C / _SH (sources t_<name minus _test>.c / .sh of contrib/netbsd-tests/<netbsd_dir>; libnetbsd is
                      linked, -I lib/libnetbsd -I contrib/netbsd-tests added, as netbsd-tests.test.mk does)
  tap / plain / plain_cxx         TAP_TESTS_C, PLAIN_TESTS_C (a tap_test_program / plain_test_program line, no ATF libraries)
  extra_srcs          more srcs of every program (header filegroups)
  features / static   cc_binary features; static links -static against the static ATF archives
  c_x86 / netbsd_c_x86 programs only built (and listed) for amd64
  progs / progs_nb    PROGS (sources of the netbsd directory when progs_nb): helper programs installed beside the tests (BINDIR=${TESTSDIR}); not in the Kyuafile
  libadd              LIBADD.<test> as {test: [lib names]} ("*" for every program of the directory); lib names map to the shared objects
                      of _SO below
  copts / ldopts      CFLAGS / LDFLAGS (all programs), per_copts / per_ldopts {program: [...]} for CFLAGS.<t>, LDFLAGS.<t>
  srcs                SRCS.<t> {program: [files]} (relative to the directory, or to the netbsd directory for netbsd_c; labels as they are)
  metadata            TEST_METADATA.<t> {program: ['is_exclusive="true"']} written into the Kyuafile
  sed                 ATF_TESTS_SH_SED_<t> {script: [sed args]}
  subdirs             TESTS_SUBDIRS in Makefile order (their Kyuafile is included)
  cxxstd              CXXSTD.<t> {program: "c++20"}
Returns the list of target names it defined.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")
load("//lib/libc++:cxx.bzl", "cxx_link")

_ATF_C = "//lib/atf/libatf-c:libprivateatf-c.so.1"
_ATF_CXX = "//lib/atf/libatf-c++:libprivateatf-c++.so.2"
_ATF_HDR = ["//lib/atf/libatf-c:atf-c_headers"]
_ATF_CXX_HDR = ["//lib/atf/libatf-c++:atf-c++_headers"]

# LIBADD name -> shared object; hdrs: header-only targets of the libraries that ship headers outside the base include set.
_SO = {
    "m": "//lib/msun:libm.so.5",
    "pthread": "//lib/libthr:libthr.so.3",
    "util": "//lib/libutil:libutil.so.10",
    "md": "//lib/libmd:libmd.so.7",
    "rt": "//lib/librt:librt.so.1",
    "sys": "//lib/libsys:libsys.so.7",
    "crypto": "//secure/lib/libcrypto:libcrypto.so.35",
    "ssl": "//secure/lib/libssl:libssl.so.35",
    "crypt": "//lib/libcrypt:libcrypt.so.5",
    "cam": "//lib/libcam:libcam.so.7",
    "kvm": "//lib/libkvm:libkvm.so.7",
    "execinfo": "//lib/libexecinfo:libexecinfo.so.1",
    "sbuf": "//lib/libsbuf:libsbuf.so.6",
    "nv": "//lib/libnv:libnv.so.1",
    "regex": "//lib/libregex:libregex.so.1",
    "sysdecode": "//lib/libsysdecode:libsysdecode.so.5",
    "elf": "//lib/libelf:libelf.so.2",
    "geom": "//lib/libgeom:libgeom.so.5",
    "rpcsvc": "//lib/librpcsvc:librpcsvc.so.5",
    "dl": "//lib/libdl:libdl.so.1",
    "BlocksRuntime": "//lib/libblocksruntime:libBlocksRuntime.so.0",
    "casper": "//lib/libcasper/libcasper:libcasper.so.1",
    "cap_dns": "//lib/libcasper/services/cap_dns:libcap_dns.so.2",
    "cap_fileargs": "//lib/libcasper/services/cap_fileargs:libcap_fileargs.so.1",
    "cap_grp": "//lib/libcasper/services/cap_grp:libcap_grp.so.1",
    "cap_net": "//lib/libcasper/services/cap_net:libcap_net.so.1",
    "cap_netdb": "//lib/libcasper/services/cap_netdb:libcap_netdb.so.1",
    "cap_pwd": "//lib/libcasper/services/cap_pwd:libcap_pwd.so.1",
    "cap_sysctl": "//lib/libcasper/services/cap_sysctl:libcap_sysctl.so.2",
    "archive": "//lib/libarchive:libarchive.so.7",
    "xo": "//lib/libxo/libxo:libxo.so.0",
    "proc": "//lib/libproc:libproc.so.5",
    "rtld_db": "//lib/librtld_db:librtld_db.so.2",
    "be": "//lib/libbe:libbe.so.1",
    "bsnmp": "//lib/libbsnmp/libbsnmp:libbsnmp.so.7",
    "z": "//lib/libz:libz.so.6",
    "gtest": "//lib/googletest/gtest:libprivategtest.so.0",
    "gtest_main": "//lib/googletest/gtest_main:libprivategtest_main.so.0",
}
_HDR = {
    "util": "//lib/libutil:util_headers",
    "md": "//lib/libmd:md_headers",
    "nv": "//lib/libnv:nv_headers",
    "xo": "//lib/libxo/libxo:xo_headers",
    "crypt": "//lib/libcrypt:crypt_headers",
    "kvm": "//lib/libkvm:kvm_headers",
    "casper": "//lib/libcasper/libcasper:casper_headers",
    "cap_grp": "//lib/libcasper/services/cap_grp:cap_grp_headers",
    "cap_pwd": "//lib/libcasper/services/cap_pwd:cap_pwd_headers",
}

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

def _kyuafile_impl(ctx):
    out = ctx.actions.declare_file(ctx.attr.out)
    lines = ["-- Automatically generated by bsd.test.mk.", "", "syntax(2)", "", 'test_suite("FreeBSD")', ""]
    ts = sorted([t.split("|", 2) for t in ctx.attr.tests], key = lambda x: x[1])
    for kind, name, meta in ts:
        lines.append('%s_test_program{name="%s"%s}' % (kind, name, (", " + meta) if meta else ""))
    for s in ctx.attr.subdirs:
        lines.append('include("%s/Kyuafile")' % s)
    ctx.actions.write(out, "\n".join(lines) + "\n")
    return [DefaultInfo(files = depset([out]))]

kyuafile = rule(
    implementation = _kyuafile_impl,
    attrs = {
        "out": attr.string(mandatory = True),
        "tests": attr.string_list(),
        "subdirs": attr.string_list(),
    },
)

def _tree_impl(ctx):
    out = ctx.actions.declare_directory(ctx.label.name)
    pkg = ctx.label.package + "/"
    cmds = ["mkdir -p " + out.path]
    inputs = []
    for f in ctx.files.srcs:
        rel = f.short_path[len(pkg):] if f.short_path.startswith(pkg) else f.short_path
        d = out.path + "/" + rel
        cmds.append("mkdir -p $(dirname %s) && cp -L %s %s" % (d, f.path, d))
        inputs.append(f)
    for i, ix in enumerate(ctx.attr.idx):
        f = ctx.files.files[int(ix)]
        d = out.path + "/" + ctx.attr.dests[i]
        cmds.append("mkdir -p $(dirname %s) && cp -L %s %s && chmod %s %s" % (d, f.path, d, ctx.attr.modes[i] or "644", d))
        inputs.append(f)
    for i, st in enumerate(ctx.files.subtrees):
        d = out.path + "/" + ctx.attr.subtree_dests[i]
        cmds.append("mkdir -p %s && cp -RL %s/. %s && chmod -R u+w %s" % (d, st.path, d, d))
        inputs.append(st)
    for i, l in enumerate(ctx.attr.links):
        d = out.path + "/" + l
        cmds.append("mkdir -p $(dirname %s) && ln -s %s %s" % (d, ctx.attr.link_targets[i], d))
    ctx.actions.run_shell(outputs = [out], inputs = inputs, command = "\n".join(cmds), mnemonic = "TestsTree")
    return [DefaultInfo(files = depset([out]))]

_tests_tree = rule(
    implementation = _tree_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = True),
        "files": attr.label_list(allow_files = True),
        "dests": attr.string_list(),
        "idx": attr.string_list(),
        "subtrees": attr.label_list(allow_files = True),
        "subtree_dests": attr.string_list(),
        "links": attr.string_list(),
        "link_targets": attr.string_list(),
        "modes": attr.string_list(),
    },
)

def test_files(dest, files, mode = None):
    """FILES installed beside the tests: a list of (install path, source label, mode) for tests_tree; dest is the install directory relative
    to the package, files are paths in the package or labels (mode 0o755 style value, or None for 0644)."""
    out = []
    for f in files:
        label, name = (f[0], f[1]) if type(f) == "tuple" else (f, f.split("/")[-1].split(":")[-1])
        out.append(((dest + "/" if dest else "") + name, label, "%o" % mode if mode else ""))
    return out

def tests_tree(name, srcs, files = [], symlinks = {}, subtrees = {}):
    """The /usr/tests subtree of this package as one directory artifact: every program, shared object and Kyuafile named in srcs (target
    names, by their path relative to the package) and every data file of files (test_files() results), as bsd.test.mk installs them."""
    uniq = []
    for f in files:
        if f[1] not in uniq:
            uniq.append(f[1])
    _tests_tree(
        name = name,
        srcs = [":" + s for s in srcs if not s.startswith("x86:")] + (select({
            "@platforms//cpu:x86_64": [":" + s[4:] for s in srcs if s.startswith("x86:")],
            "//conditions:default": [],
        }) if [s for s in srcs if s.startswith("x86:")] else []),
        files = uniq,
        idx = [str(uniq.index(f[1])) for f in files],
        subtrees = list(subtrees.values()),
        subtree_dests = list(subtrees.keys()),
        links = list(symlinks.keys()),
        link_targets = [symlinks[k] for k in symlinks],
        dests = [f[0] for f in files],
        modes = [f[2] for f in files],
        visibility = ["//visibility:public"],
    )

def _text_impl(ctx):
    out = ctx.actions.declare_file(ctx.attr.out)
    ctx.actions.write(out, ctx.attr.text)
    return [DefaultInfo(files = depset([out]))]

_text = rule(implementation = _text_impl, attrs = {"out": attr.string(mandatory = True), "text": attr.string()})

def test_text(name, text):
    """A generated data file of the tests directory (the Makefile writes it with echo), called <name>."""
    _text(name = name, out = name, text = text, visibility = ["//visibility:public"])

def _q(s):
    return "'" + s.replace("'", "'\\''") + "'"

_NB = "//contrib/netbsd-tests:"

def atf_tests(
        dir,
        c = [],
        cxx = [],
        sh = [],
        netbsd_c = [],
        netbsd_sh = [],
        tap = [],
        plain = [],
        plain_cxx = [],
        progs = [],
        netbsd_dir = None,
        libadd = {},
        copts = [],
        ldopts = [],
        per_copts = {},
        per_ldopts = {},
        srcs = {},
        metadata = {},
        sed = {},
        subdirs = [],
        cxxstd = {},
        deps = [],
        progs_nb = False,
        extra_srcs = [],
        features = [],
        static = False,
        c_x86 = [],
        netbsd_c_x86 = [],
        kyua = True):
    prefix = (dir + "/") if dir else ""
    names = []
    kyua_lines = []
    nbhdr = [_NB + "headers"]
    lhdrs = native.glob([prefix + "*.h"], allow_empty = True)

    # some tests include a sibling .c file (stdbit-test-framework.c, memcmp_test.c): those are textual headers, not sources
    ltext = native.glob([prefix + "*.c"], allow_empty = True)
    cc_library(name = prefix + "textual", textual_hdrs = ltext + lhdrs, visibility = ["//visibility:public"])

    def libs_for(t, extra_first):
        ls = list(libadd.get("*", [])) + list(libadd.get(t, []))
        so = [_SO.get(l, l) for l in ls]
        hd = [_HDR[l] for l in ls if l in _HDR]
        return extra_first + so, hd

    def one(t, kind, is_nb, is_cxx, compat = []):
        if t in srcs:
            files = srcs[t]
        elif is_nb and kind == "helper":
            files = [t + ".c"]
        elif is_nb:
            files = ["t_" + (t[:-5] if t.endswith("_test") else t) + ".c"]
        else:
            files = [t + (".cc" if is_cxx else ".c")]
        sfiles = []
        for f in files:
            if f.startswith("//") or f.startswith(":"):
                sfiles.append(f)
            elif is_nb:
                sfiles.append(_NB + netbsd_dir + "/" + f)
            else:
                sfiles.append(prefix + f)
        atf = [] if kind in ("tap", "plain", "helper") else ([_ATF_CXX, _ATF_C] if is_cxx else [_ATF_C])
        if static:
            atf = [a.replace(".so.1", "_a").replace(".so.2", "_a") for a in atf]
        shared, hd = libs_for(t, atf)
        o = copts + per_copts.get(t, [])
        d = list(deps) + hd + ([] if kind in ("tap", "plain", "helper") else (_ATF_HDR + (_ATF_CXX_HDR if is_cxx else [])))
        if is_nb:
            if kind != "helper":
                o = o + ["-Ilib/libnetbsd", "-Icontrib/netbsd-tests"]
                if "//lib/libnetbsd:netbsd" not in d:
                    d.append("//lib/libnetbsd:netbsd")
            d.append(_NB + "textual")
            sfiles += nbhdr
        sfiles += extra_srcs
        d.append(":" + prefix + "textual")
        if is_cxx and [f for f in sfiles if f.endswith((".cc", ".cpp", ".cxx"))]:
            o = o + ["-std=" + cxxstd.get(t, "gnu++20")]
        if is_cxx and static:
            lo, inputs = shared_link(shared)
            lo = lo + ["-static", "-lc++", "-lcxxrt", "-lm"]
        elif is_cxx:
            lo, inputs = cxx_link(shared)
        elif static:
            lo, inputs = shared_link(shared)
            lo = lo + ["-static"]
        else:
            lo, inputs = shared_link(shared)
        cc_binary(
            name = prefix + t,
            srcs = sfiles,
            copts = o,
            deps = d,
            linkopts = lo + list(ldopts) + list(per_ldopts.get(t, [])),
            additional_linker_inputs = inputs,
            features = features,
            target_compatible_with = compat,
            visibility = ["//visibility:public"],
        )
        names.append(("x86:" if compat else "") + prefix + t)
        kyua_lines.append((t, kind, t))

    for t in c:
        one(t, "atf", False, False)
    for t in c_x86:
        one(t, "atf", False, False, ["@platforms//cpu:x86_64"])
    for t in netbsd_c_x86:
        one(t, "atf", True, False, ["@platforms//cpu:x86_64"])
    for t in cxx:
        one(t, "atf", False, True)
    for t in netbsd_c:
        one(t, "atf", True, False)
    for t in tap:
        one(t, "tap", False, False)
    for t in plain:
        one(t, "plain", False, False)
    for t in plain_cxx:
        one(t, "plain", False, True)
    for t in progs:
        # PROGS: installed beside the tests, not listed in the Kyuafile
        one(t, "helper", progs_nb, False)
        kyua_lines.pop()

    for t in sh + netbsd_sh:
        src = ("t_" + (t[:-5] if t.endswith("_test") else t) + ".sh") if t in netbsd_sh else t + ".sh"
        if t in srcs:
            src = srcs[t][0]
        label = src if (src.startswith(":") or src.startswith("//")) else ((_NB + netbsd_dir + "/" + src) if t in netbsd_sh else (prefix + src))
        args = " ".join([_q(a) for a in sed.get(t, [])])
        _atf_sh_rule(name = prefix + t, src = label, out = prefix + t, sed = args, visibility = ["//visibility:public"])
        names.append(prefix + t)
        kyua_lines.append((t, "atf", t))

    all_lines = []
    x86_lines = []
    for (t, kind, _n) in kyua_lines:
        meta = ", ".join(metadata.get(t, []))
        (x86_lines if (t in c_x86 or t in netbsd_c_x86) else all_lines).append("%s|%s|%s" % (kind, t, meta))
    if kyua:
        kyuafile(name = prefix + "Kyuafile", out = prefix + "Kyuafile", tests = all_lines + (select({"@platforms//cpu:x86_64": x86_lines, "//conditions:default": []}) if x86_lines else []), subdirs = subdirs)
        names.append(prefix + "Kyuafile")
    return names

def _atf_sh_impl(ctx):
    out = ctx.actions.declare_file(ctx.attr.out)
    src = ctx.file.src
    cmd = "(echo '#! /usr/libexec/atf-sh'; %s) > %s; chmod +x %s" % (
        ("sed %s %s" % (ctx.attr.sed, src.path)) if ctx.attr.sed else ("cat " + src.path),
        out.path,
        out.path,
    )
    ctx.actions.run_shell(outputs = [out], inputs = [src], command = cmd, mnemonic = "AtfSh")
    return [DefaultInfo(files = depset([out]))]

_atf_sh_rule = rule(
    implementation = _atf_sh_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.string(mandatory = True),
        "sed": attr.string(),
    },
)
