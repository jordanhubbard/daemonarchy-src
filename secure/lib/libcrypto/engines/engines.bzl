"""An OpenSSL engine of secure/lib/libcrypto/engines (see BUILD.bazel for the Makefiles it follows)."""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library")

_HDRS = [
    "//crypto/openssl:headers",
    "//sys/crypto/openssl:headers",
    "//secure/lib/libcrypto:buildinf",
    "//crypto/openssl:engines/e_loader_attic_err.c",  # included as text by e_loader_attic.c
    "//crypto/openssl:crypto/aes/aes_core.c",  # included as text by e_padlock.c
]

_COPTS = [
    "-w",
    "-Icrypto/openssl/engines",
    "-Icrypto/openssl/include",
    "-I$(BINDIR)/secure/lib/libcrypto",
    "-DL_ENDIAN",
    "-DNDEBUG",
    "-fPIC",
]

def engine(name, srcs, copts = [], linkopts = [], compatible = []):
    cc_library(
        name = name + "_objs",
        srcs = srcs,
        textual_hdrs = _HDRS,
        copts = _COPTS + copts,
        alwayslink = True,
        target_compatible_with = compatible,
    )
    cc_binary(
        name = name + ".so",
        linkshared = True,
        linkopts = [
            "-Wl,-soname," + name + ".so",
            "-Wl,--version-script=$(location //secure/lib/libcrypto/engines:Version.map)",
            "-Wl,$(location //secure/lib/libcrypto:libcrypto.so.35)",
        ] + linkopts,
        additional_linker_inputs = ["//secure/lib/libcrypto/engines:Version.map", "//secure/lib/libcrypto:libcrypto.so.35"],
        deps = [":" + name + "_objs"],
        target_compatible_with = compatible,
        visibility = ["//visibility:public"],
    )

