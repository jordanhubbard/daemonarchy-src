#!/bin/sh
# The stage-1 compiler (--//sysroot:native_cc): clang and lld from this tree, staged by native_cc_tools (native.bzl). The
# action's inputs hold exactly one such tree; its configuration directory is not known here, so find it.
for d in bazel-out/*/bin/toolchain/native_tools; do
  [ -x "$d/bin/clang" ] && break
done
d=$(cd "$d" && pwd)
LD_LIBRARY_PATH="$d/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_LIBRARY_PATH
exec "$d/bin/clang" --ld-path="$d/bin/ld.lld" -Qunused-arguments "$@"
