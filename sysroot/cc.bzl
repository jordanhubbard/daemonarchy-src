"""For genrules that run the host compiler or preprocessor over installed headers: keep them off the host's /usr/include.

SYSROOT_SRCS are the extra srcs; SYSROOT_PRELUDE starts the command and defines $$HF, the flags (-nostdinc plus the
compiler's and the sysroot's headers) that go to /usr/bin/cc and /usr/bin/cpp. The CPU is the one being built.
"""

SYSROOT_SRCS = [
    "//sysroot:include",
    "//sysroot:root",
    "//sysroot:compiler_root",
]

SYSROOT_PRELUDE = "R=$$(dirname $(location //sysroot:root)); C=$$(dirname $(location //sysroot:compiler_root)); HF=\"-nostdinc -isystem $$C/include -isystem $$R/include\"; "
