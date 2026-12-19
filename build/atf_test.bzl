"""Native Bazel model of bsd.test.mk (share/mk/{atf,plain,tap,suite}.test.mk) for the test directories outside lib/*/tests.

atf_tests() is one tests directory as its Makefile declares it. For each test it produces the file bsd.test.mk would install under testsdir (/usr/tests/...):

  ATF_TESTS_SH / NETBSD_ATF_TESTS_SH   sh={name: src}       "#! /usr/libexec/atf-sh" + source (ATF_TESTS_SH_SED_<name> -> sed)
  ATF_TESTS_KSH93                      ksh93={name: src}    "#! /usr/libexec/atf-sh -s/usr/local/bin/ksh93" + source
  PLAIN_TESTS_SH                       plain_sh={name: src} the source with no interpreter line
  TAP_TESTS_SH                         tap_sh={name: src}   the source with no interpreter line
  ATF_TESTS_C / _CXX                   c / cxx = {name: srcs}  program linked with libprivateatf-c (and libprivateatf-c++), as atf.test.mk LDADD_atf_c
  PLAIN_TESTS_C / TAP_TESTS_C (_CXX)   plain_c / tap_c / plain_cxx / tap_cxx
  PROGS                                progs={name: srcs}   helper programs installed in the same directory
  ${PACKAGE}FILES                      files=[...]          data installed next to the tests
and the Kyuafile suite.test.mk generates (KYUAFILE=auto), listing _TESTS sorted, with TEST_METADATA words, then include() of each TESTS_SUBDIRS.

Targets in the package: one per test or helper (the installed name), :Kyuafile, :data (the files), :install (everything installed in testsdir),
and <name>_run for each test (a Bazel test that runs every test case with the program's own -l / -r interface; tag manual when the test needs
root, jails, devices, kernel modules, a network or the ZFS stack, so that //... only builds it).

Per-test settings, in per = {name: {"copts": [...], "shared": [...], "linkopts": [...], "deps": [...], "srcs": [...]}}: the shared objects are labels
(:lib*.so.N by path, linked as shared_link does), copts/linkopts are CFLAGS.<name>/LDFLAGS.<name>. Keys "*" applies to every compiled test.
"""

load("@bazel_skylib//rules:write_file.bzl", "write_file")
load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//build:lib.bzl", "shared_link")

_CPU = {"x86_64": "@platforms//cpu:x86_64", "aarch64": "@platforms//cpu:aarch64"}

def _tc(cpu):
    return [_CPU[cpu]] if cpu else []

def test_prog(name, srcs, copts = [], shared = [], deps = [], linkopts = [], cpu = None):
    # build/ltest.bzl test_prog, with the target_compatible_with the architecture-specific tests need
    cc_binary(
        name = name,
        srcs = srcs,
        copts = copts,
        deps = deps,
        linkopts = shared_link(shared)[0] + linkopts,
        additional_linker_inputs = shared_link(shared)[1],
        target_compatible_with = _tc(cpu),
        visibility = ["//visibility:public"],
    )

ATF_C = "//lib/atf/libatf-c:libprivateatf-c.so.1"
ATF_CXX = "//lib/atf/libatf-c++:libprivateatf-c++.so.2"
ATF_HDRS = "//contrib/atf:atf_headers"

_RUN = """#!/bin/sh
# {kind} test {name}: run through the program's own interface; a case passes when it passes or is skipped.
prog="$TEST_SRCDIR/{ws}/{path}"
srcdir=$(dirname "$prog")
tmp="${{TEST_TMPDIR:-/tmp}}"
fail=0
n=0
case "{kind}" in
atf)
	cases=$("$prog" -s "$srcdir" -l | sed -n 's/^ident: //p')
	for c in $cases; do
		n=$((n + 1))
		mkdir -p "$tmp/w.$n"
		(cd "$tmp/w.$n" && "$prog" -s "$srcdir" -r "$tmp/r.$n" "$c" >"$tmp/o.$n" 2>&1)
		res=$(head -n 1 "$tmp/r.$n")
		case "$res" in
		passed*|skipped*) echo "$c: $res" ;;
		*) echo "$c: $res"; cat "$tmp/o.$n"; fail=1 ;;
		esac
	done
	;;
plain)
	(cd "$tmp" && "$prog") || fail=1
	;;
tap)
	out=$(cd "$tmp" && "$prog" 2>&1) || fail=1
	echo "$out"
	case "$out" in *"not ok"*) fail=1 ;; esac
	;;
esac
exit $fail
"""

