"""Install layouts of the tests/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "tests/include",
        "tests": ["//tests/include:install", "//tests/include:data", "usr/tests/include"],
    },
    {
        "dir": "tests/oclo",
        "tests": ["//tests/oclo:install", "//tests/oclo:data", "usr/tests/cddl/oclo"],
    },
    {
        "dir": "tests/sys/acl",
        "tests": ["//tests/sys/acl:install", "//tests/sys/acl:data", "usr/tests/sys/acl"],
    },
    {
        "dir": "tests/sys/aio",
        "tests": ["//tests/sys/aio:install", "//tests/sys/aio:data", "usr/tests/sys/aio"],
    },
    {
        "dir": "tests/sys/arch/amd64",
        "tests": ["//tests/sys/arch/amd64:install", "//tests/sys/arch/amd64:data", "usr/tests/sys/arch/amd64"],
    },
    {
        "dir": "tests/sys/auditpipe",
        "tests": ["//tests/sys/auditpipe:install", "//tests/sys/auditpipe:data", "usr/tests/sys/auditpipe"],
    },
    {
        "dir": "tests/sys/capsicum",
        "tests": ["//tests/sys/capsicum:install", "//tests/sys/capsicum:data", "usr/tests/sys/capsicum"],
    },
    {
        "dir": "tests/sys/cddl/zfs/tests/txg_integrity",
        "tests": ["//tests/sys/cddl/zfs/tests/txg_integrity:install", "//tests/sys/cddl/zfs/tests/txg_integrity:data", "usr/tests/sys/cddl/zfs/tests/txg_integrity"],
    },
    {
        "dir": "tests/sys/common",
        "tests": ["//tests/sys/common:install", "//tests/sys/common:data", "usr/tests/sys/common"],
    },
    {
        "dir": "tests/sys/cpuctl",
        "tests": ["//tests/sys/cpuctl:install", "//tests/sys/cpuctl:data", "usr/tests/sys/cpuctl"],
    },
    {
        "dir": "tests/sys/fifo",
        "tests": ["//tests/sys/fifo:install", "//tests/sys/fifo:data", "usr/tests/sys/fifo"],
    },
    {
        "dir": "tests/sys/file",
        "tests": ["//tests/sys/file:install", "//tests/sys/file:data", "usr/tests/sys/file"],
    },
    {
        "dir": "tests/sys/filemon",
        "tests": ["//tests/sys/filemon:install", "//tests/sys/filemon:data", "usr/tests/sys/filemon"],
    },
    {
        "dir": "tests/sys/fs/fdescfs",
        "tests": ["//tests/sys/fs/fdescfs:install", "//tests/sys/fs/fdescfs:data", "usr/tests/sys/fs/fdescfs"],
    },
    {
        "dir": "tests/sys/fs/tarfs",
        "tests": ["//tests/sys/fs/tarfs:install", "//tests/sys/fs/tarfs:data", "usr/tests/sys/fs/tarfs"],
    },
    {
        "dir": "tests/sys/fs/ufs",
        "tests": ["//tests/sys/fs/ufs:install", "//tests/sys/fs/ufs:data", "usr/tests/sys/fs/ufs"],
    },
    {
        "dir": "tests/sys/kern/pipe",
        "tests": ["//tests/sys/kern/pipe:install", "//tests/sys/kern/pipe:data", "usr/tests/sys/kern/pipe"],
    },
    {
        "dir": "tests/sys/kern/tty",
        "tests": ["//tests/sys/kern/tty:install", "//tests/sys/kern/tty:data", "usr/tests/sys/kern/tty"],
    },
    {
        "dir": "tests/sys/kqueue",
        "tests": ["//tests/sys/kqueue:install", "//tests/sys/kqueue:data", "usr/tests/sys/kqueue"],
    },
    {
        "dir": "tests/sys/kqueue/libkqueue",
        "tests": ["//tests/sys/kqueue/libkqueue:install", "//tests/sys/kqueue/libkqueue:data", "usr/tests/sys/kqueue/libkqueue"],
    },
    {
        "dir": "tests/sys/mac/bsdextended",
        "tests": ["//tests/sys/mac/bsdextended:install", "//tests/sys/mac/bsdextended:data", "usr/tests/sys/mac/bsdextended"],
    },
    {
        "dir": "tests/sys/mac/do",
        "tests": ["//tests/sys/mac/do:install", "//tests/sys/mac/do:data", "usr/tests/sys/mac/do"],
    },
    {
        "dir": "tests/sys/mac/portacl",
        "tests": ["//tests/sys/mac/portacl:install", "//tests/sys/mac/portacl:data", "usr/tests/sys/mac/portacl"],
    },
    {
        "dir": "tests/sys/mqueue",
        "tests": ["//tests/sys/mqueue:install", "//tests/sys/mqueue:data", "usr/tests/sys/mqueue"],
    },
    {
        "dir": "tests/sys/net",
        "tests": ["//tests/sys/net:install", "//tests/sys/net:data", "usr/tests/sys/net"],
    },
    {
        "dir": "tests/sys/net/bpf",
        "tests": ["//tests/sys/net/bpf:install", "//tests/sys/net/bpf:data", "usr/tests/sys/net/bpf"],
    },
    {
        "dir": "tests/sys/net/if_ovpn",
        "tests": ["//tests/sys/net/if_ovpn:install", "//tests/sys/net/if_ovpn:data", "usr/tests/sys/net/if_ovpn"],
    },
    {
        "dir": "tests/sys/net/routing",
        "tests": ["//tests/sys/net/routing:install", "//tests/sys/net/routing:data", "usr/tests/sys/net/routing"],
    },
    {
        "dir": "tests/sys/netgraph",
        "tests": ["//tests/sys/netgraph:install", "//tests/sys/netgraph:data", "usr/tests/sys/netgraph"],
    },
    {
        "dir": "tests/sys/netinet",
        "tests": ["//tests/sys/netinet:install", "//tests/sys/netinet:data", "usr/tests/sys/netinet"],
    },
    {
        "dir": "tests/sys/netinet/libalias",
        "tests": ["//tests/sys/netinet/libalias:install", "//tests/sys/netinet/libalias:data", "usr/tests/sys/netinet/libalias"],
    },
    {
        "dir": "tests/sys/netinet6",
        "tests": ["//tests/sys/netinet6:install", "//tests/sys/netinet6:data", "usr/tests/sys/netinet6"],
    },
    {
        "dir": "tests/sys/netmap",
        "tests": ["//tests/sys/netmap:install", "//tests/sys/netmap:data", "usr/tests/sys/netmap"],
    },
    {
        "dir": "tests/sys/netpfil/common",
        "tests": ["//tests/sys/netpfil/common:install", "//tests/sys/netpfil/common:data", "usr/tests/sys/netpfil/common"],
    },
    {
        "dir": "tests/sys/netpfil/ipfw",
        "tests": ["//tests/sys/netpfil/ipfw:install", "//tests/sys/netpfil/ipfw:data", "usr/tests/sys/netpfil/ipfw"],
    },
    {
        "dir": "tests/sys/netpfil/pf/ioctl",
        "tests": ["//tests/sys/netpfil/pf/ioctl:install", "//tests/sys/netpfil/pf/ioctl:data", "usr/tests/sys/netpfil/pf/ioctl"],
    },
    {
        "dir": "tests/sys/pmc",
        "tests": ["//tests/sys/pmc:install", "//tests/sys/pmc:data", "usr/tests/sys/pmc"],
    },
    {
        "dir": "tests/sys/pmc/amd",
        "tests": ["//tests/sys/pmc/amd:install", "//tests/sys/pmc/amd:data", "usr/tests/sys/pmc/amd"],
    },
    {
        "dir": "tests/sys/posixshm",
        "tests": ["//tests/sys/posixshm:install", "//tests/sys/posixshm:data", "usr/tests/sys/posixshm"],
    },
    {
        "dir": "tests/sys/ses",
        "tests": ["//tests/sys/ses:install", "//tests/sys/ses:data", "usr/tests/sys/ses"],
    },
    {
        "dir": "tests/sys/sys",
        "tests": ["//tests/sys/sys:install", "//tests/sys/sys:data", "usr/tests/sys/sys"],
    },
    {
        "dir": "tests/sys/vfs",
        "tests": ["//tests/sys/vfs:install", "//tests/sys/vfs:data", "usr/tests/sys/vfs"],
    },
    {
        "dir": "tests/sys/vm",
        "tests": ["//tests/sys/vm:install", "//tests/sys/vm:data", "usr/tests/sys/vm"],
    },
]
