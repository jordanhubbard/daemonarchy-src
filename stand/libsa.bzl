"""libsa (stand/libsa/Makefile, LIB=sa) and its 32 bit variants (stand/libsa32, stand/efi/libsa32efi), by hand from the Makefile."""

load("@rules_cc//cc:defs.bzl", "cc_library")
load("//stand:stand.bzl", "stand_grp")

_ZLIB = ["-DHAVE_MEMCPY", "-Isys/contrib/zlib"]
_BZIP2 = ["-Icontrib/bzip2", "-DBZ_NO_STDIO", "-DBZ_NO_COMPRESS"]
_XZ = ["-DXZ_USE_CRC64", "-Isys/contrib/xz-embedded/freebsd", "-Isys/contrib/xz-embedded/linux/include/linux"]
_LZ4 = ["-Isys/cddl/contrib/opensolaris/common/lz4"]
_ZFSTOP = "sys/contrib/openzfs"
_ZFSOSINC = _ZFSTOP + "/include/os/freebsd"
_ZFS_EARLY = ["-Istand/libsa/zfs/spl", "-I" + _ZFSOSINC, "-I" + _ZFSOSINC + "/spl", "-I" + _ZFSOSINC + "/zfs"]
_ZFS_F = [
    "-include",
    _ZFSTOP + "/include/sys/simd_config.h",
    "-include",
    _ZFSOSINC + "/spl/sys/ccompile.h",
    "-I" + _ZFSTOP + "/include",
    "-DNEED_SOLARIS_BOOLEAN",
]
_ZSTD_F = ["-U__BMI__", "-DDYNAMIC_BMI2=0", "-DZSTD_TRACE=0", "-Wno-bitwise-instead-of-logical"]

# SRCS found in stand/libsa itself (the current directory is first on .PATH).
_SA_OWN = [
    "__main.c", "abort.c", "assert.c", "bcd.c", "environment.c", "features.c", "getopt.c", "gets.c", "globals.c",
    "hexdump.c", "nvstore.c", "pager.c", "panic.c", "printf.c", "strdup.c", "strerror.c", "random.c", "sbrk.c",
    "tslog.c", "twiddle.c", "zalloc.c", "zalloc_malloc.c", "strcasecmp.c",
    "closeall.c", "dev.c", "ioctl.c", "nullfs.c", "stat.c", "mount.c", "fstat.c", "close.c", "lseek.c", "open.c",
    "read.c", "write.c", "readdir.c", "preload.c",
    "arp.c", "ether.c", "ip.c", "inet_ntoa.c", "in_cksum.c", "net.c", "udp.c", "netif.c", "rpc.c",
    "bootp.c", "rarp.c", "bootparam.c", "ufs.c", "nfs.c", "cd9660.c", "tftp.c",
    "dosfs.c", "ext2fs.c", "splitfs.c", "time.c",
    "uuid_from_string.c", "uuid_to_string.c", "crc32_libkern.c",
    # GELI (stand/libsa/geli/Makefile.inc, MK_LOADER_GELI yes): pwgets.c geliboot.c geliboot_crypto.c are in libsa/geli.
    "geli/pwgets.c", "geli/geliboot.c", "geli/geliboot_crypto.c",
]

# lib/libc/string, lib/libc/stdlib, lib/libc/net and lib/libc/uuid, as the .PATH lines of the Makefile name them.
_SA_LIBC = ["//lib/libc:string/" + f + ".c" for f in [
    "bcmp", "bcopy", "bzero", "ffs", "fls", "memccpy", "memchr", "memcmp", "memcpy", "memmove", "memset",
    "strcat", "strchr", "strchrnul", "strcmp", "strcpy", "stpcpy", "stpncpy", "strcspn", "strlcat", "strlcpy",
    "strlen", "strncat", "strncmp", "strncpy", "strnlen", "strpbrk", "strrchr", "strsep", "strspn", "strstr",
    "strtok", "swab",
]] + ["//lib/libc:stdlib/" + f + ".c" for f in ["abs", "strtol", "strtoll", "strtoul", "strtoull"]] + [
    "//lib/libc:net/ntoh.c",
    "//lib/libc:uuid/uuid_create_nil.c",
    "//lib/libc:uuid/uuid_equal.c",
    "//lib/libc:uuid/uuid_is_nil.c",
    # sys/kern, sys/libkern, sys/geom/eli, sys/crypto/*, sys/ufs/ffs: the other .PATH entries.
    "//sys/kern:subr_boot.c",
    "//sys/libkern:explicit_bzero.c",
    "//sys/geom:eli/g_eli_hmac.c",
    "//sys/geom:eli/pkcs5v2.c",
    "//sys/geom:eli/g_eli_key.c",
    "//sys/geom:eli/g_eli_key_cache.c",
    "//sys:opencrypto/xform_aes_xts.c",
    "//sys/crypto/sha2:sha256c.c",
    "//sys/crypto/sha2:sha512c.c",
    "//sys/ufs/ffs:ffs_subr.c",
    "//sys/ufs/ffs:ffs_tables.c",
    # The geli sources that live in libsa/geli (gelidev.c, geli_metadata.c) are in their own group below.
]

