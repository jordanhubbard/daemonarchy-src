"""Repositories the kernel rules read (Daemonarchy 1.7, BAZEL-001, sys/).

ksys        the kernel sources, @ksys//:all and @ksys//:hdrs.  sys/ holds dozens of Bazel sub-packages
            (sys/kern, sys/dev/usb/net, ...), so its files cannot be globbed from the main repository.  This
            repository links the same files into one package without the BUILD files: directories that contain
            no BUILD file are linked whole, directories that do are linked file by file.  sys/modules is left
            out (it belongs to the modules work and the kernel does not read it).  watch_tree() makes Bazel
            look at the tree again when anything under sys/ changes; per-file digests then decide what reruns.
ksys_tools  the identity of the host tools the kernel actions run (cc, ld, awk, nm, objcopy, size, uudecode,
            ...): a file with their SHA-256 sums and versions.  The actions declare it as an input, so a
            changed compiler or linker changes every action key (and the cache key) even though the tools are
            run from /usr/bin.
"""

_TOOLS = [
    "/usr/bin/cc", "/usr/bin/cpp", "/usr/bin/ld", "/usr/bin/awk", "/usr/bin/nm", "/usr/bin/objcopy",
    "/usr/bin/size", "/usr/bin/uudecode", "/usr/bin/elfdump", "/usr/bin/sed", "/usr/bin/grep",
    "/usr/bin/sort", "/usr/bin/comm", "/usr/bin/tr", "/usr/bin/cmp", "/bin/sh", "/usr/local/bin/python3.12",
]

# Source files that other kernel files #include as text.
_TEXT_INCLUDES = ["aic_osm_lib.c", "allowedips.c", "apic_vector.S", "atpic_vector.S", "bcopyinout_xscale.S", "blake2b.c", "blake2s.c", "blake3_zfs.c", "blkptr.c", "chacha.c", "consts.S", "cookie.c", "copyout_fast.S", "counter.c", "cover.c", "ctl_ser_table.c", "debug.c", "decompress_unxz.c", "divsufsort.c", "dtrace_anon.c", "dtrace_debug.c", "dtrace_hacks.c", "dtrace_ioctl.c", "dtrace_load.c", "dtrace_modevent.c", "dtrace_sysctl.c", "dtrace_unload.c", "dtrace_vtime.c", "elf_common.c", "entropy_common.c", "error_private.c", "fastcover.c", "fastlz.c", "fe51_mul.S", "fe51_nsquare.S", "fe51_pack.S", "filemon_wrapper.c", "fletcher.c", "freebsd32_systrace_args.c", "fse_compress.c", "fse_decompress.c", "generic_impl.c", "gzip.c", "hist.c", "huf_compress.c", "huf_decompress.c", "ia32_exception.S", "imgact_elf.c", "ip_ftp_pxy.c", "ip_ipsec_pxy.c", "ip_irc_pxy.c", "ip_netbios_pxy.c", "ip_pptp_pxy.c", "ip_raudio_pxy.c", "ip_rcmd_pxy.c", "ip_rpcb_pxy.c", "ip_tftp_pxy.c", "kern_ctf.c", "ladder.S", "ladder_base.S", "linux32_syscalls.c", "linux32_systrace_args.c", "linux_elf.c", "linux_syscalls.c", "linux_systrace_args.c", "locore32.S", "locore64.S", "lxencrypt.c", "lxosapi.c", "lxutil.c", "lzjb.c", "minidump_machdep_base.c", "netback_unit_tests.c", "osapi.c", "pmap.c", "pmap_32.c", "pmap_64.c", "pool.c", "pucdata.c", "qsort.c", "setjmp_aarch64.S", "setjmp_arm.S", "setjmp_i386.S", "setjmp_loongarch64.S", "setjmp_mips.S", "setjmp_ppc.S", "setjmp_rv64g.S", "setjmp_s390x.S", "setjmp_sparc64.S", "setjmp_x86_64.S", "sha256.c", "skein_zfs.c", "subr_busdma_bounce.c", "subr_syscall.c", "systrace_args.c", "threading.c", "trap_subr.S", "trap_subr32.S", "trap_subr64.S", "vm86bios.S", "vmbus_vector.S", "vmm_hyp.c", "vmm_hyp_exception.S", "xz_crc32.c", "xz_dec_bcj.c", "xz_dec_lzma2.c", "xz_dec_stream.c", "zdict.c", "zle.c", "zstd_common.c", "zstd_compress.c", "zstd_compress_literals.c", "zstd_compress_sequences.c", "zstd_compress_superblock.c", "zstd_ddict.c", "zstd_decompress.c", "zstd_decompress_block.c", "zstd_double_fast.c", "zstd_fast.c", "zstd_lazy.c", "zstd_ldm.c", "zstd_opt.c", "zstd_preSplit.c", "zstdmt_compress.c"]