def _run_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, _RUN.format(kind = ctx.attr.kind, name = ctx.attr.prog.label.name, ws = ctx.workspace_name, path = ctx.file.prog.short_path), is_executable = True)
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(files = [ctx.file.prog] + ctx.files.data))]

atf_run_test = rule(
    implementation = _run_impl,
    test = True,
    attrs = {
        "prog": attr.label(allow_single_file = True, mandatory = True),
        "data": attr.label_list(allow_files = True),
        "kind": attr.string(values = ["atf", "plain", "tap"], default = "atf"),
    },
)

def _script(name, src, head, sed, out = None, cpu = None):
    """The test script file installed as `name`: genrule output cannot be called name when the source has a similar label, so the file keeps its name."""
    cmd = "{ " + (("echo '" + head + "'; ") if head else "") + "cat $(SRCS)" + ((" | sed " + sed.replace("$", "$$")) if sed else "") + "; } > $@; chmod +x $@"
    native.genrule(name = "gen_" + name, srcs = [src], outs = [out or name], cmd = cmd, executable = True, target_compatible_with = _tc(cpu), message = "Generating test script " + name)

def _compiled(name, srcs, cxx, p, d, cpu = None):
    shared = list(p.get("shared", [])) + list(d.get("shared", []))
    copts = list(d.get("copts", [])) + list(p.get("copts", []))
    linkopts = list(d.get("linkopts", [])) + list(p.get("linkopts", []))
    deps = list(d.get("deps", [])) + list(p.get("deps", []))
    test_prog(
        name = name,
        srcs = p.get("srcs", srcs),
        copts = copts + (["-std=gnu++20"] if cxx else []),
        shared = shared,
        deps = deps,
        linkopts = linkopts,
        cpu = cpu,
    )

def _cpu_srcs(kinds, only, outs):
    # the architecture-specific tests are installed only where they exist
    r = {}
    for k in sorted(kinds.keys()):
        if only(k):
            r.setdefault(only(k), []).append(outs.get(k, k))
    if not r:
        return []
    return select(dict([(_CPU[c_], v) for c_, v in r.items()] + [("//conditions:default", [])]))

