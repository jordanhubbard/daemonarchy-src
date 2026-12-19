"""A C toolchain for FreeBSD base-system programs (BAZEL-001).

It drives clang as a C compiler and linker, links only libc by default (no libc++, no
libcxxrt), builds position-independent executables and hardens them the way bsd.prog.mk does.
C++ components get their own toolchain later. The compiler is the host clang for now; its identity is part of the
ABI fingerprint (//sysroot:fingerprint).

With hermetic = True (--//sysroot:hermetic) compile actions use -nostdinc and the headers of @freebsd_sysroot (staged from
this tree, sysroot/repo.bzl) plus the compiler's own headers, not the host's /usr/include.
"""

load("@rules_cc//cc:cc_toolchain_config_lib.bzl", "feature", "flag_group", "flag_set", "tool_path")
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")
load("@rules_cc//cc/toolchains:cc_toolchain_config_info.bzl", "CcToolchainConfigInfo")

_ALL_COMPILE = [
    "assemble",
    "preprocess-assemble",
    "c-compile",
    "c++-compile",
    "c++-header-parsing",
    "c++-module-compile",
    "c++-module-codegen",
]
_CXX_COMPILE = ["c++-compile", "c++-header-parsing", "c++-module-compile", "c++-module-codegen"]
_INSTALLED_SUBDIRS = ["infiniband", "edit", "rpcsvc", "dev/filemon"]
_ALL_LINK = ["c++-link-executable", "c++-link-dynamic-library", "c++-link-nodeps-dynamic-library"]

def _impl(ctx):
    cc = ctx.attr.cc
    if ctx.attr.native_cc:
        cc = "native_cc.sh"  # toolchain/native_cc.sh, which runs the clang staged by native_cc_tools
    tool_paths = [
        tool_path(name = "gcc", path = cc),
        tool_path(name = "ld", path = cc),
        tool_path(name = "ar", path = ctx.attr.ar),
        tool_path(name = "cpp", path = cc),
        tool_path(name = "gcov", path = "/bin/false"),
        tool_path(name = "nm", path = ctx.attr.nm),
        tool_path(name = "objdump", path = ctx.attr.objdump),
        tool_path(name = "strip", path = ctx.attr.strip),
    ]
    hermetic_flags = []
    hermetic_cxx_flags = []
    if ctx.attr.hermetic:
        # libc++'s headers come before the compiler's and the C library's, as clang orders them for the host.
        hermetic_cxx_flags = ["-isystem", ctx.file.sysroot_root.dirname + "/include/c++/v1"]
        hermetic_flags = [
            "-nostdinc",
            "-isystem",
            ctx.file.compiler_root.dirname + "/include",
            "-isystem",
            ctx.file.sysroot_root.dirname + "/include",
        ]
        if ctx.file.gen_include:
            hermetic_flags += ["-isystem", ctx.file.gen_include.path]

        # Makefiles that put an installed include subdirectory on the path with -I${INCLUDEDIR}/<dir> (ofed, ntp's libedit,
        # librpcsvc, bmake's filemon): the same directories of the sysroot, searched last.
        for sub in _INSTALLED_SUBDIRS:
            hermetic_flags += ["-idirafter", ctx.file.sysroot_root.dirname + "/include/" + sub]
        if ctx.file.gen_include:
            hermetic_flags += ["-idirafter", ctx.file.gen_include.path + "/rpcsvc"]
    link_sysroot_flags = []
    if ctx.file.lib_sysroot:
        link_sysroot_flags = ["--sysroot=" + ctx.file.lib_sysroot.path]
    if not ctx.attr.hermetic:
        # The same installed subdirectories of the host, for builds with --//sysroot:hermetic=false.
        hermetic_flags = []
        for sub in _INSTALLED_SUBDIRS:
            hermetic_flags += ["-idirafter", "/usr/include/" + sub]
    features = [
        feature(
            name = "freebsd_hermetic_link",
            enabled = bool(link_sysroot_flags),
            flag_sets = [flag_set(
                actions = _ALL_LINK,
                flag_groups = [flag_group(flags = link_sysroot_flags)] if link_sysroot_flags else [],
            )],
        ),
        feature(
            name = "freebsd_hermetic_sysroot_cxx",
            enabled = ctx.attr.hermetic,
            flag_sets = [flag_set(
                actions = _CXX_COMPILE,
                flag_groups = [flag_group(flags = hermetic_cxx_flags)] if hermetic_cxx_flags else [],
            )],
        ),
        feature(
            name = "freebsd_hermetic_sysroot",
            enabled = True,
            flag_sets = [flag_set(
                actions = _ALL_COMPILE,
                flag_groups = [flag_group(flags = hermetic_flags)] if hermetic_flags else [],
            )],
        ),
        feature(
            name = "freebsd_compile_flags",
            enabled = True,
            flag_sets = [flag_set(
                actions = _ALL_COMPILE,
                flag_groups = [flag_group(flags = ctx.attr.copts)],
            )],
        ),
        feature(name = "supports_pic", enabled = True),
        feature(
            name = "pic",
            enabled = True,
            flag_sets = [flag_set(
                actions = _ALL_COMPILE,
                flag_groups = [flag_group(flags = ["-fPIC"], expand_if_available = "pic")],
            )],
        ),
        feature(
            name = "freebsd_exe_link_flags",
            enabled = True,
            flag_sets = [flag_set(
                actions = ["c++-link-executable"],
                flag_groups = [flag_group(flags = ctx.attr.exe_linkopts)],
            )],
        ),
        feature(
            name = "freebsd_link_flags",
            enabled = True,
            flag_sets = [flag_set(
                actions = _ALL_LINK,
                flag_groups = [flag_group(flags = ctx.attr.linkopts)],
            )],
        ),
    ]
    return cc_common.create_cc_toolchain_config_info(
        ctx = ctx,
        features = features,
        toolchain_identifier = "freebsd-c-" + ctx.attr.cpu,
        host_system_name = "freebsd",
        target_system_name = "freebsd",
        target_cpu = ctx.attr.cpu,
        target_libc = "freebsd",
        compiler = "clang",
        abi_version = "unknown",
        abi_libc_version = "unknown",
        tool_paths = tool_paths,
        cxx_builtin_include_directories = [] if ctx.attr.hermetic else ctx.attr.include_dirs,
    )

freebsd_cc_toolchain_config = rule(
    implementation = _impl,
    attrs = {
        "cc": attr.string(default = "/usr/bin/cc"),
        "native_cc": attr.bool(default = False),
        "ar": attr.string(default = "/usr/bin/ar"),
        "nm": attr.string(default = "/usr/bin/nm"),
        "objdump": attr.string(default = "/usr/bin/objdump"),
        "strip": attr.string(default = "/usr/bin/strip"),
        "cpu": attr.string(default = "x86_64"),
        "copts": attr.string_list(),
        "linkopts": attr.string_list(),
        "exe_linkopts": attr.string_list(),
        "include_dirs": attr.string_list(),
        "hermetic": attr.bool(default = False),
        "sysroot_root": attr.label(allow_single_file = True),
        "compiler_root": attr.label(allow_single_file = True),
        "gen_include": attr.label(allow_single_file = True),
        "lib_sysroot": attr.label(allow_single_file = True),
    },
    provides = [CcToolchainConfigInfo],
)