def _ksys_impl(rctx):
    ws = rctx.path(Label("//:MODULE.bazel")).dirname
    sysdir = ws.get_child("sys")
    rctx.watch_tree(sysdir)
    r = rctx.execute(["/usr/bin/find", str(sysdir), "-name", "BUILD.bazel", "-not", "-path", str(sysdir) + "/modules/*"])
    if r.return_code != 0:
        fail("cannot list the BUILD files under sys/: " + r.stderr)
    prefix = str(sysdir) + "/"
    split = {}  # relative directory -> True: has a BUILD file or has one below it
    for line in r.stdout.splitlines():
        d = line[len(prefix):].rpartition("/")[0] if line.startswith(prefix) else ""
        parts = d.split("/") if d else []
        for i in range(len(parts) + 1):
            split["/".join(parts[:i])] = True
    stack = [""]
    for _ in range(100000):
        if not stack:
            break
        d = stack.pop()
        here = sysdir if d == "" else sysdir.get_child(*d.split("/"))
        for e in here.readdir():
            rel = (d + "/" + e.basename) if d else e.basename
            if e.is_dir:
                if rel == "modules":
                    continue
                if rel in split:
                    stack.append(rel)
                else:
                    rctx.symlink(e, rel)
            elif e.basename not in ("BUILD.bazel", "BUILD") and not e.basename.endswith(".bzl"):
                rctx.symlink(e, rel)
    rctx.file("anchor", "")
    rctx.file("REPO.bazel", "")
    rctx.file("BUILD.bazel", """package(default_visibility = ["//visibility:public"])

exports_files(["anchor"])

# Everything: what config(8), the generators and the link read.
filegroup(
    name = "all",
    srcs = glob(["**"], exclude = ["BUILD.bazel", "REPO.bazel", "anchor"]),
)

# What a compile may include: headers, .ini tables, and the .c/.S files that other files include as text
# (listed by name: grep '#include .*\\.\\(c\\|S\\)' under sys/).  The object's own source is a separate input.
filegroup(
    name = "hdrs",
    srcs = glob(["**/*.h", "**/*.inc", "**/*.def", "**/*.ini"] + %s, allow_empty = True),
)
""" % repr(["**/" + n for n in _TEXT_INCLUDES]))

ksys = repository_rule(implementation = _ksys_impl, local = True)

def _tools_impl(rctx):
    lines = []
    for t in _TOOLS:
        rctx.watch(t)
        r = rctx.execute(["/bin/sh", "-c", "/sbin/sha256 -q '%s'" % t])
        lines.append("%s %s" % (t, r.stdout.strip() if r.return_code == 0 else "missing"))
    for cmd in ("/usr/bin/cc --version", "/usr/bin/ld --version", "/usr/bin/awk --version", "/usr/bin/uname -srm"):
        r = rctx.execute(["/bin/sh", "-c", cmd + " 2>&1 | head -2"])
        lines.append("# %s: %s" % (cmd, r.stdout.strip().replace("\n", " | ")))
    rctx.file("fingerprint", "\n".join(lines) + "\n")
    rctx.file("REPO.bazel", "")
    rctx.file("BUILD.bazel", 'exports_files(["fingerprint"], visibility = ["//visibility:public"])\n')

ksys_tools = repository_rule(implementation = _tools_impl, local = True)
