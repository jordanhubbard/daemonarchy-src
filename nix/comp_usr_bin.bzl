"""Install layouts of the usr.bin/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "usr.bin/addr2line",
        "files": {
            "//usr.bin/addr2line:addr2line": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/addr2line:addr2line.1",
        ],
    },
    {
        "dir": "usr.bin/apply",
        "files": {
            "//usr.bin/apply:apply": "usr/bin:555",
        },
        "man": [
            "//usr.bin/apply:apply.1",
        ],
    },
    {
        "dir": "usr.bin/ar",
        "files": {
            "//usr.bin/ar:ar": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ar:ar.1",
        ],
        "mlinks": [
            "ar.1 ranlib.1",
        ],
        "links": [
            "usr/bin/ranlib:usr/bin/ar",
        ],
    },
    {
        "dir": "usr.bin/asa",
        "files": {
            "//usr.bin/asa:asa": "usr/bin:555",
        },
        "man": [
            "//usr.bin/asa:asa.1",
        ],
    },
    {
        "dir": "usr.bin/at",
        "files": {
            "//usr.bin/at:at": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/at:man",
        ],
        "mlinks": [
            "at.1 batch.1",
            "at.1 atq.1",
            "at.1 atrm.1",
        ],
        "links": [
            "usr/bin/atq:usr/bin/at",
            "usr/bin/atrm:usr/bin/at",
            "usr/bin/batch:usr/bin/at",
        ],
    },
    {
        "dir": "usr.bin/awk",
        "files": {
            "//usr.bin/awk:awk": "usr/bin:555",
        },
        "man": [
            "//usr.bin/awk:awk.1",
        ],
        "mlinks": [
            "awk.1 nawk.1",
        ],
        "links": [
            "usr/bin/nawk:usr/bin/awk",
        ],
    },
    {
        "dir": "usr.bin/awk/tests/bugs-fixed",
        "tests": ["//usr.bin/awk/tests/bugs-fixed:install", "//usr.bin/awk/tests/bugs-fixed:data", "usr/tests/usr.bin/awk/bugs-fixed"],
    },
    {
        "dir": "usr.bin/backlight",
        "files": {
            "//usr.bin/backlight:backlight": "usr/bin:555",
        },
        "man": [
            "//usr.bin/backlight:backlight.8",
        ],
    },
    {
        "dir": "usr.bin/banner",
        "files": {
            "//usr.bin/banner:banner": "usr/bin:555",
        },
        "man": [
            "//usr.bin/banner:banner.6",
        ],
    },
    {
        "dir": "usr.bin/basename",
        "files": {
            "//usr.bin/basename:basename": "usr/bin:555",
        },
        "man": [
            "//usr.bin/basename:basename.1",
        ],
        "mlinks": [
            "basename.1 dirname.1",
        ],
    },
    {
        "dir": "usr.bin/beep",
        "files": {
            "//usr.bin/beep:beep": "usr/bin:555",
        },
        "man": [
            "//usr.bin/beep:beep.1",
        ],
    },
    {
        "dir": "usr.bin/biff",
        "files": {
            "//usr.bin/biff:biff": "usr/bin:555",
        },
        "man": [
            "//usr.bin/biff:biff.1",
        ],
    },
    {
        "dir": "usr.bin/bintrans",
        "files": {
            "//usr.bin/bintrans:bintrans": "usr/bin:555",
        },
        "man": [
            "//usr.bin/bintrans:bintrans.1",
            "//usr.bin/bintrans:uuencode.format.5",
        ],
        "mlinks": [
            "bintrans.1 uudecode.1",
            "bintrans.1 uuencode.1",
            "uuencode.format.5 uuencode.5",
            "bintrans.1 b64encode.1",
            "b64encode.1 b64decode.1",
            "b64encode.1 base64.1",
        ],
        "links": [
            "usr/bin/uuencode:usr/bin/bintrans",
            "usr/bin/b64encode:usr/bin/bintrans",
            "usr/bin/uudecode:usr/bin/bintrans",
            "usr/bin/b64decode:usr/bin/bintrans",
            "usr/bin/base64:usr/bin/bintrans",
        ],
    },
    {
        "dir": "usr.bin/bluetooth/bthost",
        "files": {
            "//usr.bin/bluetooth/bthost:bthost": "usr/bin:555",
        },
        "man": [
            "//usr.bin/bluetooth/bthost:bthost.1",
        ],
    },
    {
        "dir": "usr.bin/bluetooth/btsockstat",
        "files": {
            "//usr.bin/bluetooth/btsockstat:btsockstat": "usr/bin:2555",
        },
        "man": [
            "//usr.bin/bluetooth/btsockstat:btsockstat.1",
        ],
    },
    {
        "dir": "usr.bin/bluetooth/rfcomm_sppd",
        "files": {
            "//usr.bin/bluetooth/rfcomm_sppd:rfcomm_sppd": "usr/bin:555",
        },
        "man": [
            "//usr.bin/bluetooth/rfcomm_sppd:rfcomm_sppd.1",
        ],
    },
    {
        "dir": "usr.bin/bomtool",
        "files": {
            "//usr.bin/bomtool:bomtool": "usr/bin:555",
        },
        "man": [
            "//contrib/pkgconf:man/bomtool.1",
        ],
    },
    {
        "dir": "usr.bin/brandelf",
        "files": {
            "//usr.bin/brandelf:brandelf": "usr/bin:555",
        },
        "man": [
            "//usr.bin/brandelf:brandelf.1",
        ],
    },
    {
        "dir": "usr.bin/bsdcat",
        "files": {
            "//usr.bin/bsdcat:bsdcat": "usr/bin:555",
        },
        "man": [
            "//contrib/libarchive:cat/bsdcat.1",
        ],
    },
    {
        "dir": "usr.bin/bsddialog",
        "files": {
            "//usr.bin/bsddialog:bsddialog": "usr/bin:555",
        },
        "man": [
            "//contrib/bsddialog:utility/bsddialog.1",
        ],
    },
    {
        "dir": "usr.bin/bsdiff/bsdiff",
        "files": {
            "//usr.bin/bsdiff/bsdiff:bsdiff": "usr/bin:555",
        },
        "man": [
            "//usr.bin/bsdiff/bsdiff:bsdiff.1",
        ],
    },
    {
        "dir": "usr.bin/bsdiff/bspatch",
        "files": {
            "//usr.bin/bsdiff/bspatch:bspatch": "usr/bin:555",
        },
        "man": [
            "//usr.bin/bsdiff/bspatch:bspatch.1",
        ],
    },
    {
        "dir": "usr.bin/bzip2",
        "files": {
            "//usr.bin/bzip2:bzip2": "usr/bin:555",
        },
        "man": [
            "//contrib/bzip2:bzip2.1",
        ],
        "mlinks": [
            "bzip2.1 bunzip2.1",
            "bzip2.1 bzcat.1",
            "bzip2.1 bzip2recover.1",
        ],
        "links": [
            "usr/bin/bunzip2:usr/bin/bzip2",
            "usr/bin/bzcat:usr/bin/bzip2",
        ],
    },
    {
        "dir": "usr.bin/bzip2recover",
        "files": {
            "//usr.bin/bzip2recover:bzip2recover": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/c89",
        "files": {
            "//usr.bin/c89:c89": "usr/bin:555",
        },
        "man": [
            "//usr.bin/c89:c89.1",
        ],
    },
    {
        "dir": "usr.bin/c99",
        "files": {
            "//usr.bin/c99:c99": "usr/bin:555",
        },
        "man": [
            "//usr.bin/c99:c99.1",
        ],
    },
    {
        "dir": "usr.bin/caesar",
        "files": {
            "//usr.bin/caesar:caesar": "usr/bin:555",
            "//usr.bin/caesar:rot13.sh": "usr/bin:555",
        },
        "renames": {"rot13.sh": "rot13"},
        "man": [
            "//usr.bin/caesar:caesar.6",
        ],
        "mlinks": [
            "caesar.6 rot13.6",
        ],
    },
    {
        "dir": "usr.bin/calendar",
        "files": {
            "//usr.bin/calendar:calendar": "usr/bin:555",
        },
        "man": [
            "//usr.bin/calendar:calendar.1",
        ],
    },
    {
        "dir": "usr.bin/cap_mkdb",
        "files": {
            "//usr.bin/cap_mkdb:cap_mkdb": "usr/bin:555",
        },
        "man": [
            "//usr.bin/cap_mkdb:cap_mkdb.1",
        ],
    },
    {
        "dir": "usr.bin/chat",
        "files": {
            "//usr.bin/chat:chat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/chat:chat.8",
        ],
    },
    # review: conditional MLINKS
    # review: conditional SYMLINKS
    {
        "dir": "usr.bin/chpass",
        "files": {
            "//usr.bin/chpass:chpass": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/chpass:chpass.1",
        ],
        "mlinks": [
            "chpass.1 chfn.1",
            "chpass.1 chsh.1",
        ],
        "symlinks": [
            "usr/bin/chfn:chpass",
            "usr/bin/chsh:chpass",
        ],
    },
    {
        "dir": "usr.bin/cksum",
        "files": {
            "//usr.bin/cksum:cksum": "usr/bin:555",
        },
        "man": [
            "//usr.bin/cksum:cksum.1",
        ],
        "mlinks": [
            "cksum.1 sum.1",
        ],
        "links": [
            "usr/bin/sum:usr/bin/cksum",
        ],
    },
    {
        "dir": "usr.bin/clang/clang",
        "files": {
            "//usr.bin/clang/clang:CC.sh": "usr/bin:555",
            "//usr.bin/clang/clang:clang": "usr/bin:555",
        },
        "renames": {"CC.sh": "CC"},
        "mlinks": [
            "clang.1 clang++.1",
            "clang.1 clang-cpp.1",
            "clang.1 cc.1",
            "clang.1 c++.1",
            "clang.1 CC.1",
            "clang.1 cpp.1",
        ],
        "links": [
            "usr/bin/clang++:usr/bin/clang",
            "usr/bin/clang-cpp:usr/bin/clang",
            "usr/bin/cc:usr/bin/clang",
            "usr/bin/c++:usr/bin/clang",
            "usr/bin/cpp:usr/bin/clang",
        ],
    },
    {
        "dir": "usr.bin/clang/clang-scan-deps",
        "files": {
            "//usr.bin/clang/clang-scan-deps:clang-scan-deps": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/clang-tblgen",
        "files": {
            "//usr.bin/clang/clang-tblgen:clang-tblgen": "usr/bin:555",
        },
    },
    # review: conditional MLINKS
    # review: conditional SYMLINKS
    {
        "dir": "usr.bin/clang/lld",
        "files": {
            "//usr.bin/clang/lld:ld.lld": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/lldb",
        "files": {
            "//usr.bin/clang/lldb:lldb": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/lldb-server",
        "files": {
            "//usr.bin/clang/lldb-server:lldb-server": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/lldb-tblgen",
        "files": {
            "//usr.bin/clang/lldb-tblgen:lldb-tblgen": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-ar",
        "files": {
            "//usr.bin/clang/llvm-ar:llvm-ar": "usr/bin:555",
        },
        "man": [
            "//usr.bin/clang/llvm-ar:llvm-ar.1",
            "//usr.bin/clang/llvm-ar:llvm-ranlib.1",
        ],
        "links": [
            "usr/bin/llvm-ranlib:usr/bin/llvm-ar",
        ],
    },
    {
        "dir": "usr.bin/clang/llvm-cov",
        "files": {
            "//usr.bin/clang/llvm-cov:llvm-cov": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-cxxfilt",
        "files": {
            "//usr.bin/clang/llvm-cxxfilt:llvm-cxxfilt": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-min-tblgen",
        "files": {
            "//usr.bin/clang/llvm-min-tblgen:llvm-min-tblgen": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-nm",
        "files": {
            "//usr.bin/clang/llvm-nm:llvm-nm": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-objcopy",
        "files": {
            "//usr.bin/clang/llvm-objcopy:llvm-objcopy": "usr/bin:555",
        },
        "links": [
            "usr/bin/llvm-strip:usr/bin/llvm-objcopy",
        ],
    },
    {
        "dir": "usr.bin/clang/llvm-objdump",
        "files": {
            "//usr.bin/clang/llvm-objdump:llvm-objdump": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-profdata",
        "files": {
            "//usr.bin/clang/llvm-profdata:llvm-profdata": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-readobj",
        "files": {
            "//usr.bin/clang/llvm-readobj:llvm-readobj": "usr/bin:555",
        },
        "man": [
            "//usr.bin/clang/llvm-readobj:llvm-readobj.1",
            "//usr.bin/clang/llvm-readobj:llvm-readelf.1",
        ],
        "links": [
            "usr/bin/llvm-readelf:usr/bin/llvm-readobj",
        ],
    },
    {
        "dir": "usr.bin/clang/llvm-size",
        "files": {
            "//usr.bin/clang/llvm-size:llvm-size": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-strings",
        "files": {
            "//usr.bin/clang/llvm-strings:llvm-strings": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/clang/llvm-symbolizer",
        "files": {
            "//usr.bin/clang/llvm-symbolizer:llvm-symbolizer": "usr/bin:555",
        },
        "man": [
            "//usr.bin/clang/llvm-symbolizer:llvm-symbolizer.1",
            "//usr.bin/clang/llvm-symbolizer:llvm-addr2line.1",
        ],
        "links": [
            "usr/bin/llvm-addr2line:usr/bin/llvm-symbolizer",
        ],
    },
    {
        "dir": "usr.bin/clang/llvm-tblgen",
        "files": {
            "//usr.bin/clang/llvm-tblgen:llvm-tblgen": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/cmp",
        "files": {
            "//usr.bin/cmp:cmp": "usr/bin:555",
        },
        "man": [
            "//usr.bin/cmp:cmp.1",
        ],
    },
    {
        "dir": "usr.bin/col",
        "files": {
            "//usr.bin/col:col": "usr/bin:555",
        },
        "man": [
            "//usr.bin/col:col.1",
        ],
    },
    {
        "dir": "usr.bin/colrm",
        "files": {
            "//usr.bin/colrm:colrm": "usr/bin:555",
        },
        "man": [
            "//usr.bin/colrm:colrm.1",
        ],
    },
    {
        "dir": "usr.bin/column",
        "files": {
            "//usr.bin/column:column": "usr/bin:555",
        },
        "man": [
            "//usr.bin/column:column.1",
        ],
    },
    {
        "dir": "usr.bin/comm",
        "files": {
            "//usr.bin/comm:comm": "usr/bin:555",
        },
        "man": [
            "//usr.bin/comm:comm.1",
        ],
    },
    {
        "dir": "usr.bin/command",
        "files": {
            "//usr.bin/command:command.sh": "usr/bin:555",
        },
        "renames": {"command.sh": "command"},
    },
    # review: member compile_et_static is not a PROG of the Makefile (build tool or test): not installed
    {
        "dir": "usr.bin/compile_et",
        "files": {
            "//usr.bin/compile_et:compile_et": "usr/bin:555",
        },
        "man": [
            "//contrib/com_err:compile_et.1",
        ],
    },
    {
        "dir": "usr.bin/compress",
        "files": {
            "//usr.bin/compress:compress": "usr/bin:555",
        },
        "man": [
            "//usr.bin/compress:compress.1",
        ],
        "mlinks": [
            "compress.1 uncompress.1",
        ],
        "links": [
            "usr/bin/uncompress:usr/bin/compress",
        ],
    },
    {
        "dir": "usr.bin/cpio",
        "files": {
            "//usr.bin/cpio:bsdcpio": "usr/bin:555",
        },
        "man": [
            "//contrib/libarchive:cpio/bsdcpio.1",
        ],
        "mlinks": [
            "bsdcpio.1 cpio.1",
        ],
        "symlinks": [
            "usr/bin/cpio:bsdcpio",
        ],
    },
    {
        "dir": "usr.bin/csplit",
        "files": {
            "//usr.bin/csplit:csplit": "usr/bin:555",
        },
        "man": [
            "//usr.bin/csplit:csplit.1",
        ],
    },
    {
        "dir": "usr.bin/ctags",
        "files": {
            "//usr.bin/ctags:ctags": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ctags:ctags.1",
        ],
    },
    {
        "dir": "usr.bin/ctlstat",
        "files": {
            "//usr.bin/ctlstat:ctlstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ctlstat:ctlstat.8",
        ],
    },
    {
        "dir": "usr.bin/cut",
        "files": {
            "//usr.bin/cut:cut": "usr/bin:555",
        },
        "man": [
            "//usr.bin/cut:cut.1",
        ],
    },
    {
        "dir": "usr.bin/cxxfilt",
        "files": {
            "//usr.bin/cxxfilt:c++filt": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/cxxfilt:c++filt.1",
        ],
    },
    {
        "dir": "usr.bin/diff",
        "files": {
            "//usr.bin/diff:diff": "usr/bin:555",
        },
        "man": [
            "//usr.bin/diff:diff.1",
        ],
    },
    {
        "dir": "usr.bin/diff3",
        "files": {
            "//usr.bin/diff3:diff3": "usr/bin:555",
        },
        "man": [
            "//usr.bin/diff3:diff3.1",
        ],
    },
    {
        "dir": "usr.bin/dirname",
        "files": {
            "//usr.bin/dirname:dirname": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/drill",
        "files": {
            "//usr.bin/drill:drill": "usr/bin:555",
        },
        "man": [
            "//contrib/ldns:drill/drill.1",
        ],
    },
    {
        "dir": "usr.bin/dtc",
        "files": {
            "//usr.bin/dtc:dtc": "usr/bin:555",
        },
        "man": [
            "//usr.bin/dtc:dtc.1",
        ],
    },
    {
        "dir": "usr.bin/du",
        "files": {
            "//usr.bin/du:du": "usr/bin:555",
        },
        "man": [
            "//usr.bin/du:du.1",
        ],
    },
    {
        "dir": "usr.bin/ee",
        "files": {
            "//usr.bin/ee:ee": "usr/bin:555",
        },
        "man": [
            "//contrib/ee:ee.1",
        ],
        "mlinks": [
            "ee.1 ree.1",
            "ee.1 edit.1",
        ],
        "links": [
            "usr/bin/ree:usr/bin/ee",
            "usr/bin/edit:usr/bin/ee",
        ],
    },
    {
        "dir": "usr.bin/elfcopy",
        "files": {
            "//usr.bin/elfcopy:elfcopy": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/elfcopy:elfcopy.1",
        ],
    },
    {
        "dir": "usr.bin/elfctl",
        "files": {
            "//usr.bin/elfctl:elfctl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/elfctl:elfctl.1",
        ],
    },
    {
        "dir": "usr.bin/elfdump",
        "files": {
            "//usr.bin/elfdump:elfdump": "usr/bin:555",
        },
        "man": [
            "//usr.bin/elfdump:elfdump.1",
        ],
    },
    {
        "dir": "usr.bin/enigma",
        "files": {
            "//usr.bin/enigma:enigma": "usr/bin:555",
        },
        "man": [
            "//usr.bin/enigma:enigma.1",
        ],
        "mlinks": [
            "enigma.1 crypt.1",
        ],
        "links": [
            "usr/bin/crypt:usr/bin/enigma",
        ],
    },
    {
        "dir": "usr.bin/env",
        "files": {
            "//usr.bin/env:env": "usr/bin:555",
        },
        "man": [
            "//usr.bin/env:env.1",
        ],
    },
    {
        "dir": "usr.bin/etdump",
        "files": {
            "//usr.bin/etdump:etdump": "usr/bin:555",
        },
        "man": [
            "//usr.bin/etdump:etdump.1",
        ],
    },
    {
        "dir": "usr.bin/expand",
        "files": {
            "//usr.bin/expand:expand": "usr/bin:555",
        },
        "man": [
            "//usr.bin/expand:expand.1",
        ],
        "mlinks": [
            "expand.1 unexpand.1",
        ],
    },
    {
        "dir": "usr.bin/factor",
        "files": {
            "//usr.bin/factor:factor": "usr/bin:555",
        },
        "man": [
            "//usr.bin/factor:factor.6",
        ],
        "mlinks": [
            "factor.6 primes.6",
        ],
    },
    {
        "dir": "usr.bin/false",
        "files": {
            "//usr.bin/false:false": "usr/bin:555",
        },
        "man": [
            "//usr.bin/false:false.1",
        ],
    },
    {
        "dir": "usr.bin/fetch",
        "files": {
            "//usr.bin/fetch:fetch": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fetch:fetch.1",
        ],
    },
    {
        "dir": "usr.bin/file",
        "files": {
            "//usr.bin/file:file": "usr/bin:555",
        },
        "man": [
            "//nix:file.1",
        ],
    },
    {
        "dir": "usr.bin/file/tests",
        "tests": ["//usr.bin/file/tests:install", "//usr.bin/file/tests:data", "usr/tests/usr.bin/file"],
    },
    {
        "dir": "usr.bin/file2c",
        "files": {
            "//usr.bin/file2c:file2c": "usr/bin:555",
        },
        "man": [
            "//usr.bin/file2c:file2c.1",
        ],
    },
    {
        "dir": "usr.bin/find",
        "files": {
            "//usr.bin/find:find": "usr/bin:555",
        },
        "man": [
            "//usr.bin/find:find.1",
        ],
    },
    {
        "dir": "usr.bin/finger",
        "files": {
            "//usr.bin/finger:finger": "usr/bin:555",
        },
        "man": [
            "//usr.bin/finger:finger.1",
            "//usr.bin/finger:finger.conf.5",
        ],
    },
    {
        "dir": "usr.bin/fmt",
        "files": {
            "//usr.bin/fmt:fmt": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fmt:fmt.1",
        ],
    },
    {
        "dir": "usr.bin/fold",
        "files": {
            "//usr.bin/fold:fold": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fold:fold.1",
        ],
    },
    {
        "dir": "usr.bin/fortune/fortune",
        "files": {
            "//usr.bin/fortune/fortune:fortune": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fortune/fortune:fortune.6",
        ],
    },
    {
        "dir": "usr.bin/fortune/strfile",
        "files": {
            "//usr.bin/fortune/strfile:strfile": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fortune/strfile:strfile.8",
        ],
        "mlinks": [
            "strfile.8 unstr.8",
        ],
    },
    {
        "dir": "usr.bin/fortune/unstr",
        "files": {
            "//usr.bin/fortune/unstr:unstr": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/from",
        "files": {
            "//usr.bin/from:from": "usr/bin:555",
        },
        "man": [
            "//usr.bin/from:from.1",
        ],
    },
    {
        "dir": "usr.bin/fstat",
        "files": {
            "//usr.bin/fstat:fstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fstat:fuser.1",
            "//usr.bin/fstat:fstat.1",
        ],
        "links": [
            "usr/bin/fuser:usr/bin/fstat",
        ],
    },
    {
        "dir": "usr.bin/fsync",
        "files": {
            "//usr.bin/fsync:fsync": "usr/bin:555",
        },
        "man": [
            "//usr.bin/fsync:fsync.1",
        ],
    },
    {
        "dir": "usr.bin/ftp",
        "files": {
            "//usr.bin/ftp:ftp": "usr/bin:555",
        },
        "man": [
            "//contrib/tnftp:src/ftp.1",
        ],
        "mlinks": [
            "ftp.1 pftp.1",
            "ftp.1 gate-ftp.1",
        ],
        "links": [
            "usr/bin/pftp:usr/bin/ftp",
            "usr/bin/gate-ftp:usr/bin/ftp",
        ],
    },
    {
        "dir": "usr.bin/gcore",
        "files": {
            "//usr.bin/gcore:gcore": "usr/bin:555",
        },
        "man": [
            "//usr.bin/gcore:gcore.1",
        ],
    },
    {
        "dir": "usr.bin/gencat",
        "files": {
            "//usr.bin/gencat:gencat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/gencat:gencat.1",
        ],
    },
    {
        "dir": "usr.bin/genl",
        "files": {
            "//usr.bin/genl:genl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/genl:genl.1",
        ],
    },
    {
        "dir": "usr.bin/getaddrinfo",
        "files": {
            "//usr.bin/getaddrinfo:getaddrinfo": "usr/bin:555",
        },
        "man": [
            "//usr.bin/getaddrinfo:getaddrinfo.1",
        ],
    },
    {
        "dir": "usr.bin/getconf",
        "files": {
            "//usr.bin/getconf:getconf": "usr/bin:555",
        },
        "man": [
            "//usr.bin/getconf:getconf.1",
        ],
    },
    {
        "dir": "usr.bin/getconf/tests",
        "tests": ["//usr.bin/getconf/tests:install", "//usr.bin/getconf/tests:data", "usr/tests/usr.bin/getconf"],
    },
    {
        "dir": "usr.bin/getent",
        "files": {
            "//usr.bin/getent:getent": "usr/bin:555",
        },
        "man": [
            "//usr.bin/getent:getent.1",
        ],
    },
    {
        "dir": "usr.bin/getopt",
        "files": {
            "//usr.bin/getopt:getopt": "usr/bin:555",
        },
        "man": [
            "//usr.bin/getopt:getopt.1",
        ],
    },
    {
        "dir": "usr.bin/gh-bc/tests",
        "tests": ["//usr.bin/gh-bc/tests:install", "//usr.bin/gh-bc/tests:data", "usr/tests/usr.bin/gh-bc"],
        "files": {
            "//usr.bin/gh-bc/tests:scripts": "usr/tests/usr.bin/gh-bc/scripts:755",
            "//usr.bin/gh-bc/tests:tests": "usr/tests/usr.bin/gh-bc/tests:755",
            "//usr.bin/gh-bc/tests:bc": "usr/tests/usr.bin/gh-bc/tests/bc:444",
            "//usr.bin/gh-bc/tests:bc_errors": "usr/tests/usr.bin/gh-bc/tests/bc/errors:444",
            "//usr.bin/gh-bc/tests:bc_scripts": "usr/tests/usr.bin/gh-bc/tests/bc/scripts:755",
            "//usr.bin/gh-bc/tests:dc": "usr/tests/usr.bin/gh-bc/tests/dc:444",
            "//usr.bin/gh-bc/tests:dc_errors": "usr/tests/usr.bin/gh-bc/tests/dc/errors:444",
            "//usr.bin/gh-bc/tests:dc_scripts": "usr/tests/usr.bin/gh-bc/tests/dc/scripts:755",
        },
    },
    {
        "dir": "usr.bin/gprof",
        "files": {
            "//usr.bin/gprof:gprof": "usr/bin:555",
            "//usr.bin/gprof:gprof.callg": "usr/share/misc:444",
            "//usr.bin/gprof:gprof.flat": "usr/share/misc:444",
        },
        "man": [
            "//usr.bin/gprof:gprof.1",
        ],
    },
    {
        "dir": "usr.bin/grdc",
        "files": {
            "//usr.bin/grdc:grdc": "usr/bin:555",
        },
        "man": [
            "//usr.bin/grdc:grdc.6",
        ],
    },
    {
        "dir": "usr.bin/grep",
        "files": {
            "//usr.bin/grep:grep": "usr/bin:555",
            "//usr.bin/grep:zgrep.sh": "usr/bin:555",
        },
        "renames": {"zgrep.sh": "zgrep"},
        "man": [
            "//usr.bin/grep:grep.1",
            "//usr.bin/grep:zgrep.1",
        ],
        "mlinks": [
            "zgrep.1 zfgrep.1",
            "zgrep.1 zegrep.1",
            "zgrep.1 bzgrep.1",
            "zgrep.1 bzegrep.1",
            "zgrep.1 bzfgrep.1",
            "zgrep.1 lzgrep.1",
            "zgrep.1 lzegrep.1",
            "zgrep.1 lzfgrep.1",
            "zgrep.1 xzgrep.1",
            "zgrep.1 xzegrep.1",
            "zgrep.1 xzfgrep.1",
            "zgrep.1 zstdgrep.1",
            "zgrep.1 zstdegrep.1",
            "zgrep.1 zstdfgrep.1",
            "grep.1 egrep.1",
            "grep.1 fgrep.1",
            "grep.1 rgrep.1",
        ],
        "links": [
            "usr/bin/zfgrep:usr/bin/zgrep",
            "usr/bin/zegrep:usr/bin/zgrep",
            "usr/bin/bzgrep:usr/bin/zgrep",
            "usr/bin/bzegrep:usr/bin/zgrep",
            "usr/bin/bzfgrep:usr/bin/zgrep",
            "usr/bin/lzgrep:usr/bin/zgrep",
            "usr/bin/lzegrep:usr/bin/zgrep",
            "usr/bin/lzfgrep:usr/bin/zgrep",
            "usr/bin/xzgrep:usr/bin/zgrep",
            "usr/bin/xzegrep:usr/bin/zgrep",
            "usr/bin/xzfgrep:usr/bin/zgrep",
            "usr/bin/zstdgrep:usr/bin/zgrep",
            "usr/bin/zstdegrep:usr/bin/zgrep",
            "usr/bin/zstdfgrep:usr/bin/zgrep",
            "usr/bin/egrep:usr/bin/grep",
            "usr/bin/fgrep:usr/bin/grep",
            "usr/bin/rgrep:usr/bin/grep",
        ],
    },
    {
        "dir": "usr.bin/gzip",
        "files": {
            "//usr.bin/gzip:gzexe": "usr/bin:555",
            "//usr.bin/gzip:gzip": "usr/bin:555",
            "//usr.bin/gzip:zdiff": "usr/bin:555",
            "//usr.bin/gzip:zforce": "usr/bin:555",
            "//usr.bin/gzip:zmore": "usr/bin:555",
            "//usr.bin/gzip:znew": "usr/bin:555",
        },
        "man": [
            "//usr.bin/gzip:gzip.1",
            "//usr.bin/gzip:gzexe.1",
            "//usr.bin/gzip:zdiff.1",
            "//usr.bin/gzip:zforce.1",
            "//usr.bin/gzip:zmore.1",
            "//usr.bin/gzip:znew.1",
        ],
        "mlinks": [
            "gzip.1 gunzip.1",
            "gzip.1 gzcat.1",
            "gzip.1 zcat.1",
            "zdiff.1 zcmp.1",
            "zdiff.1 xzdiff.1",
            "zmore.1 zless.1",
        ],
        "links": [
            "usr/bin/gunzip:usr/bin/gzip",
            "usr/bin/gzcat:usr/bin/gzip",
            "usr/bin/zcat:usr/bin/gzip",
            "usr/bin/xzdiff:usr/bin/zdiff",
            "usr/bin/zcmp:usr/bin/zdiff",
        ],
    },
    {
        "dir": "usr.bin/head",
        "files": {
            "//usr.bin/head:head": "usr/bin:555",
        },
        "man": [
            "//usr.bin/head:head.1",
        ],
    },
    {
        "dir": "usr.bin/hexdump",
        "files": {
            "//usr.bin/hexdump:hexdump": "usr/bin:555",
        },
        "man": [
            "//usr.bin/hexdump:hexdump.1",
            "//usr.bin/hexdump:od.1",
        ],
        "mlinks": [
            "hexdump.1 hd.1",
        ],
        "links": [
            "usr/bin/od:usr/bin/hexdump",
            "usr/bin/hd:usr/bin/hexdump",
        ],
    },
    {
        "dir": "usr.bin/host",
        "files": {
            "//usr.bin/host:host": "usr/bin:555",
        },
        "man": [
            "//nix:host.1",
        ],
    },
    {
        "dir": "usr.bin/iconv",
        "files": {
            "//usr.bin/iconv:iconv": "usr/bin:555",
        },
        "man": [
            "//usr.bin/iconv:iconv.1",
        ],
    },
    {
        "dir": "usr.bin/id",
        "files": {
            "//usr.bin/id:id": "usr/bin:555",
        },
        "man": [
            "//usr.bin/id:id.1",
            "//usr.bin/id:groups.1",
            "//usr.bin/id:whoami.1",
        ],
        "links": [
            "usr/bin/groups:usr/bin/id",
            "usr/bin/whoami:usr/bin/id",
        ],
    },
    {
        "dir": "usr.bin/ident",
        "files": {
            "//usr.bin/ident:ident": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ident:ident.1",
        ],
    },
    {
        "dir": "usr.bin/indent",
        "files": {
            "//usr.bin/indent:indent": "usr/bin:555",
        },
        "man": [
            "//usr.bin/indent:indent.1",
        ],
    },
    {
        "dir": "usr.bin/ipcrm",
        "files": {
            "//usr.bin/ipcrm:ipcrm": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ipcrm:ipcrm.1",
        ],
    },
    {
        "dir": "usr.bin/ipcs",
        "files": {
            "//usr.bin/ipcs:ipcs": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ipcs:ipcs.1",
        ],
    },
    {
        "dir": "usr.bin/iscsictl",
        "files": {
            "//usr.bin/iscsictl:iscsictl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/iscsictl:iscsi.conf.5",
            "//usr.bin/iscsictl:iscsictl.8",
        ],
    },
    {
        "dir": "usr.bin/join",
        "files": {
            "//usr.bin/join:join": "usr/bin:555",
        },
        "man": [
            "//usr.bin/join:join.1",
        ],
    },
    {
        "dir": "usr.bin/jot",
        "files": {
            "//usr.bin/jot:jot": "usr/bin:555",
        },
        "man": [
            "//usr.bin/jot:jot.1",
        ],
    },
    {
        "dir": "usr.bin/kdump",
        "files": {
            "//usr.bin/kdump:kdump": "usr/bin:555",
        },
        "man": [
            "//usr.bin/kdump:kdump.1",
        ],
    },
    {
        "dir": "usr.bin/killall",
        "files": {
            "//usr.bin/killall:killall": "usr/bin:555",
        },
        "man": [
            "//usr.bin/killall:killall.1",
        ],
    },
    {
        "dir": "usr.bin/ktrace",
        "files": {
            "//usr.bin/ktrace:ktrace": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ktrace:ktrace.1",
        ],
        "mlinks": [
            "ktrace.1 trace.1",
        ],
    },
    {
        "dir": "usr.bin/ktrdump",
        "files": {
            "//usr.bin/ktrdump:ktrdump": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ktrdump:ktrdump.8",
        ],
    },
    {
        "dir": "usr.bin/kyua",
        "files": {
            "//usr.bin/kyua:kyua": "usr/bin:555",
        },
        "man": [
            "//contrib/kyua:doc/kyua-about.1",
            "//contrib/kyua:doc/kyua-config.1",
            "//contrib/kyua:doc/kyua-db-exec.1",
            "//contrib/kyua:doc/kyua-db-migrate.1",
            "//contrib/kyua:doc/kyua-debug.1",
            "//contrib/kyua:doc/kyua-help.1",
            "//contrib/kyua:doc/kyua-list.1",
            "//contrib/kyua:doc/kyua-report-html.1",
            "//contrib/kyua:doc/kyua-report-junit.1",
            "//contrib/kyua:doc/kyua-report.1",
            "//contrib/kyua:doc/kyua-test.1",
            "//contrib/kyua:doc/kyua.1",
            "//contrib/kyua:doc/kyua.conf.5",
            "//contrib/kyua:doc/kyuafile.5",
        ],
    },
    {
        "dir": "usr.bin/lam",
        "files": {
            "//usr.bin/lam:lam": "usr/bin:555",
        },
        "man": [
            "//usr.bin/lam:lam.1",
        ],
    },
    {
        "dir": "usr.bin/last",
        "files": {
            "//usr.bin/last:last": "usr/bin:555",
        },
        "man": [
            "//usr.bin/last:last.1",
        ],
    },
    {
        "dir": "usr.bin/lastcomm",
        "files": {
            "//usr.bin/lastcomm:lastcomm": "usr/bin:555",
        },
        "man": [
            "//usr.bin/lastcomm:lastcomm.1",
        ],
    },
    {
        "dir": "usr.bin/ldd",
        "files": {
            "//usr.bin/ldd:ldd": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ldd:ldd.1",
        ],
    },
    {
        "dir": "usr.bin/leave",
        "files": {
            "//usr.bin/leave:leave": "usr/bin:555",
        },
        "man": [
            "//usr.bin/leave:leave.1",
        ],
    },
    # review: script less-osc8-open.sh not found
    {
        "dir": "usr.bin/less",
        "files": {
            "//usr.bin/less:less": "usr/bin:555",
            "//usr.bin/less:lesspipe.sh": "usr/bin:555",
            "//usr.bin/less:zless.sh": "usr/bin:555",
        },
        "renames": {"lesspipe.sh": "lesspipe", "zless.sh": "zless"},
        "man": [
            "//nix:less.1",
            "//nix:lesskey.5",
        ],
        "mlinks": [
            "less.1 more.1",
        ],
        "links": [
            "usr/bin/more:usr/bin/less",
            "usr/bin/bzless:usr/bin/zless",
            "usr/bin/xzless:usr/bin/zless",
            "usr/bin/lzless:usr/bin/zless",
            "usr/bin/zstdless:usr/bin/zless",
        ],
    },
    {
        "dir": "usr.bin/lessecho",
        "files": {
            "//usr.bin/lessecho:lessecho": "usr/bin:555",
        },
        "man": [
            "//nix:lessecho.1",
        ],
    },
    {
        "dir": "usr.bin/lex",
        "files": {
            "//contrib/flex:src/FlexLexer.h": "usr/include:444",
            "//usr.bin/lex:lex": "usr/bin:555",
        },
        "man": [
            "//usr.bin/lex:lex.1",
        ],
        "mlinks": [
            "lex.1 flex.1",
            "lex.1 flex++.1",
            "lex.1 lex++.1",
        ],
        "links": [
            "usr/bin/lex++:usr/bin/lex",
            "usr/bin/flex:usr/bin/lex",
            "usr/bin/flex++:usr/bin/lex",
        ],
    },
    {
        "dir": "usr.bin/limits",
        "files": {
            "//usr.bin/limits:limits": "usr/bin:555",
        },
        "man": [
            "//usr.bin/limits:limits.1",
        ],
    },
    {
        "dir": "usr.bin/locale",
        "files": {
            "//usr.bin/locale:locale": "usr/bin:555",
        },
        "man": [
            "//usr.bin/locale:locale.1",
        ],
    },
    {
        "dir": "usr.bin/localedef",
        "files": {
            "//usr.bin/localedef:localedef": "usr/bin:555",
        },
        "man": [
            "//usr.bin/localedef:localedef.1",
        ],
    },
    {
        "dir": "usr.bin/localedef/tests",
        "tests": ["//usr.bin/localedef/tests:install", "//usr.bin/localedef/tests:data", "usr/tests/usr.bin/localedef"],
    },
    {
        "dir": "usr.bin/locate/bigram",
        "files": {
            "//usr.bin/locate/bigram:locate.bigram": "usr/libexec:555",
        },
    },
    {
        "dir": "usr.bin/locate/code",
        "files": {
            "//usr.bin/locate/code:locate.code": "usr/libexec:555",
        },
    },
    {
        "dir": "usr.bin/locate/locate",
        "files": {
            "//usr.bin/locate/locate:concatdb.sh": "usr/libexec:555",
            "//usr.bin/locate/locate:locate": "usr/bin:555",
            "//usr.bin/locate/locate:mklocatedb.sh": "usr/libexec:555",
            "//usr.bin/locate/locate:updatedb.sh": "usr/libexec:555",
        },
        "renames": {"concatdb.sh": "concatdb", "mklocatedb.sh": "mklocatedb", "updatedb.sh": "updatedb"},
        "man": [
            "//usr.bin/locate/locate:locate.1",
            "//usr.bin/locate/locate:locate.updatedb.8",
        ],
        "mlinks": [
            "locate.updatedb.8 updatedb.8",
        ],
    },
    {
        "dir": "usr.bin/lock",
        "files": {
            "//usr.bin/lock:lock": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/lock:lock.1",
        ],
    },
    {
        "dir": "usr.bin/lockf",
        "files": {
            "//usr.bin/lockf:lockf": "usr/bin:555",
        },
        "man": [
            "//usr.bin/lockf:lockf.1",
        ],
    },
    {
        "dir": "usr.bin/logger",
        "files": {
            "//usr.bin/logger:logger": "usr/bin:555",
        },
        "man": [
            "//usr.bin/logger:logger.1",
        ],
    },
    {
        "dir": "usr.bin/login",
        "files": {
            "//usr.bin/login:login": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/login:login.1",
        ],
    },
    {
        "dir": "usr.bin/logins",
        "files": {
            "//usr.bin/logins:logins": "usr/bin:555",
        },
        "man": [
            "//usr.bin/logins:logins.1",
        ],
    },
    {
        "dir": "usr.bin/logname",
        "files": {
            "//usr.bin/logname:logname": "usr/bin:555",
        },
        "man": [
            "//usr.bin/logname:logname.1",
        ],
    },
    {
        "dir": "usr.bin/look",
        "files": {
            "//usr.bin/look:look": "usr/bin:555",
        },
        "man": [
            "//usr.bin/look:look.1",
        ],
    },
    {
        "dir": "usr.bin/lorder",
        "files": {
            "//usr.bin/lorder:lorder.sh": "usr/bin:555",
        },
        "renames": {"lorder.sh": "lorder"},
        "man": [
            "//usr.bin/lorder:lorder.1",
        ],
    },
    {
        "dir": "usr.bin/lsvfs",
        "files": {
            "//usr.bin/lsvfs:lsvfs": "usr/bin:555",
        },
        "man": [
            "//usr.bin/lsvfs:lsvfs.1",
        ],
    },
    {
        "dir": "usr.bin/lzmainfo",
        "files": {
            "//usr.bin/lzmainfo:lzmainfo": "usr/bin:555",
        },
        "man": [
            "//contrib/xz:src/lzmainfo/lzmainfo.1",
        ],
    },
    {
        "dir": "usr.bin/m4",
        "files": {
            "//usr.bin/m4:m4": "usr/bin:555",
        },
        "man": [
            "//usr.bin/m4:m4.1",
        ],
    },
    {
        "dir": "usr.bin/mail",
        "files": {
            "//usr.bin/mail:mail": "usr/bin:555",
            "//usr.bin/mail:misc/mail.help": "usr/share/misc:444",
            "//usr.bin/mail:misc/mail.tildehelp": "usr/share/misc:444",
        },
        "man": [
            "//usr.bin/mail:mail.1",
        ],
        "mlinks": [
            "mail.1 Mail.1",
            "mail.1 mailx.1",
        ],
        "links": [
            "usr/bin/Mail:usr/bin/mail",
            "usr/bin/mailx:usr/bin/mail",
        ],
    },
    {
        "dir": "usr.bin/mail/tests",
        "tests": ["//usr.bin/mail/tests:install", "//usr.bin/mail/tests:data", "usr/tests/usr.bin/mail"],
    },
    {
        "dir": "usr.bin/man",
        "files": {
            "//usr.bin/man:man.sh": "usr/bin:555",
        },
        "renames": {"man.sh": "man"},
        "man": [
            "//usr.bin/man:man.1",
            "//usr.bin/man:manpath.1",
            "//usr.bin/man:man.conf.5",
        ],
        "links": [
            "usr/bin/manpath:usr/bin/man",
        ],
    },
    # review: conditional LINKS
    # review: conditional MAN
    # review: conditional MLINKS
    {
        "dir": "usr.bin/mandoc",
        "files": {
            "//usr.bin/mandoc:mandoc": "usr/bin:555",
        },
        "man": [
            "//contrib/mandoc:mandoc.1",
            "//contrib/mandoc:mandoc.db.5",
            "//contrib/mandoc:eqn.7",
            "//contrib/mandoc:mandoc_char.7",
            "//contrib/mandoc:tbl.7",
            "//contrib/mandoc:man.7",
            "//contrib/mandoc:mdoc.7",
            "//contrib/mandoc:roff.7",
        ],
        "mlinks": [
            "mandoc.1 mdocml.1",
        ],
    },
    {
        "dir": "usr.bin/mdo",
        "files": {
            "//usr.bin/mdo:mdo": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mdo:mdo.1",
        ],
    },
    {
        "dir": "usr.bin/mesg",
        "files": {
            "//usr.bin/mesg:mesg": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mesg:mesg.1",
        ],
    },
    # review: MAN token ${PROG}.1
    {
        "dir": "usr.bin/mididump",
        "files": {
            "//usr.bin/mididump:mididump": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/ministat",
        "files": {
            "//usr.bin/ministat:ministat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ministat:ministat.1",
        ],
    },
    {
        "dir": "usr.bin/mkcsmapper",
        "files": {
            "//usr.bin/mkcsmapper:mkcsmapper": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkcsmapper:mkcsmapper.1",
        ],
    },
    {
        "dir": "usr.bin/mkcsmapper_static",
        "files": {
            "//usr.bin/mkcsmapper_static:mkcsmapper_static": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/mkdep",
        "files": {
            "//usr.bin/mkdep:mkdep.gcc.sh": "usr/bin:555",
        },
        "renames": {"mkdep.gcc.sh": "mkdep"},
        "man": [
            "//usr.bin/mkdep:mkdep.1",
        ],
    },
    {
        "dir": "usr.bin/mkesdb",
        "files": {
            "//usr.bin/mkesdb:mkesdb": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkesdb:mkesdb.1",
        ],
    },
    {
        "dir": "usr.bin/mkesdb_static",
        "files": {
            "//usr.bin/mkesdb_static:mkesdb_static": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/mkfifo",
        "files": {
            "//usr.bin/mkfifo:mkfifo": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkfifo:mkfifo.1",
        ],
    },
    {
        "dir": "usr.bin/mkimg",
        "files": {
            "//usr.bin/mkimg:mkimg": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkimg:mkimg.1",
        ],
    },
    {
        "dir": "usr.bin/mkimg/tests",
        "tests": ["//usr.bin/mkimg/tests:install", "//usr.bin/mkimg/tests:data", "usr/tests/usr.bin/mkimg"],
    },
    {
        "dir": "usr.bin/mkstr",
        "files": {
            "//usr.bin/mkstr:mkstr": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkstr:mkstr.1",
        ],
    },
    {
        "dir": "usr.bin/mktemp",
        "files": {
            "//usr.bin/mktemp:mktemp": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mktemp:mktemp.1",
        ],
    },
    {
        "dir": "usr.bin/mkuzip",
        "files": {
            "//usr.bin/mkuzip:mkuzip": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mkuzip:mkuzip.8",
        ],
    },
    {
        "dir": "usr.bin/morse",
        "files": {
            "//usr.bin/morse:morse": "usr/bin:555",
        },
        "man": [
            "//usr.bin/morse:morse.6",
        ],
    },
    {
        "dir": "usr.bin/msgs",
        "files": {
            "//usr.bin/msgs:msgs": "usr/bin:555",
        },
        "man": [
            "//usr.bin/msgs:msgs.1",
        ],
    },
    {
        "dir": "usr.bin/mt",
        "files": {
            "//usr.bin/mt:mt": "usr/bin:555",
        },
        "man": [
            "//usr.bin/mt:mt.1",
        ],
    },
    {
        "dir": "usr.bin/nc",
        "files": {
            "//usr.bin/nc:nc": "usr/bin:555",
        },
        "man": [
            "//contrib/netcat:nc.1",
        ],
    },
    {
        "dir": "usr.bin/ncal",
        "files": {
            "//usr.bin/ncal:ncal": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ncal:ncal.1",
        ],
        "mlinks": [
            "ncal.1 cal.1",
        ],
        "links": [
            "usr/bin/cal:usr/bin/ncal",
        ],
    },
    {
        "dir": "usr.bin/netstat",
        "files": {
            "//usr.bin/netstat:netstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/netstat:netstat.1",
        ],
    },
    # review: conditional BINMODE
    {
        "dir": "usr.bin/newgrp",
        "files": {
            "//usr.bin/newgrp:newgrp": "usr/bin:555",
        },
        "man": [
            "//usr.bin/newgrp:newgrp.1",
        ],
    },
    {
        "dir": "usr.bin/nfsstat",
        "files": {
            "//usr.bin/nfsstat:nfsstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/nfsstat:nfsstat.1",
        ],
    },
    {
        "dir": "usr.bin/nice",
        "files": {
            "//usr.bin/nice:nice": "usr/bin:555",
        },
        "man": [
            "//usr.bin/nice:nice.1",
        ],
    },
    {
        "dir": "usr.bin/nl",
        "files": {
            "//usr.bin/nl:nl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/nl:nl.1",
        ],
    },
    {
        "dir": "usr.bin/nm",
        "files": {
            "//usr.bin/nm:nm": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/nm:nm.1",
        ],
    },
    {
        "dir": "usr.bin/nohup",
        "files": {
            "//usr.bin/nohup:nohup": "usr/bin:555",
        },
        "man": [
            "//usr.bin/nohup:nohup.1",
        ],
    },
    {
        "dir": "usr.bin/number",
        "files": {
            "//usr.bin/number:number": "usr/bin:555",
        },
        "man": [
            "//usr.bin/number:number.6",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/dump_fts",
        "files": {
            "//usr.bin/ofed/infiniband-diags/dump_fts:dump_fts": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/dump_fts.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibaddr",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibaddr:ibaddr": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibaddr.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibcacheedit",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibcacheedit:ibcacheedit": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibcacheedit.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibccconfig",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibccconfig:ibccconfig": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibccconfig.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibccquery",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibccquery:ibccquery": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibccquery.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/iblinkinfo",
        "files": {
            "//usr.bin/ofed/infiniband-diags/iblinkinfo:iblinkinfo": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/iblinkinfo.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibmirror",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibmirror:ibmirror": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibnetdiscover",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibnetdiscover:ibnetdiscover": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibnetdiscover.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibping",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibping:ibping": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibping.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibportstate",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibportstate:ibportstate": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibportstate.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibqueryerrors",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibqueryerrors:ibqueryerrors": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibqueryerrors.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibroute",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibroute:ibroute": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibroute.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibstat",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibstat:ibstat": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibstat.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibsysstat",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibsysstat:ibsysstat": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibsysstat.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/ibtracert",
        "files": {
            "//usr.bin/ofed/infiniband-diags/ibtracert:ibtracert": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/ibtracert.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/perfquery",
        "files": {
            "//usr.bin/ofed/infiniband-diags/perfquery:perfquery": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/perfquery.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/saquery",
        "files": {
            "//usr.bin/ofed/infiniband-diags/saquery:saquery": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/saquery.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/sminfo",
        "files": {
            "//usr.bin/ofed/infiniband-diags/sminfo:sminfo": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/sminfo.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/smpdump",
        "files": {
            "//usr.bin/ofed/infiniband-diags/smpdump:smpdump": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/smpdump.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/smpquery",
        "files": {
            "//usr.bin/ofed/infiniband-diags/smpquery:smpquery": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/smpquery.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/infiniband-diags/vendstat",
        "files": {
            "//usr.bin/ofed/infiniband-diags/vendstat:vendstat": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/infiniband-diags:man/vendstat.8",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/asyncwatch",
        "files": {
            "//usr.bin/ofed/libibverbs/asyncwatch:ibv_asyncwatch": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_asyncwatch.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/devices",
        "files": {
            "//usr.bin/ofed/libibverbs/devices:ibv_devices": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_devices.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/devinfo",
        "files": {
            "//usr.bin/ofed/libibverbs/devinfo:ibv_devinfo": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_devinfo.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/rc_pingpong",
        "files": {
            "//usr.bin/ofed/libibverbs/rc_pingpong:ibv_rc_pingpong": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_rc_pingpong.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/srq_pingpong",
        "files": {
            "//usr.bin/ofed/libibverbs/srq_pingpong:ibv_srq_pingpong": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_srq_pingpong.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/uc_pingpong",
        "files": {
            "//usr.bin/ofed/libibverbs/uc_pingpong:ibv_uc_pingpong": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_uc_pingpong.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/libibverbs/ud_pingpong",
        "files": {
            "//usr.bin/ofed/libibverbs/ud_pingpong:ibv_ud_pingpong": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/libibverbs:man/ibv_ud_pingpong.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/librdmacm/mckey",
        "files": {
            "//usr.bin/ofed/librdmacm/mckey:mckey": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/librdmacm:man/mckey.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/librdmacm/rping",
        "files": {
            "//usr.bin/ofed/librdmacm/rping:rping": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/librdmacm:man/rping.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/librdmacm/ucmatose",
        "files": {
            "//usr.bin/ofed/librdmacm/ucmatose:ucmatose": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/librdmacm:man/ucmatose.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/librdmacm/udaddy",
        "files": {
            "//usr.bin/ofed/librdmacm/udaddy:udaddy": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/librdmacm:man/udaddy.1",
        ],
    },
    {
        "dir": "usr.bin/ofed/opensm",
        "files": {
            "//usr.bin/ofed/opensm:opensm": "usr/bin:555",
        },
        "man": [
            "//contrib/ofed/opensm:man/opensm.8",
        ],
    },
    {
        "dir": "usr.bin/pagesize",
        "files": {
            "//usr.bin/pagesize:pagesize.sh": "usr/bin:555",
        },
        "renames": {"pagesize.sh": "pagesize"},
        "man": [
            "//usr.bin/pagesize:pagesize.1",
        ],
    },
    {
        "dir": "usr.bin/pamtest",
        "files": {
            "//usr.bin/pamtest:pamtest": "usr/bin:555",
        },
        "man": [
            "//contrib/openpam:bin/pamtest/pamtest.1",
        ],
    },
    # review: conditional MLINKS
    # review: conditional SYMLINKS
    {
        "dir": "usr.bin/passwd",
        "files": {
            "//usr.bin/passwd:passwd": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/passwd:passwd.1",
        ],
    },
    {
        "dir": "usr.bin/paste",
        "files": {
            "//usr.bin/paste:paste": "usr/bin:555",
        },
        "man": [
            "//usr.bin/paste:paste.1",
        ],
    },
    {
        "dir": "usr.bin/patch",
        "files": {
            "//usr.bin/patch:patch": "usr/bin:555",
        },
        "man": [
            "//usr.bin/patch:patch.1",
        ],
    },
    {
        "dir": "usr.bin/pathchk",
        "files": {
            "//usr.bin/pathchk:pathchk": "usr/bin:555",
        },
        "man": [
            "//usr.bin/pathchk:pathchk.1",
        ],
    },
    {
        "dir": "usr.bin/perror",
        "files": {
            "//usr.bin/perror:perror": "usr/bin:555",
        },
        "man": [
            "//usr.bin/perror:perror.1",
        ],
    },
    {
        "dir": "usr.bin/pkgconf",
        "files": {
            "//usr.bin/pkgconf:pkgconf": "usr/bin:555",
        },
        "man": [
            "//contrib/pkgconf:man/pkgconf.1",
        ],
        "symlinks": [
            "usr/bin/pkg-config:pkgconf",
        ],
    },
    {
        "dir": "usr.bin/pom",
        "files": {
            "//usr.bin/pom:pom": "usr/bin:555",
        },
        "man": [
            "//usr.bin/pom:pom.6",
        ],
    },
    {
        "dir": "usr.bin/posixmqcontrol",
        "files": {
            "//usr.bin/posixmqcontrol:posixmqcontrol": "usr/bin:555",
        },
        "man": [
            "//usr.bin/posixmqcontrol:posixmqcontrol.1",
        ],
    },
    {
        "dir": "usr.bin/posixshmcontrol",
        "files": {
            "//usr.bin/posixshmcontrol:posixshmcontrol": "usr/bin:555",
        },
        "man": [
            "//usr.bin/posixshmcontrol:posixshmcontrol.1",
        ],
    },
    {
        "dir": "usr.bin/pr",
        "files": {
            "//usr.bin/pr:pr": "usr/bin:555",
        },
        "man": [
            "//usr.bin/pr:pr.1",
        ],
    },
    {
        "dir": "usr.bin/primes",
        "files": {
            "//usr.bin/primes:primes": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/printenv",
        "files": {
            "//usr.bin/printenv:printenv": "usr/bin:555",
        },
        "man": [
            "//usr.bin/printenv:printenv.1",
        ],
    },
    {
        "dir": "usr.bin/printf",
        "files": {
            "//usr.bin/printf:printf": "usr/bin:555",
        },
        "man": [
            "//usr.bin/printf:printf.1",
        ],
    },
    {
        "dir": "usr.bin/proccontrol",
        "files": {
            "//usr.bin/proccontrol:proccontrol": "usr/bin:555",
        },
        "man": [
            "//usr.bin/proccontrol:proccontrol.1",
        ],
    },
    {
        "dir": "usr.bin/procstat",
        "files": {
            "//usr.bin/procstat:procstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/procstat:procstat.1",
        ],
        "mlinks": [
            "procstat.1 pargs.1",
            "procstat.1 penv.1",
            "procstat.1 pwdx.1",
        ],
        "links": [
            "usr/bin/pargs:usr/bin/procstat",
            "usr/bin/penv:usr/bin/procstat",
            "usr/bin/pwdx:usr/bin/procstat",
        ],
    },
    {
        "dir": "usr.bin/procstat/tests",
        "tests": ["//usr.bin/procstat/tests:install", "//usr.bin/procstat/tests:data", "usr/tests/usr.bin/procstat"],
    },
    {
        "dir": "usr.bin/protect",
        "files": {
            "//usr.bin/protect:protect": "usr/bin:555",
        },
        "man": [
            "//usr.bin/protect:protect.1",
        ],
    },
    {
        "dir": "usr.bin/quota",
        "files": {
            "//usr.bin/quota:quota": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/quota:quota.1",
        ],
    },
    {
        "dir": "usr.bin/random",
        "files": {
            "//usr.bin/random:random": "usr/bin:555",
        },
        "man": [
            "//usr.bin/random:random.6",
        ],
    },
    {
        "dir": "usr.bin/rctl",
        "files": {
            "//usr.bin/rctl:rctl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rctl:rctl.8",
        ],
    },
    {
        "dir": "usr.bin/readelf",
        "files": {
            "//usr.bin/readelf:readelf": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/readelf:readelf.1",
        ],
    },
    {
        "dir": "usr.bin/renice",
        "files": {
            "//usr.bin/renice:renice": "usr/bin:555",
        },
        "man": [
            "//usr.bin/renice:renice.8",
        ],
    },
    {
        "dir": "usr.bin/resizewin",
        "files": {
            "//usr.bin/resizewin:resizewin": "usr/bin:555",
        },
        "man": [
            "//usr.bin/resizewin:resizewin.1",
        ],
    },
    {
        "dir": "usr.bin/rev",
        "files": {
            "//usr.bin/rev:rev": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rev:rev.1",
        ],
    },
    {
        "dir": "usr.bin/revoke",
        "files": {
            "//usr.bin/revoke:revoke": "usr/bin:555",
        },
        "man": [
            "//usr.bin/revoke:revoke.1",
        ],
    },
    {
        "dir": "usr.bin/rpcgen",
        "files": {
            "//usr.bin/rpcgen:rpcgen": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rpcgen:rpcgen.1",
        ],
    },
    {
        "dir": "usr.bin/rpcinfo",
        "files": {
            "//usr.bin/rpcinfo:rpcinfo": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rpcinfo:rpcinfo.8",
        ],
    },
    {
        "dir": "usr.bin/rs",
        "files": {
            "//usr.bin/rs:rs": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/runat",
        "files": {
            "//usr.bin/runat:runat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/runat:runat.1",
        ],
    },
    {
        "dir": "usr.bin/rup",
        "files": {
            "//usr.bin/rup:rup": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rup:rup.1",
        ],
    },
    {
        "dir": "usr.bin/ruptime",
        "files": {
            "//usr.bin/ruptime:ruptime": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ruptime:ruptime.1",
        ],
    },
    {
        "dir": "usr.bin/rusers",
        "files": {
            "//usr.bin/rusers:rusers": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rusers:rusers.1",
        ],
    },
    {
        "dir": "usr.bin/rwall",
        "files": {
            "//usr.bin/rwall:rwall": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rwall:rwall.1",
        ],
    },
    {
        "dir": "usr.bin/rwho",
        "files": {
            "//usr.bin/rwho:rwho": "usr/bin:555",
        },
        "man": [
            "//usr.bin/rwho:rwho.1",
        ],
    },
    {
        "dir": "usr.bin/script",
        "files": {
            "//usr.bin/script:script": "usr/bin:555",
        },
        "man": [
            "//usr.bin/script:script.1",
        ],
    },
    {
        "dir": "usr.bin/sdiff",
        "files": {
            "//usr.bin/sdiff:sdiff": "usr/bin:555",
        },
        "man": [
            "//usr.bin/sdiff:sdiff.1",
        ],
    },
    {
        "dir": "usr.bin/sdiotool",
        "files": {
            "//usr.bin/sdiotool:sdiotool": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/sed",
        "files": {
            "//usr.bin/sed:sed": "usr/bin:555",
        },
        "man": [
            "//usr.bin/sed:sed.1",
        ],
    },
    {
        "dir": "usr.bin/seq",
        "files": {
            "//usr.bin/seq:seq": "usr/bin:555",
        },
        "man": [
            "//usr.bin/seq:seq.1",
        ],
    },
    {
        "dir": "usr.bin/showmount",
        "files": {
            "//usr.bin/showmount:showmount": "usr/bin:555",
        },
        "man": [
            "//usr.bin/showmount:showmount.8",
        ],
    },
    {
        "dir": "usr.bin/size",
        "files": {
            "//usr.bin/size:size": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/size:size.1",
        ],
    },
    {
        "dir": "usr.bin/smbutil",
        "files": {
            "//usr.bin/smbutil:smbutil": "usr/bin:555",
        },
        "man": [
            "//contrib/smbfs:smbutil/smbutil.1",
        ],
    },
    {
        "dir": "usr.bin/sockstat",
        "files": {
            "//usr.bin/sockstat:sockstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/sockstat:sockstat.1",
        ],
    },
    {
        "dir": "usr.bin/sockstat/tests",
        "tests": ["//usr.bin/sockstat/tests:install", "//usr.bin/sockstat/tests:data", "usr/tests/usr.bin/sockstat"],
    },
    {
        "dir": "usr.bin/soelim",
        "files": {
            "//usr.bin/soelim:soelim": "usr/bin:555",
        },
        "man": [
            "//usr.bin/soelim:soelim.1",
        ],
    },
    {
        "dir": "usr.bin/sort",
        "files": {
            "//usr.bin/sort:sort": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/spdxtool",
        "files": {
            "//usr.bin/spdxtool:spdxtool": "usr/bin:555",
        },
        "man": [
            "//contrib/pkgconf:man/spdxtool.1",
        ],
    },
    {
        "dir": "usr.bin/split",
        "files": {
            "//usr.bin/split:split": "usr/bin:555",
        },
        "man": [
            "//usr.bin/split:split.1",
        ],
    },
    {
        "dir": "usr.bin/ssh-copy-id",
        "files": {
            "//usr.bin/ssh-copy-id:ssh-copy-id.sh": "usr/bin:555",
        },
        "renames": {"ssh-copy-id.sh": "ssh-copy-id"},
        "man": [
            "//usr.bin/ssh-copy-id:ssh-copy-id.1",
        ],
    },
    {
        "dir": "usr.bin/stat",
        "files": {
            "//usr.bin/stat:stat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/stat:stat.1",
        ],
        "mlinks": [
            "stat.1 readlink.1",
            "stat.1 mountpoint.1",
        ],
        "links": [
            "usr/bin/readlink:usr/bin/stat",
            "usr/bin/mountpoint:usr/bin/stat",
        ],
    },
    {
        "dir": "usr.bin/stdbuf",
        "files": {
            "//usr.bin/stdbuf:stdbuf": "usr/bin:555",
        },
        "man": [
            "//usr.bin/stdbuf:stdbuf.1",
        ],
    },
    {
        "dir": "usr.bin/strings",
        "files": {
            "//usr.bin/strings:strings": "usr/bin:555",
        },
        "man": [
            "//contrib/elftoolchain/strings:strings.1",
        ],
    },
    {
        "dir": "usr.bin/su",
        "files": {
            "//usr.bin/su:su": "usr/bin:4555",
        },
        "man": [
            "//usr.bin/su:su.1",
        ],
    },
    {
        "dir": "usr.bin/systat",
        "files": {
            "//usr.bin/systat:systat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/systat:systat.1",
        ],
    },
    {
        "dir": "usr.bin/tabs",
        "files": {
            "//usr.bin/tabs:tabs": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tabs:tabs.1",
        ],
    },
    {
        "dir": "usr.bin/tail",
        "files": {
            "//usr.bin/tail:tail": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tail:tail.1",
        ],
    },
    {
        "dir": "usr.bin/talk",
        "files": {
            "//usr.bin/talk:talk": "usr/bin:555",
        },
        "man": [
            "//usr.bin/talk:talk.1",
        ],
    },
    {
        "dir": "usr.bin/tar",
        "files": {
            "//usr.bin/tar:bsdtar": "usr/bin:555",
        },
        "man": [
            "//contrib/libarchive:tar/bsdtar.1",
        ],
        "mlinks": [
            "bsdtar.1 tar.1",
        ],
        "symlinks": [
            "usr/bin/tar:bsdtar",
        ],
    },
    {
        "dir": "usr.bin/tcopy",
        "files": {
            "//usr.bin/tcopy:tcopy": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/tee",
        "files": {
            "//usr.bin/tee:tee": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tee:tee.1",
        ],
    },
    {
        "dir": "usr.bin/telnet",
        "files": {
            "//usr.bin/telnet:telnet": "usr/bin:555",
        },
        "man": [
            "//contrib/telnet:telnet/telnet.1",
        ],
    },
    {
        "dir": "usr.bin/tftp",
        "files": {
            "//usr.bin/tftp:tftp": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tftp:tftp.1",
        ],
    },
    {
        "dir": "usr.bin/time",
        "files": {
            "//usr.bin/time:time": "usr/bin:555",
        },
        "man": [
            "//usr.bin/time:time.1",
        ],
    },
    {
        "dir": "usr.bin/tip/tip",
        "files": {
            "//usr.bin/tip/tip:tip": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tip/tip:tip.1",
            "//usr.bin/tip/tip:cu.1",
        ],
        "links": [
            "usr/bin/cu:usr/bin/tip",
        ],
    },
    {
        "dir": "usr.bin/top",
        "files": {
            "//usr.bin/top:top": "usr/bin:555",
        },
        "man": [
            "//usr.bin/top:top.1",
        ],
    },
    {
        "dir": "usr.bin/touch",
        "files": {
            "//usr.bin/touch:touch": "usr/bin:555",
        },
        "man": [
            "//usr.bin/touch:touch.1",
        ],
    },
    {
        "dir": "usr.bin/tr",
        "files": {
            "//usr.bin/tr:tr": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tr:tr.1",
        ],
    },
    {
        "dir": "usr.bin/true",
        "files": {
            "//usr.bin/true:true": "usr/bin:555",
        },
        "man": [
            "//usr.bin/true:true.1",
        ],
    },
    {
        "dir": "usr.bin/truncate",
        "files": {
            "//usr.bin/truncate:truncate": "usr/bin:555",
        },
        "man": [
            "//usr.bin/truncate:truncate.1",
        ],
    },
    {
        "dir": "usr.bin/truss",
        "files": {
            "//usr.bin/truss:truss": "usr/bin:555",
        },
        "man": [
            "//usr.bin/truss:truss.1",
        ],
    },
    {
        "dir": "usr.bin/ts",
        "files": {
            "//usr.bin/ts:ts": "usr/bin:555",
        },
        "man": [
            "//contrib/ts:ts.1",
        ],
    },
    {
        "dir": "usr.bin/tsort",
        "files": {
            "//usr.bin/tsort:tsort": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tsort:tsort.1",
        ],
    },
    {
        "dir": "usr.bin/tty",
        "files": {
            "//usr.bin/tty:tty": "usr/bin:555",
        },
        "man": [
            "//usr.bin/tty:tty.1",
        ],
    },
    {
        "dir": "usr.bin/ul",
        "files": {
            "//usr.bin/ul:ul": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ul:ul.1",
        ],
    },
    {
        "dir": "usr.bin/uname",
        "files": {
            "//usr.bin/uname:uname": "usr/bin:555",
        },
        "man": [
            "//usr.bin/uname:uname.1",
        ],
    },
    {
        "dir": "usr.bin/unexpand",
        "files": {
            "//usr.bin/unexpand:unexpand": "usr/bin:555",
        },
    },
    # review: script unifdefall.sh not found
    {
        "dir": "usr.bin/unifdef",
        "files": {
            "//usr.bin/unifdef:unifdef": "usr/bin:555",
        },
        "man": [
            "//contrib/unifdef:unifdef.1",
        ],
        "mlinks": [
            "unifdef.1 unifdefall.1",
        ],
    },
    {
        "dir": "usr.bin/uniq",
        "files": {
            "//usr.bin/uniq:uniq": "usr/bin:555",
        },
        "man": [
            "//usr.bin/uniq:uniq.1",
        ],
    },
    {
        "dir": "usr.bin/units",
        "files": {
            "//usr.bin/units:definitions.units": "usr/share/misc:444",
            "//usr.bin/units:units": "usr/bin:555",
        },
        "man": [
            "//usr.bin/units:units.1",
        ],
    },
    {
        "dir": "usr.bin/unvis",
        "files": {
            "//usr.bin/unvis:unvis": "usr/bin:555",
        },
        "man": [
            "//contrib/unvis:unvis.1",
        ],
    },
    {
        "dir": "usr.bin/unzip",
        "files": {
            "//usr.bin/unzip:bsdunzip": "usr/bin:555",
        },
        "man": [
            "//contrib/libarchive:unzip/bsdunzip.1",
        ],
        "mlinks": [
            "bsdunzip.1 unzip.1",
        ],
        "symlinks": [
            "usr/bin/unzip:bsdunzip",
        ],
    },
    {
        "dir": "usr.bin/usbhidaction",
        "files": {
            "//usr.bin/usbhidaction:usbhidaction": "usr/bin:555",
        },
        "man": [
            "//usr.bin/usbhidaction:usbhidaction.1",
        ],
    },
    {
        "dir": "usr.bin/usbhidctl",
        "files": {
            "//usr.bin/usbhidctl:usbhidctl": "usr/bin:555",
        },
        "man": [
            "//usr.bin/usbhidctl:usbhidctl.1",
        ],
    },
    {
        "dir": "usr.bin/users",
        "files": {
            "//usr.bin/users:users": "usr/bin:555",
        },
    },
    {
        "dir": "usr.bin/vacation",
        "files": {
            "//usr.bin/vacation:vacation": "usr/bin:555",
        },
        "man": [
            "//contrib/sendmail/vacation:vacation.1",
        ],
    },
    # review: MAN token ${SRCDIR}/man/vi.1
    {
        "dir": "usr.bin/vi",
        "files": {
            "//usr.bin/vi:nvi": "usr/bin:555",
        },
        "mlinks": [
            "vi.1 ex.1",
            "vi.1 view.1",
            "vi.1 nex.1",
            "vi.1 nview.1",
            "vi.1 nvi.1",
        ],
        "links": [
            "usr/bin/nex:usr/bin/nvi",
            "usr/bin/nview:usr/bin/nvi",
            "usr/bin/vi:usr/bin/nvi",
            "usr/bin/ex:usr/bin/nex",
            "usr/bin/view:usr/bin/nvi",
        ],
    },
    {
        "dir": "usr.bin/vis",
        "files": {
            "//usr.bin/vis:vis": "usr/bin:555",
        },
        "man": [
            "//contrib/vis:vis.1",
        ],
    },
    {
        "dir": "usr.bin/vmstat",
        "files": {
            "//usr.bin/vmstat:vmstat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/vmstat:vmstat.8",
        ],
    },
    {
        "dir": "usr.bin/vtfontcvt",
        "files": {
            "//usr.bin/vtfontcvt:vtfontcvt": "usr/bin:555",
        },
        "man": [
            "//usr.bin/vtfontcvt:vtfontcvt.8",
        ],
    },
    {
        "dir": "usr.bin/w",
        "files": {
            "//usr.bin/w:w": "usr/bin:555",
        },
        "man": [
            "//usr.bin/w:w.1",
            "//usr.bin/w:uptime.1",
        ],
        "links": [
            "usr/bin/uptime:usr/bin/w",
        ],
    },
    {
        "dir": "usr.bin/wc",
        "files": {
            "//usr.bin/wc:wc": "usr/bin:555",
        },
        "man": [
            "//usr.bin/wc:wc.1",
        ],
    },
    {
        "dir": "usr.bin/wg",
        "files": {
            "//usr.bin/wg:wg": "usr/bin:555",
        },
        "man": [
            "//contrib/wireguard-tools:man/wg.8",
        ],
    },
    {
        "dir": "usr.bin/what",
        "files": {
            "//usr.bin/what:what": "usr/bin:555",
        },
        "man": [
            "//usr.bin/what:what.1",
        ],
    },
    {
        "dir": "usr.bin/whereis",
        "files": {
            "//usr.bin/whereis:whereis": "usr/bin:555",
        },
        "man": [
            "//usr.bin/whereis:whereis.1",
        ],
    },
    {
        "dir": "usr.bin/which",
        "files": {
            "//usr.bin/which:which": "usr/bin:555",
        },
        "man": [
            "//usr.bin/which:which.1",
        ],
    },
    {
        "dir": "usr.bin/who",
        "files": {
            "//usr.bin/who:who": "usr/bin:555",
        },
        "man": [
            "//usr.bin/who:who.1",
        ],
    },
    {
        "dir": "usr.bin/whois",
        "files": {
            "//usr.bin/whois:whois": "usr/bin:555",
        },
        "man": [
            "//usr.bin/whois:whois.1",
        ],
    },
    {
        "dir": "usr.bin/write",
        "files": {
            "//usr.bin/write:write": "usr/bin:2555",
        },
        "man": [
            "//usr.bin/write:write.1",
        ],
    },
    {
        "dir": "usr.bin/xargs",
        "files": {
            "//usr.bin/xargs:xargs": "usr/bin:555",
        },
        "man": [
            "//usr.bin/xargs:xargs.1",
        ],
    },
    # review: member install is not a PROG of the Makefile (build tool or test): not installed
    # review: PROG ['xinstall'] has no member
    {
        "dir": "usr.bin/xinstall",
        "man": [
            "//usr.bin/xinstall:install.1",
        ],
    },
    {
        "dir": "usr.bin/xo",
        "files": {
            "//usr.bin/xo:xo": "usr/bin:555",
        },
        "man": [
            "//contrib/libxo/xo:xo.1",
        ],
    },
    # review: FILES token ${INTERNAL_FILES}
    # review: FILES token ${EXTERNAL_FILES}
    {
        "dir": "usr.bin/xohtml",
        "files": {
            "//usr.bin/xohtml:xohtml.sh": "usr/bin:555",
        },
        "renames": {"xohtml.sh": "xohtml"},
        "man": [
            "//contrib/libxo/xohtml:xohtml.1",
        ],
    },
    # review: script xolint.pl not found
    {
        "dir": "usr.bin/xolint",
        "man": [
            "//contrib/libxo/xolint:xolint.1",
        ],
    },
    {
        "dir": "usr.bin/xopo",
        "files": {
            "//usr.bin/xopo:xopo": "usr/bin:555",
        },
        "man": [
            "//contrib/libxo/xopo:xopo.1",
        ],
    },
    {
        "dir": "usr.bin/xstr",
        "files": {
            "//usr.bin/xstr:xstr": "usr/bin:555",
        },
        "man": [
            "//usr.bin/xstr:xstr.1",
        ],
    },
    {
        "dir": "usr.bin/xz",
        "files": {
            "//usr.bin/xz:xz": "usr/bin:555",
        },
        "man": [
            "//contrib/xz:src/xz/xz.1",
        ],
        "mlinks": [
            "xz.1 unxz.1",
            "xz.1 lzma.1",
            "xz.1 unlzma.1",
            "xz.1 xzcat.1",
            "xz.1 lzcat.1",
        ],
        "links": [
            "usr/bin/unxz:usr/bin/xz",
            "usr/bin/lzma:usr/bin/xz",
            "usr/bin/unlzma:usr/bin/xz",
            "usr/bin/xzcat:usr/bin/xz",
            "usr/bin/lzcat:usr/bin/xz",
        ],
    },
    {
        "dir": "usr.bin/xzdec",
        "files": {
            "//usr.bin/xzdec:xzdec": "usr/bin:555",
        },
        "man": [
            "//contrib/xz:src/xzdec/xzdec.1",
        ],
        "mlinks": [
            "xzdec.1 lzmadec.1",
        ],
        "links": [
            "usr/bin/lzdec:usr/bin/xzdec",
        ],
    },
    {
        "dir": "usr.bin/yacc",
        "files": {
            "//usr.bin/yacc:yacc": "usr/bin:555",
        },
        "man": [
            "//contrib/byacc:yacc.1",
        ],
        "mlinks": [
            "yacc.1 byacc.1",
        ],
        "links": [
            "usr/bin/byacc:usr/bin/yacc",
        ],
    },
    {
        "dir": "usr.bin/yacc/tests",
        "tests": ["//usr.bin/yacc/tests:install", "//usr.bin/yacc/tests:data", "usr/tests/usr.bin/yacc"],
        "files": {
            "//usr.bin/yacc/tests:yacc_data": "usr/tests/usr.bin/yacc/yacc:444",
        },
    },
    {
        "dir": "usr.bin/yes",
        "files": {
            "//usr.bin/yes:yes": "usr/bin:555",
        },
        "man": [
            "//usr.bin/yes:yes.1",
        ],
    },
    {
        "dir": "usr.bin/ypcat",
        "files": {
            "//usr.bin/ypcat:ypcat": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ypcat:ypcat.1",
        ],
    },
    {
        "dir": "usr.bin/ypmatch",
        "files": {
            "//usr.bin/ypmatch:ypmatch": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ypmatch:ypmatch.1",
        ],
    },
    {
        "dir": "usr.bin/ypwhich",
        "files": {
            "//usr.bin/ypwhich:ypwhich": "usr/bin:555",
        },
        "man": [
            "//usr.bin/ypwhich:ypwhich.1",
        ],
    },
    {
        "dir": "usr.bin/zstd",
        "files": {
            "//usr.bin/zstd:zstd": "usr/bin:555",
        },
        "man": [
            "//sys/contrib/zstd:programs/zstd.1",
        ],
        "mlinks": [
            "zstd.1 unzstd.1",
            "zstd.1 zstdcat.1",
            "zstd.1 zstdmt.1",
        ],
        "links": [
            "usr/bin/unzstd:usr/bin/zstd",
            "usr/bin/zstdcat:usr/bin/zstd",
            "usr/bin/zstdmt:usr/bin/zstd",
        ],
    },
]
