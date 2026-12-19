"""How C++ programs and libraries of the tree link the C++ runtime (BAZEL-001).

The Makefiles link them with ${CXX}, which adds -lc++ (the libc++.so linker script: libc++.so.1 and libcxxrt.so.1), -lm and
the compiler runtime; installed programs show NEEDED libc++.so.1 libcxxrt.so.1 libm.so.5 libgcc_s.so.1 and libc.so.7.
Here those are linked by file path, so each is NEEDED under its soname and no RUNPATH is added:

    load("//lib/libc++:cxx.bzl", "cxx_link")
    cc_binary(..., linkopts = cxx_link()[0] + ..., additional_linker_inputs = cxx_link()[1])

cxx_link(extra, gcc_s) takes more shared libraries (their :lib*.so.N labels) the program links, as build/lib.bzl's shared_link does.
"""

load("//build:lib.bzl", "shared_link")

CXX_SHARED = [
    "//lib/libc++:libc++.so.1",
    "//lib/libcxxrt:libcxxrt.so.1",
    "//lib/msun:libm.so.5",
]

GCC_S = "//lib/libgcc_s:libgcc_s.so.1"

def cxx_link(extra = [], gcc_s = True):
    """(linkopts, additional_linker_inputs) that link the given shared objects and the C++ runtime by path.

    gcc_s = False leaves libgcc_s.so.1 out, for programs the installed system has without it (the driver links
    it --as-needed, and pmccontrol and pmcstat use no unwinder symbol).
    """
    libs = extra + [l for l in CXX_SHARED + ([GCC_S] if gcc_s else []) if l not in extra]
    return shared_link(libs)
