"""Compile and link settings shared by the LLVM libraries and programs of lib/clang and usr.bin/clang (BAZEL-001).

Read by hand from lib/clang/llvm.pre.mk, llvm.build.mk, usr.bin/clang/Makefile.inc and llvm.prog.mk; no make is run.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//lib/libc++:cxx.bzl", "cxx_link")

LLVM_HDRS = ["//lib/clang:hdrs"]

# llvm.build.mk CFLAGS: -I lib/clang/include -I llvm/include, the __STDC_* macros, HAVE_VCS_VERSION_INC (MK_LLVM_ASSERTIONS is on by default, so no NDEBUG),
# the enabled targets (MK_LLVM_TARGET_*: AArch64, ARM, PowerPC, RISCV, X86; BPF and LoongArch are off) and -ffunction-sections
# -fdata-sections. The triple macros follow TARGET_ARCH (llvm.build.mk) and OS_REVISION 16.0; DEFAULT_SYSROOT is "" (no TOOLS_PREFIX).
LLVM_COPTS = [
    "-I", "lib/clang/include",
    "-I", "contrib/llvm-project/llvm/include",
    "-D__STDC_CONSTANT_MACROS",
    "-D__STDC_FORMAT_MACROS",
    "-D__STDC_LIMIT_MACROS",
    "-DHAVE_VCS_VERSION_INC",
    "-DLLVM_TARGET_ENABLE_AARCH64",
    "-DLLVM_TARGET_ENABLE_ARM",
    "-DLLVM_TARGET_ENABLE_POWERPC",
    "-DLLVM_TARGET_ENABLE_RISCV",
    "-DLLVM_TARGET_ENABLE_X86",
    "-DDEFAULT_SYSROOT=\\\"\\\"",
    "-ffunction-sections",
    "-fdata-sections",
    "-w",
] + select({
    "@platforms//cpu:aarch64": [
        "-DLLVM_DEFAULT_TARGET_TRIPLE=\\\"aarch64-unknown-freebsd16.0\\\"",
        "-DLLVM_HOST_TRIPLE=\\\"aarch64-unknown-freebsd16.0\\\"",
        "-DLLVM_NATIVE_ARCH=AArch64",
        "-DLLVM_NATIVE_ASMPARSER=LLVMInitializeAArch64AsmParser",
        "-DLLVM_NATIVE_ASMPRINTER=LLVMInitializeAArch64AsmPrinter",
        "-DLLVM_NATIVE_DISASSEMBLER=LLVMInitializeAArch64Disassembler",
        "-DLLVM_NATIVE_TARGET=LLVMInitializeAArch64Target",
        "-DLLVM_NATIVE_TARGETINFO=LLVMInitializeAArch64TargetInfo",
        "-DLLVM_NATIVE_TARGETMC=LLVMInitializeAArch64TargetMC",
    ],
    "//conditions:default": [
        "-DLLVM_DEFAULT_TARGET_TRIPLE=\\\"x86_64-unknown-freebsd16.0\\\"",
        "-DLLVM_HOST_TRIPLE=\\\"x86_64-unknown-freebsd16.0\\\"",
        "-DLLVM_NATIVE_ARCH=X86",
        "-DLLVM_NATIVE_ASMPARSER=LLVMInitializeX86AsmParser",
        "-DLLVM_NATIVE_ASMPRINTER=LLVMInitializeX86AsmPrinter",
        "-DLLVM_NATIVE_DISASSEMBLER=LLVMInitializeX86Disassembler",
        "-DLLVM_NATIVE_TARGET=LLVMInitializeX86Target",
        "-DLLVM_NATIVE_TARGETINFO=LLVMInitializeX86TargetInfo",
        "-DLLVM_NATIVE_TARGETMC=LLVMInitializeX86TargetMC",
    ],
})

# clang.pre.mk and clang.build.mk: -I clang/include and, with MK_CLANG_FULL (the default), the static analyzer.
CLANG_COPTS = ["-I", "contrib/llvm-project/clang/include", "-DCLANG_ENABLE_STATIC_ANALYZER"]

# CXXSTD=c++17, -fno-exceptions -fno-rtti -fvisibility-inlines-hidden -stdlib=libc++ (CXXFLAGS of llvm.build.mk).
LLVM_CXXOPTS = ["-std=c++17", "-fno-exceptions", "-fno-rtti", "-fvisibility-inlines-hidden", "-stdlib=libc++"]

# --gc-sections (LDFLAGS of llvm.build.mk).
LLVM_LINKOPTS = ["-Wl,--gc-sections"]

def llvm_lib(name, srcs, deps = [], copts = [], hdrs = [], **kw):
    """An LLVM library of lib/clang: the sources are labels under //contrib/llvm-project."""
    cc_library(
        name = name,
        srcs = srcs + hdrs,
        copts = LLVM_COPTS + copts,
        cxxopts = LLVM_CXXOPTS,
        deps = deps + LLVM_HDRS,
        alwayslink = True,
        **kw
    )