# compiler-rt builtins, for the integer division and shifts the freestanding code needs.
_SA_BUILTINS = ["//contrib/llvm-project/compiler-rt/lib/builtins:" + f + ".c" for f in [
    "clzsi2", "ctzsi2", "divmoddi4", "divmodsi4", "divdi3", "divsi3", "moddi3", "modsi3", "udivmoddi4",
    "udivmodsi4", "udivdi3", "udivsi3", "umoddi3", "umodsi3", "ashldi3", "ashrdi3", "lshrdi3",
]]


def libsa(mode):
    """libsa (mode ""), libsa32 ("32", DO32; stand/libsa32/Makefile) or libsa32efi ("32efi"; stand/efi/libsa32efi/Makefile)."""
    # libsa/Makefile: hypervisor.c for amd64 and i386 (MACHINE_CPUARCH), _setjmp.S from libsa/<LIBSA_CPUARCH> or, on aarch64,
    # from lib/libc/aarch64/gen; ffs_subr.c is built -DSTANDALONE_SMALL when LIBSA_CPUARCH is i386 (the 32 bit variants).
    if mode == "":
        arch = select({
            ":amd64": [":libsa/x86/hypervisor.c", ":libsa/amd64/_setjmp.S"],
            ":aarch64": ["//lib/libc:aarch64/gen/_setjmp.S"],
        })
        libc = _SA_LIBC
    else:
        arch = [":libsa/x86/hypervisor.c", ":libsa/i386/_setjmp.S"]
        libc = [s for s in _SA_LIBC if s != "//sys/ufs/ffs:ffs_subr.c"]
        stand_grp(mode = mode, name = "sa" + mode + "_ffs_subr", srcs = ["//sys/ufs/ffs:ffs_subr.c"], copts = ["-DSTANDALONE_SMALL"])

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_main",
        srcs = [":libsa/" + f for f in _SA_OWN] + libc + _SA_BUILTINS + arch,
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_smbios",
        srcs = [":libsa/smbios.c"],
        copts = ["-DSMBIOS_SERIAL_NUMBERS"],
    )

    stand_grp(mode = mode, name = "sa" + mode + "_md5", srcs = ["//sys/crypto:md5c.c"], copts = ["-DSTANDALONE_SMALL"])

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zlib_fs",
        srcs = [":libsa/gzipfs.c", ":libsa/pkgfs.c"],
        copts = _ZLIB,
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zlib",
        srcs = ["//sys/contrib/zlib:" + f for f in ["adler32.c", "crc32.c", "infback.c", "inffast.c", "inflate.c", "inftrees.c", "zutil.c"]],
        copts = _ZLIB,
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_bzip2",
        srcs = ["//contrib/bzip2:" + f for f in ["bzlib.c", "crctable.c", "decompress.c", "huffman.c", "randtable.c"]],
        copts = ["-DBZ_NO_STDIO", "-DBZ_NO_COMPRESS"],
    )

    stand_grp(mode = mode, name = "sa" + mode + "_bzipfs", srcs = [":libsa/bzipfs.c"], copts = _BZIP2)

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_xz",
        srcs = ["//sys/contrib/xz-embedded:linux/lib/xz/" + f for f in ["xz_crc32.c", "xz_crc64.c", "xz_dec_bcj.c", "xz_dec_lzma2.c", "xz_dec_stream.c"]] + [":libsa/xz.c", ":libsa/xzfs.c"],
        copts = _XZ,
    )

    stand_grp(mode = mode, name = "sa" + mode + "_lz4", srcs = ["//sys/cddl/contrib/opensolaris/common/lz4:lz4.c"], copts = _LZ4)

    # GELI: rijndael with -DNDEBUG; gelidev.c and geli_metadata.c with -I stand/common.
    stand_grp(
        mode = mode,
        name = "sa" + mode + "_geli_rijndael",
        srcs = ["//sys/crypto:rijndael/" + f for f in ["rijndael-alg-fst.c", "rijndael-api-fst.c", "rijndael-api.c"]],
        copts = ["-DNDEBUG"],
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_geli_dev",
        srcs = [":libsa/geli/gelidev.c", ":libsa/geli/geli_metadata.c"],
        copts = ["-Istand/common"],
    )

    # ZFS (stand/libsa/zfs/Makefile.inc, MK_LOADER_ZFS yes).
    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zfs",
        srcs = [":libsa/zfs/zfs.c"],
        early = _ZFS_EARLY,
        copts = _ZFS_F + ["-DHAS_ZSTD_ZFS", "-Isys/cddl/boot/zfs", "-Istand/common", "-Isys/crypto/skein", "-Isys/cddl/contrib/opensolaris/common/lz4"],
    )

    stand_grp(mode = mode, name = "sa" + mode + "_zfs_nvlist", srcs = [":libsa/zfs/nvlist.c"], early = _ZFS_EARLY, copts = _ZFS_F)

    stand_grp(mode = mode, name = "sa" + mode + "_zfs_list", srcs = ["//sys/contrib/openzfs:module/os/freebsd/spl/list.c"], early = _ZFS_EARLY, copts = _ZFS_F)

    stand_grp(mode = mode, name = "sa" + mode + "_zfs_skein", srcs = ["//sys/crypto/skein:skein.c"], copts = _ZFS_F)

    stand_grp(mode = mode, name = "sa" + mode + "_zfs_skein_block", srcs = ["//sys/crypto/skein:skein_block.c"], copts = _ZFS_F + ["-DSKEIN_LOOP=111"])

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zfs_zstd",
        srcs = ["//sys/contrib/openzfs:module/zstd/zfs_zstd.c"],
        early = _ZFS_EARLY,
        copts = _ZFS_F + ["-DIN_BASE", "-DIN_LIBSA"],
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zfs_blake3",
        srcs = ["//sys/contrib/openzfs:module/icp/algs/blake3/" + f for f in ["blake3.c", "blake3_generic.c"]],
        early = _ZFS_EARLY + ["-DOMIT_SIMD"],
        copts = _ZFS_F,
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zfs_blake3_impl",
        srcs = ["//sys/contrib/openzfs:module/icp/algs/blake3/blake3_impl.c"],
        early = _ZFS_EARLY + ["-DOMIT_SIMD"],
        copts = _ZFS_F + ["-I" + _ZFSTOP + "/module/icp/algs/blake3", "-I" + _ZFSTOP + "/module/icp/include", "-DIN_LIBSA"],
    )

    stand_grp(
        mode = mode,
        name = "sa" + mode + "_zstd",
        srcs = [":libsa/zfs/xxhash.c"] + ["//sys/contrib/openzfs:module/zstd/lib/common/" + f for f in [
            "entropy_common.c", "error_private.c", "fse_decompress.c", "pool.c", "zstd_common.c",
        ]] + ["//sys/contrib/openzfs:module/zstd/lib/compress/" + f for f in [
            "hist.c", "zstd_double_fast.c", "zstd_fast.c", "zstd_lazy.c", "zstd_ldm.c", "zstd_preSplit.c",
        ]] + ["//sys/contrib/openzfs:module/zstd/lib/decompress/" + f for f in [
            "huf_decompress.c", "zstd_ddict.c", "zstd_decompress.c", "zstd_decompress_block.c",
        ]],
        copts = _ZSTD_F + ["-I" + _ZFSTOP + "/module/zstd/lib/common"],
    )

    stand_grp(mode = mode, name = "sa" + mode + "_zstdfs", srcs = [":libsa/zstdfs.c"], copts = ["-I" + _ZFSTOP + "/module/zstd/lib"])

    cc_library(
        name = "libsa" + mode,
        deps = ([":sa" + mode + "_ffs_subr"] if mode else []) + [
            ":sa" + mode + "_main", ":sa" + mode + "_smbios", ":sa" + mode + "_md5", ":sa" + mode + "_zlib_fs", ":sa" + mode + "_zlib", ":sa" + mode + "_bzip2", ":sa" + mode + "_bzipfs", ":sa" + mode + "_xz", ":sa" + mode + "_lz4",
            ":sa" + mode + "_geli_rijndael", ":sa" + mode + "_geli_dev",
            ":sa" + mode + "_zfs", ":sa" + mode + "_zfs_nvlist", ":sa" + mode + "_zfs_list", ":sa" + mode + "_zfs_skein", ":sa" + mode + "_zfs_skein_block", ":sa" + mode + "_zfs_zstd",
            ":sa" + mode + "_zfs_blake3", ":sa" + mode + "_zfs_blake3_impl", ":sa" + mode + "_zstd", ":sa" + mode + "_zstdfs",
        ],
    )
