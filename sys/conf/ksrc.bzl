"""A repository whose only file, `stamp`, is the digest of the kernel sources under sys/ (outside sys/modules).

The kernel rules (kernel.bzl) read sys/ straight from the workspace and list the files they read as one input:
this stamp.  watch_tree() makes Bazel fetch the repository again when anything under sys/ changes, and the
digest changes only when the content of a file the kernel can include or compile changes (BUILD files and
sys/modules are left out, so work on those does not rebuild the kernel).
"""

def _impl(rctx):
    ws = rctx.path(Label("//:MODULE.bazel")).dirname
    sysdir = ws.get_child("sys")
    rctx.watch_tree(sysdir)
    r = rctx.execute([
        "/bin/sh",
        "-c",
        "cd '%s' && find . -type f ! -name BUILD.bazel ! -name '*.bzl' ! -name '*.md' ! -path './modules/*' | LC_ALL=C sort | xargs /sbin/sha256 -r | /sbin/sha256" % sysdir,
    ])
    if r.return_code != 0:
        fail("cannot digest sys/: " + r.stderr)
    rctx.file("stamp", r.stdout)
    rctx.file("BUILD.bazel", 'exports_files(["stamp"], visibility = ["//visibility:public"])\n')
    rctx.file("REPO.bazel", "")

ksys_stamp = repository_rule(implementation = _impl, local = True)