def atf_tests(
        testsdir,
        sh = {},
        ksh93 = {},
        plain_sh = {},
        tap_sh = {},
        c = {},
        cxx = {},
        plain_c = {},
        plain_cxx = {},
        tap_c = {},
        tap_cxx = {},
        pytest = {},
        scripts = {},
        atf_scripts = {},
        gen_data = {},
        perl = {},
        porch = {},
        progs = {},
        files = [],
        subdirs = [],
        sed = {},
        metadata = {},
        per = {},
        defaults = {},
        manual = [],
        all_manual = False,
        suite = "FreeBSD",
        kyuafile = True,
        extra_data = [],
        textual = [],
        cpu = None,
        cpu_only = {}):
    kinds = {}
    only = lambda n: cpu_only.get(n, cpu)
    if c or cxx or plain_c or plain_cxx or tap_c or tap_cxx or progs:
        # the private headers (and the .c files some tests include) beside the sources, which make finds in the source directory
        cc_library(
            name = "private_hdrs",
            textual_hdrs = native.glob(["*.h", "*.hpp", "*.inc", "*.subr"], allow_empty = True) + textual,
            includes = ["."],
        )
        defaults = dict(defaults)
        defaults["deps"] = list(defaults.get("deps", [])) + [":private_hdrs"]
    for n, src in sh.items():
        _script(n, src, "#! /usr/libexec/atf-sh", sed.get(n, ""), cpu = only(n))
        kinds[n] = "atf"
    for n, src in ksh93.items():
        _script(n, src, "#! /usr/libexec/atf-sh -s/usr/local/bin/ksh93", sed.get(n, ""), cpu = only(n))
        kinds[n] = "atf"
    for n, src in plain_sh.items():
        _script(n, src, "", sed.get(n, ""), cpu = only(n))
        kinds[n] = "plain"
    for n, src in tap_sh.items():
        _script(n, src, "", sed.get(n, ""), cpu = only(n))
        kinds[n] = "tap"
    outs = {}
    auto = {}
    for n, src in pytest.items():
        # ATF_TESTS_PYTEST: the script is built as <name>.xtmp and installed under the name without the last extension
        _script(n, src, "#! /usr/libexec/atf_pytest_wrapper -P /usr/tests", sed.get(n, ""), n + ".xtmp", only(n))
        kinds[n] = "atf"
        outs[n] = n + ".xtmp"
        auto[n] = ["required_programs=\"pytest\""]
    for n, src in perl.items():
        _script(n, src, "#! /usr/local/bin/perl", sed.get(n, ""), None, only(n))
        kinds[n] = "tap"
        auto[n] = ["required_programs=\"/usr/local/bin/perl\""]
    for n, src in porch.items():
        # PLAIN_TESTS_PORCH: the .orch script is installed under the name without the extension
        native.genrule(name = "gen_" + n, srcs = [src], outs = [n], cmd = "cp $< $@; chmod +x $@", executable = True)
        kinds[n] = "plain"
        auto[n] = ["required_programs=\"porch\""]
    for n, src in ksh93.items():
        auto[n] = ["required_programs=\"ksh93\""]
    for group, kind, cxx_, atf in [(c, "atf", False, True), (cxx, "atf", True, True), (plain_c, "plain", False, False), (plain_cxx, "plain", True, False), (tap_c, "tap", False, False), (tap_cxx, "tap", True, False)]:
        for n, srcs in group.items():
            p = per.get(n, {})
            d = dict(defaults)
            if atf:
                d = {k: v for k, v in defaults.items()}
                d["shared"] = list(defaults.get("shared", [])) + ([ATF_CXX] if cxx_ else []) + [ATF_C]
                d["deps"] = list(defaults.get("deps", [])) + [ATF_HDRS]
            _compiled(n, srcs, cxx_, p, d, only(n))
            kinds[n] = kind
    for n, srcs in progs.items():
        _compiled(n, srcs, False, per.get(n, {}), defaults, only(n))

    if kyuafile:
        head = ["-- Automatically generated by bsd.test.mk.", "", "syntax(2)", "", "test_suite(\"%s\")" % suite, ""]

        def _lines(cpu_):
            out = list(head)
            for n in sorted(kinds.keys()):
                if only(n) and only(n) != cpu_:
                    continue
                md = metadata.get(n, []) + auto.get(n, [])
                out.append("%s_test_program{name=\"%s\"%s}" % (kinds[n], n, "".join([", " + w for w in md])))
            sd = subdirs.get(cpu_, []) if type(subdirs) == "dict" else subdirs
            for s_ in sd:
                out.append("include(\"%s/Kyuafile\")" % s_)
            return out + [""]

        if cpu or cpu_only or type(subdirs) == "dict":
            content = select({
                "@platforms//cpu:x86_64": _lines("x86_64"),
                "@platforms//cpu:aarch64": _lines("aarch64"),
                "//conditions:default": _lines(None),
            })
        else:
            content = _lines(None)
        write_file(name = "gen_Kyuafile", out = "Kyuafile", content = content)

    for n, src in scripts.items():
        if src == n:
            continue  # the installed script is the source file itself
        native.genrule(name = "gen_" + n, srcs = [src], outs = [n], cmd = "cp $< $@; chmod +x $@", executable = True)
    for n, src in atf_scripts.items():
        _script(n, src, "#! /usr/libexec/atf-sh", "")
    gen = []
    for n, g in sorted(gen_data.items()):
        native.genrule(name = "gen_" + n, srcs = g.get("srcs", []), outs = [n], cmd = g["cmd"])
        gen.append(n)
    native.filegroup(name = "data", srcs = [f for f in files if f not in gen] + gen + extra_data, visibility = ["//visibility:public"])
    native.filegroup(
        name = "install",
        srcs = [outs.get(k, k) for k in sorted(kinds.keys()) if not only(k)] + sorted(progs.keys()) + sorted(scripts.keys()) + sorted(atf_scripts.keys()) + ([":Kyuafile"] if kyuafile else []) + [":data"] + _cpu_srcs(kinds, only, outs),
        visibility = ["//visibility:public"],
    )
    for n in sorted(kinds.keys()):
        atf_run_test(
            name = n + "_run",
            prog = ":" + outs.get(n, n),
            data = [":data"],
            kind = kinds[n],
            tags = ["ag-t2"] + (["manual"] if all_manual or n in manual else []),
            target_compatible_with = _tc(only(n)),
        )
