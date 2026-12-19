"""Install layouts of the bin/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "bin/cat",
        "files": {
            "//bin/cat:cat": "bin:555",
        },
        "man": [
            "//bin/cat:cat.1",
        ],
    },
    {
        "dir": "bin/chflags",
        "files": {
            "//bin/chflags:chflags": "bin:555",
        },
        "man": [
            "//bin/chflags:chflags.1",
        ],
    },
    {
        "dir": "bin/chio",
        "files": {
            "//bin/chio:chio": "bin:555",
        },
        "man": [
            "//bin/chio:chio.1",
        ],
    },
    {
        "dir": "bin/chmod",
        "files": {
            "//bin/chmod:chmod": "bin:555",
        },
        "man": [
            "//bin/chmod:chmod.1",
        ],
    },
    {
        "dir": "bin/cp",
        "files": {
            "//bin/cp:cp": "bin:555",
        },
        "man": [
            "//bin/cp:cp.1",
        ],
    },
    {
        "dir": "bin/cpuset",
        "files": {
            "//bin/cpuset:cpuset": "bin:555",
        },
        "man": [
            "//bin/cpuset:cpuset.1",
        ],
        "symlinks": [
            "usr/bin/cpuset:../../bin/cpuset",
        ],
    },
    {
        "dir": "bin/csh",
        "files": {
            "//bin/csh:csh": "bin:555",
            "//bin/csh:csh.cshrc": "etc:644",
            "//bin/csh:csh.login": "etc:644",
            "//bin/csh:csh.logout": "etc:644",
            "//bin/csh:dot.cshrc": "root:644",
            "//bin/csh:dot.login": "root:644",
            "//contrib/tcsh:complete.tcsh": "usr/share/examples/tcsh:444",
            "//contrib/tcsh:csh-mode.el": "usr/share/examples/tcsh:444",
        },
        "renames": {"dot.cshrc": ".cshrc", "dot.login": ".login"},
        "man": [
            "//nix:csh.1",
        ],
        "mlinks": [
            "csh.1 tcsh.1",
        ],
        "links": [
            "bin/tcsh:bin/csh",
        ],
    },
    {
        "dir": "bin/date",
        "files": {
            "//bin/date:date": "bin:555",
        },
        "man": [
            "//bin/date:date.1",
        ],
    },
    {
        "dir": "bin/dd",
        "files": {
            "//bin/dd:dd": "bin:555",
        },
        "man": [
            "//bin/dd:dd.1",
        ],
    },
    {
        "dir": "bin/df",
        "files": {
            "//bin/df:df": "bin:555",
        },
        "man": [
            "//bin/df:df.1",
        ],
    },
    {
        "dir": "bin/domainname",
        "files": {
            "//bin/domainname:domainname": "bin:555",
        },
        "man": [
            "//bin/domainname:domainname.1",
        ],
    },
    {
        "dir": "bin/echo",
        "files": {
            "//bin/echo:echo": "bin:555",
        },
        "man": [
            "//bin/echo:echo.1",
        ],
    },
    {
        "dir": "bin/ed",
        "files": {
            "//bin/ed:ed": "bin:555",
        },
        "man": [
            "//bin/ed:ed.1",
        ],
        "mlinks": [
            "ed.1 red.1",
        ],
        "links": [
            "bin/red:bin/ed",
        ],
    },
    {
        "dir": "bin/expr",
        "files": {
            "//bin/expr:expr": "bin:555",
        },
        "man": [
            "//bin/expr:expr.1",
        ],
    },
    # review: script freebsd-version not found
    {
        "dir": "bin/freebsd-version",
        "man": [
            "//bin/freebsd-version:freebsd-version.1",
        ],
    },
    {
        "dir": "bin/getfacl",
        "files": {
            "//bin/getfacl:getfacl": "bin:555",
        },
        "man": [
            "//bin/getfacl:getfacl.1",
        ],
    },
    {
        "dir": "bin/hostname",
        "files": {
            "//bin/hostname:hostname": "bin:555",
        },
        "man": [
            "//bin/hostname:hostname.1",
        ],
    },
    {
        "dir": "bin/kenv",
        "files": {
            "//bin/kenv:kenv": "bin:555",
        },
        "man": [
            "//bin/kenv:kenv.1",
        ],
    },
    {
        "dir": "bin/kill",
        "files": {
            "//bin/kill:kill": "bin:555",
        },
        "man": [
            "//bin/kill:kill.1",
        ],
    },
    {
        "dir": "bin/ln",
        "files": {
            "//bin/ln:ln": "bin:555",
        },
        "man": [
            "//bin/ln:ln.1",
            "//bin/ln:symlink.7",
        ],
        "mlinks": [
            "ln.1 link.1",
        ],
        "links": [
            "bin/link:bin/ln",
        ],
    },
    {
        "dir": "bin/ls",
        "files": {
            "//bin/ls:ls": "bin:555",
        },
        "man": [
            "//bin/ls:ls.1",
        ],
    },
    {
        "dir": "bin/mkdir",
        "files": {
            "//bin/mkdir:mkdir": "bin:555",
        },
        "man": [
            "//bin/mkdir:mkdir.1",
        ],
    },
    {
        "dir": "bin/mv",
        "files": {
            "//bin/mv:mv": "bin:555",
        },
        "man": [
            "//bin/mv:mv.1",
        ],
    },
    {
        "dir": "bin/nproc",
        "files": {
            "//bin/nproc:nproc": "bin:555",
        },
        "man": [
            "//bin/nproc:nproc.1",
        ],
    },
    {
        "dir": "bin/pax",
        "files": {
            "//bin/pax:pax": "bin:555",
        },
        "man": [
            "//bin/pax:pax.1",
        ],
    },
    {
        "dir": "bin/pkill",
        "files": {
            "//bin/pkill:pkill": "bin:555",
        },
        "man": [
            "//bin/pkill:pkill.1",
        ],
        "mlinks": [
            "pkill.1 pgrep.1",
        ],
        "links": [
            "bin/pgrep:bin/pkill",
        ],
        "symlinks": [
            "usr/bin/pkill:../../bin/pkill",
            "usr/bin/pgrep:../../bin/pgrep",
        ],
    },
    {
        "dir": "bin/pkill/tests",
        "tests": ["//bin/pkill/tests:install", "//bin/pkill/tests:data", "usr/tests/bin/pkill"],
    },
    {
        "dir": "bin/ps",
        "files": {
            "//bin/ps:ps": "bin:555",
        },
        "man": [
            "//bin/ps:ps.1",
        ],
    },
    {
        "dir": "bin/pwait",
        "files": {
            "//bin/pwait:pwait": "bin:555",
        },
        "man": [
            "//bin/pwait:pwait.1",
        ],
    },
    {
        "dir": "bin/pwait/tests",
        "tests": ["//bin/pwait/tests:install", "//bin/pwait/tests:data", "usr/tests/bin/pwait"],
    },
    {
        "dir": "bin/pwd",
        "files": {
            "//bin/pwd:pwd": "bin:555",
        },
        "man": [
            "//bin/pwd:pwd.1",
        ],
    },
    {
        "dir": "bin/realpath",
        "files": {
            "//bin/realpath:realpath": "bin:555",
        },
        "man": [
            "//bin/realpath:realpath.1",
        ],
    },
    {
        "dir": "bin/rm",
        "files": {
            "//bin/rm:rm": "bin:555",
        },
        "man": [
            "//bin/rm:rm.1",
        ],
        "mlinks": [
            "rm.1 unlink.1",
        ],
        "links": [
            "bin/unlink:bin/rm",
        ],
    },
    {
        "dir": "bin/rmail",
        "files": {
            "//bin/rmail:rmail": "bin:555",
        },
        "man": [
            "//contrib/sendmail/rmail:rmail.8",
        ],
    },
    {
        "dir": "bin/rmdir",
        "files": {
            "//bin/rmdir:rmdir": "bin:555",
        },
        "man": [
            "//bin/rmdir:rmdir.1",
        ],
    },
    {
        "dir": "bin/setfacl",
        "files": {
            "//bin/setfacl:setfacl": "bin:555",
        },
        "man": [
            "//bin/setfacl:setfacl.1",
        ],
    },
    {
        "dir": "bin/sh",
        "files": {
            "//bin/sh:dot.profile": "root:644",
            "//bin/sh:dot.shrc": "root:644",
            "//bin/sh:profile": "etc:644",
            "//bin/sh:sh": "bin:555",
        },
        "renames": {"dot.profile": ".profile", "dot.shrc": ".shrc"},
        "man": [
            "//bin/sh:sh.1",
        ],
    },
    {
        "dir": "bin/sleep",
        "files": {
            "//bin/sleep:sleep": "bin:555",
        },
        "man": [
            "//bin/sleep:sleep.1",
        ],
    },
    {
        "dir": "bin/stty",
        "files": {
            "//bin/stty:stty": "bin:555",
        },
        "man": [
            "//bin/stty:stty.1",
        ],
    },
    {
        "dir": "bin/sync",
        "files": {
            "//bin/sync:sync": "bin:555",
        },
        "man": [
            "//bin/sync:sync.8",
        ],
    },
    {
        "dir": "bin/test",
        "files": {
            "//bin/test:test": "bin:555",
        },
        "man": [
            "//bin/test:test.1",
        ],
        "mlinks": [
            "test.1 [.1",
        ],
        "links": [
            "bin/[:bin/test",
        ],
    },
    {
        "dir": "bin/timeout",
        "files": {
            "//bin/timeout:timeout": "bin:555",
        },
        "man": [
            "//bin/timeout:timeout.1",
        ],
        "symlinks": [
            "usr/bin/timeout:../../bin/timeout",
        ],
    },
    {
        "dir": "bin/uuidgen",
        "files": {
            "//bin/uuidgen:uuidgen": "bin:555",
        },
        "man": [
            "//bin/uuidgen:uuidgen.1",
        ],
    },
]
