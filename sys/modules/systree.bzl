"""@systree: every file below sys/ in one Bazel package, whatever BUILD.bazel files sys/ has.

sys/ has many export-only packages (sys/dev/usb/controller, sys/fs/cd9660, sys/contrib/openzfs ...), and more
appear as src components are converted, so a glob in any one package misses files. The kernel modules need
headers and sources from nearly everywhere below sys/ (and the .PATH search of a module Makefile reaches any of
them), so this repository rule makes a symlink forest of sys/ without its BUILD files:
  :all      every file;
  :SYSROOT  a marker file at the top, for the rule to find the directory.
"""

def _impl(rctx):
    top = rctx.path(Label("//:BUILD.bazel")).dirname.get_child("sys")
    work = [(top, "")]
    n = 0
    for _ in range(1000000):
        if not work:
            break
        d, rel = work.pop()
        for e in d.readdir():
            name = e.basename
            r = rel + name
            if e.is_dir:
                work.append((e, r + "/"))
            elif name not in ("BUILD.bazel", "BUILD") and not name.endswith(".bzl"):
                rctx.symlink(e, r)
                n += 1
    rctx.file("SYSROOT", "")
    rctx.file("BUILD.bazel", 'filegroup(name = "all", srcs = glob(["**"], exclude = ["BUILD.bazel"]), visibility = ["//visibility:public"])\nexports_files(["SYSROOT"], visibility = ["//visibility:public"])\n')

systree = repository_rule(
    implementation = _impl,
    local = True,
)