# LIBADD of llvm.prog.mk for the installed programs: execinfo, tinfow and pthread (libthr), then the C++ runtime from cxx_link.
LLVM_SYSLIBS = [
    "//lib/libexecinfo:libexecinfo.so.1",
    "//lib/ncurses/tinfo:libtinfow.so.9",
    "//lib/libthr:libthr.so.3",
]

def llvm_tool(name, srcs, deps = [], copts = [], extra_shared = [], **kw):
    """A program of usr.bin/clang linked as llvm.prog.mk does; the sources are labels under //contrib/llvm-project."""
    link = cxx_link(extra = LLVM_SYSLIBS + extra_shared)
    cc_binary(
        name = name,
        srcs = srcs,
        copts = LLVM_COPTS + copts,
        cxxopts = LLVM_CXXOPTS,
        linkopts = LLVM_LINKOPTS + link[0],
        additional_linker_inputs = link[1],
        deps = deps + LLVM_HDRS,
        **kw
    )

def llvm_tblgen_incs(entries, tool, tdroot, tdsrcs, name = "gen_hdrs", extra_deps = []):
    """The headers the Makefile's tablegen rules make, as genrules, and a header library for the package's object directory.

    entries are (out, td, args, incs): td and incs are paths under tdroot (the source directory of the project); each rule is
    $(tool) args -I incs... -o out td, run in the execution root as the Makefile runs it from the object directory.
    """
    outs = []
    for out, td, args, incs in entries:
        n = out.replace("/", "_").replace(".", "_")
        native.genrule(
            name = n,
            srcs = tdsrcs,
            outs = [out],
            tools = [tool],
            cmd = "$(location %s) %s %s -o $@ %s/%s" % (tool, " ".join(args), " ".join(["-I %s/%s" % (tdroot, i) for i in incs]), tdroot, td),
        )
        outs.append(out)
    cc_library(
        name = name,
        textual_hdrs = outs,
        includes = ["."],
        deps = extra_deps,
        visibility = ["//visibility:public"],
    )

# libraries linked into the installed LLVM programs after the private LLVM libraries: LIBADD z, zstd (llvm.prog.mk, clang.prog.mk).
LLVM_ZLIBS = ["//lib/libz:libz.so.6", "//lib/libzstd:libprivatezstd.so.5"]
LLVM_SO = "//lib/clang/libllvm:libprivatellvm.so.21"
CLANG_SO = "//lib/clang/libclang:libprivateclang.so.21"

