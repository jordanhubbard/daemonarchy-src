"""Compile and link settings shared by the LLVM libraries and programs of lib/clang and usr.bin/clang (BAZEL-001).

Read by hand from lib/clang/llvm.pre.mk, llvm.build.mk, usr.bin/clang/Makefile.inc and llvm.prog.mk; no make is run.
"""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")
load("//lib/libc++:cxx.bzl", "cxx_link")

LLVM_HDRS = ["//lib/clang:hdrs"]

# llvm.build.mk CFLAGS: -I lib/clang/include -I llvm/include, the __STDC_* macros, HAVE_VCS_VERSION_INC, NDEBUG (MK_LLVM_ASSERTIONS=no),
# the enabled targets (MK_LLVM_TARGET_*: AArch64, ARM, PowerPC, RISCV, X86; BPF and LoongArch are off) and -ffunction-sections
# -fdata-sections. The triple macros follow TARGET_ARCH (llvm.build.mk) and OS_REVISION 16; DEFAULT_SYSROOT is "" (no TOOLS_PREFIX).
LLVM_COPTS = [
    "-I", "lib/clang/include",
    "-I", "contrib/llvm-project/llvm/include",
    "-D__STDC_CONSTANT_MACROS",
    "-D__STDC_FORMAT_MACROS",
    "-D__STDC_LIMIT_MACROS",
    "-DHAVE_VCS_VERSION_INC",
    "-DNDEBUG",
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
        "-DLLVM_DEFAULT_TARGET_TRIPLE=\\\"aarch64-unknown-freebsd16\\\"",
        "-DLLVM_HOST_TRIPLE=\\\"aarch64-unknown-freebsd16\\\"",
        "-DLLVM_NATIVE_ARCH=AArch64",
        "-DLLVM_NATIVE_ASMPARSER=LLVMInitializeAArch64AsmParser",
        "-DLLVM_NATIVE_ASMPRINTER=LLVMInitializeAArch64AsmPrinter",
        "-DLLVM_NATIVE_DISASSEMBLER=LLVMInitializeAArch64Disassembler",
        "-DLLVM_NATIVE_TARGET=LLVMInitializeAArch64Target",
        "-DLLVM_NATIVE_TARGETINFO=LLVMInitializeAArch64TargetInfo",
        "-DLLVM_NATIVE_TARGETMC=LLVMInitializeAArch64TargetMC",
    ],
    "//conditions:default": [
        "-DLLVM_DEFAULT_TARGET_TRIPLE=\\\"x86_64-unknown-freebsd16\\\"",
        "-DLLVM_HOST_TRIPLE=\\\"x86_64-unknown-freebsd16\\\"",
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
