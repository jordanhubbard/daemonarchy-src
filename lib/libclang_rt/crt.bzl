"""The compiler-rt runtime libraries of lib/libclang_rt (BAZEL-001): static archives named libclang_rt.<name>-<CRTARCH>.a.

crt_archive(name = "asan", srcs = [...], archs = ["x86_64", "aarch64"]) defines :asan (the objects) and :libclang_rt.asan-<arch>.a for each
arch, which only builds on that CPU. Flags follow lib/libclang_rt/Makefile.inc.
"""

load("//lib/libc:libc.bzl", "static_archive")
load("@rules_cc//cc:defs.bzl", "cc_library")

CPU = {"x86_64": "@platforms//cpu:x86_64", "aarch64": "@platforms//cpu:aarch64"}

# Makefile.inc: -DNDEBUG -DHAVE_RPC_XDR_H=0 -DSANITIZER_SUPPORTS_WEAK_HOOKS=0 -DUBSAN_CAN_USE_CXXABI ${PICFLAG} -fno-builtin -fno-exceptions
# -fno-sanitize=safe-stack -fno-stack-protector -funwind-tables -I compiler-rt/include -I compiler-rt/lib; C++: -fno-rtti
# -fvisibility-inlines-hidden -fvisibility=hidden, c++17. WARNS=0, MK_SSP=no.
COPTS = [
    "-w",
    "-DNDEBUG",
    "-DHAVE_RPC_XDR_H=0",
    "-DSANITIZER_SUPPORTS_WEAK_HOOKS=0",
    "-DUBSAN_CAN_USE_CXXABI",
    "-fPIC",
    "-fno-builtin",
    "-fno-exceptions",
    "-fno-sanitize=safe-stack",
    "-fno-stack-protector",
    "-funwind-tables",
    "-Icontrib/llvm-project/compiler-rt/include",
    "-Icontrib/llvm-project/compiler-rt/lib",
]

CXXOPTS = [
    "-fno-rtti",
    "-fvisibility-inlines-hidden",
    "-fvisibility=hidden",
    "-std=c++17",
]

def crt_objects(name, srcs, arch_srcs = {}, copts = [], cxxopts = [], extra_hdrs = []):
    """The objects of one library; srcs are paths under contrib/llvm-project/compiler-rt/lib, arch_srcs the same per CPU."""
    cc_library(
        name = name,
        srcs = ["//contrib/llvm-project/compiler-rt:lib/" + s for s in srcs] + select(dict(
            [(CPU[a], ["//contrib/llvm-project/compiler-rt:lib/" + s for s in l]) for a, l in arch_srcs.items()] +
            [("//conditions:default", [])],
        )),
        textual_hdrs = ["//contrib/llvm-project/compiler-rt:headers"] + extra_hdrs,
        copts = COPTS + copts,
        cxxopts = CXXOPTS + cxxopts,
        alwayslink = True,
        visibility = ["//visibility:public"],
    )

def crt_archive(name, srcs, archs, arch_srcs = {}, copts = [], cxxopts = [], extra_hdrs = []):
    crt_objects(name, srcs, arch_srcs, copts, cxxopts, extra_hdrs)
    for a in archs:
        n = "libclang_rt.%s-%s.a" % (name, a)
        static_archive(name = n, out = n, deps = [":" + name], target_compatible_with = [CPU[a]], visibility = ["//visibility:public"])
