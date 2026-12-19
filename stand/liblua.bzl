"""liblua (stand/liblua/Makefile, LIB=lua) and its 32 bit variants (liblua32, efi/liblua32efi), by hand from the Makefile."""

load("@rules_cc//cc:defs.bzl", "cc_library")
load("//stand:stand.bzl", "stand_grp")

# The Lua interpreter of the loader: contrib/lua/src, stand/liblua's own glue, and flua's lfs and libhash.
_LUA_F = [
    "-Icontrib/lua/src",
    "-Istand/common",
    "-Istand/liblua",
    "-DLUA_PATH=\\\"/boot/lua\\\"",
    "-DLUA_PATH_DEFAULT=\\\"/boot/lua/?.lua\\\"",
    "-nostdlib",
    "-DLUA_USE_POSIX",
    "-D__BSD_VISIBLE",
    "-Istand/include",
]

_LUA_HDRS = ["//contrib/lua:headers", "//libexec/flua:lfs/lfs.h", "//libexec/flua:libhash/lhash.h"]


def liblua(mode):
    """liblua ("") or liblua32 ("32") or liblua32efi ("32efi")."""
    stand_grp(
        mode = mode,
        name = "lua" + mode + "_core",
        srcs = ["//contrib/lua:src/" + f + ".c" for f in [
            "lapi", "lcode", "lctype", "ldebug", "ldo", "ldump", "lfunc", "lgc", "llex", "lmem", "lobject", "lopcodes",
            "lparser", "lstate", "lstring", "ltable", "ltm", "lundump", "lvm", "lzio",
            "lauxlib", "lbaselib", "lstrlib", "loadlib",
        ]] + [":liblua/" + f for f in ["lerrno.c", "lpager.c", "lstd.c", "lutils.c"]] + ["//libexec/flua:lfs/lfs.c"],
        hdrs = _LUA_HDRS,
        copts = _LUA_F,
    )

    stand_grp(
        mode = mode,
        name = "lua" + mode + "_gfx",
        srcs = [":liblua/gfx_utils.c"],
        hdrs = _LUA_HDRS,
        copts = _LUA_F + ["-Isys/teken", "-Icontrib/pnglite"],
    )

    stand_grp(
        mode = mode,
        name = "lua" + mode + "_hash",
        srcs = ["//libexec/flua:libhash/lhash.c"],
        hdrs = _LUA_HDRS,
        copts = _LUA_F + ["-Ilibexec/flua/libhash", "-Isys/crypto/sha2"],
    )

    cc_library(name = "liblua" + mode, deps = [":lua" + mode + "_core", ":lua" + mode + "_gfx", ":lua" + mode + "_hash"])