def llvm_prog(name, srcs, kind = "llvm", gen = [], gen_root = "", gen_extra_incs = [], copts = [], deps = [], hdrs = [], extra_shared = [], **kw):
    """A program of usr.bin/clang as the non-bootstrap llvm.prog.mk / clang.prog.mk build it: linked against the private LLVM
    (and Clang) shared libraries, libz, libprivatezstd, execinfo, tinfow (llvm.prog.mk) or ncursesw (clang.prog.mk) and pthread.

    kind is "llvm", "clang", "lld" or "lldb". srcs are labels. gen lists (output, .td path under gen_root) options headers made with
    llvm-tblgen -gen-opt-parser-defs -I llvm/include (plus gen_extra_incs), written to the package's object directory, which is
    on the include path as the Makefile's -I${.OBJDIR}.
    """
    outs = []
    for out, td in gen:
        native.genrule(
            name = out.replace("/", "_").replace(".", "_"),
            srcs = ["//contrib/llvm-project/llvm:td_files", "//contrib/llvm-project/clang:td_files", "//contrib/llvm-project/lld:td_files", "//contrib/llvm-project/lldb:td_files"],
            outs = [out],
            tools = ["//usr.bin/clang/llvm-tblgen:llvm-tblgen"],
            cmd = "$(location //usr.bin/clang/llvm-tblgen:llvm-tblgen) -gen-opt-parser-defs -I contrib/llvm-project/llvm/include %s -o $@ %s/%s" % (" ".join(["-I " + i for i in gen_extra_incs]), gen_root, td),
        )
        outs.append(out)
    extra = ["-I", "$(BINDIR)/" + native.package_name()]
    prog_deps = ["//lib/clang/libllvm:gen_hdrs", "//lib/clang/libllvm:llvm_CodeGen_GenVT_inc_hdrs"] + LLVM_HDRS
    libs = [LLVM_SO]
    sys = ["//lib/libexecinfo:libexecinfo.so.1", "//lib/ncurses/tinfo:libtinfow.so.9", "//lib/libthr:libthr.so.3"]
    cx = []
    if kind == "clang":
        extra += CLANG_COPTS
        prog_deps += ["//lib/clang/libclang:gen_hdrs", "//lib/clang/libclang:gen_opts_hdrs", "//lib/clang:clang_hdrs"]
        libs = [CLANG_SO, LLVM_SO]
        sys = ["//lib/libexecinfo:libexecinfo.so.1", "//lib/ncurses/ncurses:libncursesw.so.9", "//lib/libthr:libthr.so.3"]
    pre_z = []
    if kind == "lldb":
        # lldb.pre.mk, clang.build.mk: the Clang flags; LIBDEPS lldb clang llvm, then LIBADD tinfow edit execinfo kvm lua lzma ncursesw panelw pthread z zstd.
        extra += CLANG_COPTS
        prog_deps += ["//lib/clang/libclang:gen_hdrs", "//lib/clang/libclang:gen_opts_hdrs", "//lib/clang:clang_hdrs", "//lib/clang/liblldb:gen_hdrs", "//contrib/llvm-project/lldb:hdrs", "//lib/liblua:lua"]
        libs = ["//lib/clang/liblldb:libprivatelldb.so.21", CLANG_SO, LLVM_SO]
        pre_z = ["//lib/ncurses/tinfo:libtinfow.so.9", "//lib/libedit:libedit.so.8", "//lib/libexecinfo:libexecinfo.so.1"] + (["//lib/libkvm:libkvm.so.7"] if name == "lldb" else []) + ["//lib/msun:libm.so.5", "//lib/liblzma:liblzma.so.5", "//lib/ncurses/ncurses:libncursesw.so.9", "//lib/ncurses/panel:libpanelw.so.6"]
        sys = ["//lib/libthr:libthr.so.3"]
    if kind == "lld":
        extra += ["-I", "contrib/llvm-project/lld/ELF", "-I", "contrib/llvm-project/lld/include", "-I", "sys/contrib/zstd/lib"]
        prog_deps += ["//lib/clang/libllvm:zstd_hdrs", "//contrib/llvm-project/lld:hdrs"]
    link = cxx_link(extra = libs + pre_z + LLVM_ZLIBS + sys + extra_shared, gcc_s = False)
    cc_binary(
        name = name,
        srcs = srcs + outs + hdrs,
        copts = LLVM_COPTS + extra + copts,
        cxxopts = LLVM_CXXOPTS,
        linkopts = LLVM_LINKOPTS + link[0],
        additional_linker_inputs = link[1],
        deps = prog_deps + deps,
        **kw
    )
