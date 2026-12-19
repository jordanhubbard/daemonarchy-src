"""Install layouts of the sbin/ components, drafted by nix/gen-components.py from their Makefiles and settled by hand."""
COMPONENTS = [
    {
        "dir": "sbin/adjkerntz",
        "files": {
            "//sbin/adjkerntz:adjkerntz": "sbin:555",
        },
        "man": [
            "//sbin/adjkerntz:adjkerntz.8",
        ],
    },
    {
        "dir": "sbin/bectl",
        "files": {
            "//sbin/bectl:bectl": "sbin:555",
        },
        "man": [
            "//sbin/bectl:bectl.8",
        ],
    },
    # review: conditional LINKS
    # review: conditional MLINKS
    {
        "dir": "sbin/bsdlabel",
        "files": {
            "//sbin/bsdlabel:bsdlabel": "sbin:555",
        },
        "man": [
            "//sbin/bsdlabel:bsdlabel.8",
        ],
    },
    {
        "dir": "sbin/camcontrol",
        "files": {
            "//sbin/camcontrol:camcontrol": "sbin:555",
        },
        "man": [
            "//sbin/camcontrol:camcontrol.8",
        ],
    },
    {
        "dir": "sbin/ccdconfig",
        "files": {
            "//sbin/ccdconfig:ccdconfig": "sbin:555",
        },
        "man": [
            "//sbin/ccdconfig:ccdconfig.8",
        ],
    },
    {
        "dir": "sbin/clri",
        "files": {
            "//sbin/clri:clri": "sbin:555",
        },
        "man": [
            "//sbin/clri:clri.8",
        ],
    },
    {
        "dir": "sbin/comcontrol",
        "files": {
            "//sbin/comcontrol:comcontrol": "sbin:555",
        },
        "man": [
            "//sbin/comcontrol:comcontrol.8",
        ],
    },
    {
        "dir": "sbin/conscontrol",
        "files": {
            "//sbin/conscontrol:conscontrol": "sbin:555",
        },
        "man": [
            "//sbin/conscontrol:conscontrol.8",
        ],
    },
    {
        "dir": "sbin/ddb",
        "files": {
            "//sbin/ddb:ddb": "sbin:555",
        },
        "man": [
            "//sbin/ddb:ddb.8",
        ],
    },
    {
        "dir": "sbin/decryptcore",
        "files": {
            "//sbin/decryptcore:decryptcore": "sbin:555",
        },
        "man": [
            "//sbin/decryptcore:decryptcore.8",
        ],
    },
    # review: conditional CONFGROUPS
    {
        "dir": "sbin/devd",
        "files": {
            "//sbin/devd:asus.conf": "etc/devd:644",
            "//sbin/devd:autofs.conf": "etc/devd:644",
            "//sbin/devd:bluetooth.conf": "etc/devd:644",
            "//sbin/devd:devd": "sbin:555",
            "//sbin/devd:devd.conf": "etc:644",
            "//sbin/devd:devmatch.conf": "etc/devd:644",
            "//sbin/devd:dhclient.conf": "etc/devd:644",
            "//sbin/devd:growfs_postboot.conf": "etc/devd:644",
            "//sbin/devd:hyperv.conf": "etc/devd:644",
            "//sbin/devd:moused.conf": "etc/devd:644",
            "//sbin/devd:nvmf.conf": "etc/devd:644",
            "//sbin/devd:snd.conf": "etc/devd:644",
            "//sbin/devd:syscons.conf": "etc/devd:644",
            "//sbin/devd:uath.conf": "etc/devd:644",
            "//sbin/devd:ulpt.conf": "etc/devd:644",
            "//sbin/devd:zfs.conf": "etc/devd:644",
        },
        "man": [
            "//sbin/devd:devd.8",
            "//sbin/devd:devd.conf.5",
        ],
    },
    {
        "dir": "sbin/devd/tests",
        "tests": ["//sbin/devd/tests:install", "//sbin/devd/tests:data", "usr/tests/sbin/devd"],
    },
    {
        "dir": "sbin/devfs",
        "files": {
            "//sbin/devfs:devfs": "sbin:555",
        },
        "man": [
            "//sbin/devfs:devfs.8",
        ],
    },
    {
        "dir": "sbin/devmatch",
        "files": {
            "//sbin/devmatch:devmatch": "sbin:555",
        },
        "man": [
            "//sbin/devmatch:devmatch.8",
        ],
    },
    {
        "dir": "sbin/dhclient",
        "files": {
            "//sbin/dhclient:dhclient": "sbin:555",
            "//sbin/dhclient:dhclient-script": "sbin:555",
        },
        "man": [
            "//sbin/dhclient:dhclient.8",
            "//sbin/dhclient:dhclient.conf.5",
            "//sbin/dhclient:dhclient.leases.5",
            "//sbin/dhclient:dhcp-options.5",
            "//sbin/dhclient:dhclient-script.8",
        ],
    },
    {
        "dir": "sbin/dmesg",
        "files": {
            "//sbin/dmesg:dmesg": "sbin:555",
        },
        "man": [
            "//sbin/dmesg:dmesg.8",
        ],
    },
    {
        "dir": "sbin/dump",
        "files": {
            "//sbin/dump:dump": "sbin:555",
        },
        "man": [
            "//sbin/dump:dump.8",
        ],
        "mlinks": [
            "dump.8 rdump.8",
        ],
        "links": [
            "sbin/rdump:sbin/dump",
        ],
    },
    {
        "dir": "sbin/dumpfs",
        "files": {
            "//sbin/dumpfs:dumpfs": "sbin:555",
        },
        "man": [
            "//sbin/dumpfs:dumpfs.8",
        ],
    },
    {
        "dir": "sbin/dumpon",
        "files": {
            "//sbin/dumpon:dumpon": "sbin:555",
        },
        "man": [
            "//sbin/dumpon:dumpon.8",
        ],
    },
    {
        "dir": "sbin/etherswitchcfg",
        "files": {
            "//sbin/etherswitchcfg:etherswitchcfg": "sbin:555",
        },
        "man": [
            "//sbin/etherswitchcfg:etherswitchcfg.8",
        ],
    },
    {
        "dir": "sbin/fdisk",
        "files": {
            "//sbin/fdisk:fdisk": "sbin:555",
        },
        "man": [
            "//sbin/fdisk:fdisk.8",
        ],
    },
    {
        "dir": "sbin/ffsinfo",
        "files": {
            "//sbin/ffsinfo:ffsinfo": "sbin:555",
        },
        "man": [
            "//sbin/ffsinfo:ffsinfo.8",
        ],
    },
    {
        "dir": "sbin/fsck",
        "files": {
            "//sbin/fsck:fsck": "sbin:555",
        },
        "man": [
            "//sbin/fsck:fsck.8",
        ],
    },
    {
        "dir": "sbin/fsck_ffs",
        "files": {
            "//sbin/fsck_ffs:fsck_ffs": "sbin:555",
        },
        "man": [
            "//sbin/fsck_ffs:fsck_ffs.8",
        ],
        "mlinks": [
            "fsck_ffs.8 fsck_ufs.8",
            "fsck_ffs.8 fsck_4.2bsd.8",
        ],
        "links": [
            "sbin/fsck_ufs:sbin/fsck_ffs",
            "sbin/fsck_4.2bsd:sbin/fsck_ffs",
        ],
    },
    {
        "dir": "sbin/fsck_msdosfs",
        "files": {
            "//sbin/fsck_msdosfs:fsck_msdosfs": "sbin:555",
        },
        "man": [
            "//sbin/fsck_msdosfs:fsck_msdosfs.8",
        ],
    },
    {
        "dir": "sbin/fsdb",
        "files": {
            "//sbin/fsdb:fsdb": "sbin:555",
        },
        "man": [
            "//sbin/fsdb:fsdb.8",
        ],
    },
    {
        "dir": "sbin/fsirand",
        "files": {
            "//sbin/fsirand:fsirand": "sbin:555",
        },
        "man": [
            "//sbin/fsirand:fsirand.8",
        ],
    },
    # review: conditional LINKS
    # review: conditional MAN
    # review: includes ${SRCTOP}/lib/geom/Makefile.classes
    {
        "dir": "sbin/geom",
        "files": {
            "//sbin/geom:geom": "sbin:555",
        },
        "man": [
            "//sbin/geom:core/geom.8",
        ],
    },
    {
        "dir": "sbin/ggate/ggatec",
        "files": {
            "//sbin/ggate/ggatec:ggatec": "sbin:555",
        },
        "man": [
            "//sbin/ggate/ggatec:ggatec.8",
        ],
    },
    {
        "dir": "sbin/ggate/ggated",
        "files": {
            "//sbin/ggate/ggated:ggated": "sbin:555",
        },
        "man": [
            "//sbin/ggate/ggated:ggated.8",
        ],
    },
    {
        "dir": "sbin/ggate/ggatel",
        "files": {
            "//sbin/ggate/ggatel:ggatel": "sbin:555",
        },
        "man": [
            "//sbin/ggate/ggatel:ggatel.8",
        ],
    },
    {
        "dir": "sbin/growfs",
        "files": {
            "//sbin/growfs:growfs": "sbin:555",
        },
        "man": [
            "//sbin/growfs:growfs.8",
        ],
    },
    {
        "dir": "sbin/hastctl",
        "files": {
            "//sbin/hastctl:hastctl": "sbin:555",
        },
        "man": [
            "//sbin/hastctl:hastctl.8",
        ],
    },
    {
        "dir": "sbin/hastd",
        "files": {
            "//sbin/hastd:hastd": "sbin:555",
        },
        "man": [
            "//sbin/hastd:hastd.8",
            "//sbin/hastd:hast.conf.5",
        ],
    },
    {
        "dir": "sbin/ifconfig",
        "files": {
            "//sbin/ifconfig:ifconfig": "sbin:555",
        },
        "man": [
            "//sbin/ifconfig:ifconfig.8",
        ],
    },
    {
        "dir": "sbin/init",
        "files": {
            "//sbin/init:init": "sbin:555",
            "//sbin/init:ttys": "etc:644",
        },
        "renames": {"ttys": "ttys"},
        "man": [
            "//sbin/init:init.8",
        ],
    },
    {
        "dir": "sbin/ipf/ipf",
        "files": {
            "//sbin/ipf/ipf:ipf": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ipf:ipfilter.4",
            "//sbin/ipf/ipf:ipfilter.5",
            "//sbin/ipf/ipf:ipf.8",
            "//sbin/ipf/ipf:ipf.4",
            "//sbin/ipf/ipf:ipf.5",
            "//sbin/ipf/ipf:ipl.4",
        ],
        "mlinks": [
            "ipf.5 ipf.conf.5",
            "ipf.5 ipf6.conf.5",
        ],
    },
    {
        "dir": "sbin/ipf/ipfs",
        "files": {
            "//sbin/ipf/ipfs:ipfs": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ipfs:ipfs.8",
        ],
    },
    {
        "dir": "sbin/ipf/ipfstat",
        "files": {
            "//sbin/ipf/ipfstat:ipfstat": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ipfstat:ipfstat.8",
        ],
    },
    {
        "dir": "sbin/ipf/ipmon",
        "files": {
            "//sbin/ipf/ipmon:ipmon": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ipmon:ipmon.5",
            "//sbin/ipf/ipmon:ipmon.8",
        ],
        "mlinks": [
            "ipmon.5 ipmon.conf.5",
        ],
    },
    {
        "dir": "sbin/ipf/ipnat",
        "files": {
            "//sbin/ipf/ipnat:ipnat": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ipnat:ipnat.8",
            "//sbin/ipf/ipnat:ipnat.4",
            "//sbin/ipf/ipnat:ipnat.5",
        ],
        "mlinks": [
            "ipnat.5 ipnat.conf.5",
        ],
    },
    {
        "dir": "sbin/ipf/ippool",
        "files": {
            "//sbin/ipf/ippool:ippool": "sbin:555",
        },
        "man": [
            "//sbin/ipf/ippool:ippool.5",
            "//sbin/ipf/ippool:ippool.8",
        ],
    },
    {
        "dir": "sbin/ipfw",
        "files": {
            "//sbin/ipfw:ipfw": "sbin:555",
        },
        "man": [
            "//sbin/ipfw:ipfw.8",
        ],
        "mlinks": [
            "ipfw.8 dnctl.8",
        ],
        "links": [
            "sbin/dnctl:sbin/ipfw",
        ],
    },
    {
        "dir": "sbin/kldconfig",
        "files": {
            "//sbin/kldconfig:kldconfig": "sbin:555",
        },
        "man": [
            "//sbin/kldconfig:kldconfig.8",
        ],
    },
    {
        "dir": "sbin/kldload",
        "files": {
            "//sbin/kldload:kldload": "sbin:555",
        },
        "man": [
            "//sbin/kldload:kldload.8",
        ],
    },
    {
        "dir": "sbin/kldstat",
        "files": {
            "//sbin/kldstat:kldstat": "sbin:555",
        },
        "man": [
            "//sbin/kldstat:kldstat.8",
        ],
    },
    {
        "dir": "sbin/kldunload",
        "files": {
            "//sbin/kldunload:kldunload": "sbin:555",
        },
        "man": [
            "//sbin/kldunload:kldunload.8",
        ],
    },
    {
        "dir": "sbin/ldconfig",
        "files": {
            "//sbin/ldconfig:ldconfig": "sbin:555",
        },
        "man": [
            "//sbin/ldconfig:ldconfig.8",
        ],
    },
    {
        "dir": "sbin/md5",
        "files": {
            "//sbin/md5:md5": "sbin:555",
        },
        "man": [
            "//sbin/md5:md5.1",
        ],
        "mlinks": [
            "md5.1 md5sum.1",
            "md5.1 rmd160.1",
            "md5.1 rmd160sum.1",
            "md5.1 sha1.1",
            "md5.1 sha1sum.1",
            "md5.1 sha224.1",
            "md5.1 sha224sum.1",
            "md5.1 sha256.1",
            "md5.1 sha256sum.1",
            "md5.1 sha384.1",
            "md5.1 sha384sum.1",
            "md5.1 sha512.1",
            "md5.1 sha512sum.1",
            "md5.1 sha512t224.1",
            "md5.1 sha512t224sum.1",
            "md5.1 sha512t256.1",
            "md5.1 sha512t256sum.1",
            "md5.1 skein256.1",
            "md5.1 skein256sum.1",
            "md5.1 skein512.1",
            "md5.1 skein512sum.1",
            "md5.1 skein1024.1",
            "md5.1 skein1024sum.1",
        ],
        "links": [
            "sbin/md5sum:sbin/md5",
            "sbin/rmd160:sbin/md5",
            "sbin/rmd160sum:sbin/md5",
            "sbin/sha1:sbin/md5",
            "sbin/sha1sum:sbin/md5",
            "sbin/sha224:sbin/md5",
            "sbin/sha224sum:sbin/md5",
            "sbin/sha256:sbin/md5",
            "sbin/sha256sum:sbin/md5",
            "sbin/sha384:sbin/md5",
            "sbin/sha384sum:sbin/md5",
            "sbin/sha512:sbin/md5",
            "sbin/sha512sum:sbin/md5",
            "sbin/sha512t224:sbin/md5",
            "sbin/sha512t224sum:sbin/md5",
            "sbin/sha512t256:sbin/md5",
            "sbin/sha512t256sum:sbin/md5",
            "sbin/skein256:sbin/md5",
            "sbin/skein256sum:sbin/md5",
            "sbin/skein512:sbin/md5",
            "sbin/skein512sum:sbin/md5",
            "sbin/skein1024:sbin/md5",
            "sbin/skein1024sum:sbin/md5",
        ],
    },
    {
        "dir": "sbin/mdconfig",
        "files": {
            "//sbin/mdconfig:mdconfig": "sbin:555",
        },
        "man": [
            "//sbin/mdconfig:mdconfig.8",
        ],
    },
    {
        "dir": "sbin/mdmfs",
        "files": {
            "//sbin/mdmfs:mdmfs": "sbin:555",
        },
        "man": [
            "//sbin/mdmfs:mdmfs.8",
        ],
        "mlinks": [
            "mdmfs.8 mount_mfs.8",
        ],
        "links": [
            "sbin/mount_mfs:sbin/mdmfs",
        ],
    },
    {
        "dir": "sbin/mknod",
        "files": {
            "//sbin/mknod:mknod": "sbin:555",
        },
        "man": [
            "//sbin/mknod:mknod.8",
        ],
    },
    # review: conditional BINMODE
    {
        "dir": "sbin/mksnap_ffs",
        "files": {
            "//sbin/mksnap_ffs:mksnap_ffs": "sbin:555",
        },
        "man": [
            "//sbin/mksnap_ffs:mksnap_ffs.8",
        ],
    },
    {
        "dir": "sbin/mount",
        "files": {
            "//sbin/mount:mount": "sbin:555",
        },
        "man": [
            "//sbin/mount:mount.8",
        ],
    },
    {
        "dir": "sbin/mount_cd9660",
        "files": {
            "//sbin/mount_cd9660:mount_cd9660": "sbin:555",
        },
        "man": [
            "//sbin/mount_cd9660:mount_cd9660.8",
        ],
    },
    {
        "dir": "sbin/mount_fusefs",
        "files": {
            "//sbin/mount_fusefs:mount_fusefs": "sbin:555",
        },
        "man": [
            "//sbin/mount_fusefs:mount_fusefs.8",
        ],
    },
    {
        "dir": "sbin/mount_msdosfs",
        "files": {
            "//sbin/mount_msdosfs:mount_msdosfs": "sbin:555",
        },
        "man": [
            "//sbin/mount_msdosfs:mount_msdosfs.8",
        ],
    },
    {
        "dir": "sbin/mount_nfs",
        "files": {
            "//sbin/mount_nfs:mount_nfs": "sbin:555",
        },
        "man": [
            "//sbin/mount_nfs:mount_nfs.8",
        ],
    },
    {
        "dir": "sbin/mount_nullfs",
        "files": {
            "//sbin/mount_nullfs:mount_nullfs": "sbin:555",
        },
        "man": [
            "//sbin/mount_nullfs:mount_nullfs.8",
        ],
    },
    {
        "dir": "sbin/mount_udf",
        "files": {
            "//sbin/mount_udf:mount_udf": "sbin:555",
        },
        "man": [
            "//sbin/mount_udf:mount_udf.8",
        ],
    },
    {
        "dir": "sbin/mount_unionfs",
        "files": {
            "//sbin/mount_unionfs:mount_unionfs": "sbin:555",
        },
        "man": [
            "//sbin/mount_unionfs:mount_unionfs.8",
        ],
    },
    {
        "dir": "sbin/natd",
        "files": {
            "//sbin/natd:natd": "sbin:555",
        },
        "man": [
            "//sbin/natd:natd.8",
        ],
    },
    {
        "dir": "sbin/newfs",
        "files": {
            "//sbin/newfs:newfs": "sbin:555",
        },
        "man": [
            "//sbin/newfs:newfs.8",
        ],
    },
    {
        "dir": "sbin/newfs_msdos",
        "files": {
            "//sbin/newfs_msdos:newfs_msdos": "sbin:555",
        },
        "man": [
            "//sbin/newfs_msdos:newfs_msdos.8",
        ],
    },
    {
        "dir": "sbin/nfsiod",
        "files": {
            "//sbin/nfsiod:nfsiod": "sbin:555",
        },
        "man": [
            "//sbin/nfsiod:nfsiod.8",
        ],
    },
    {
        "dir": "sbin/nos-tun",
        "files": {
            "//sbin/nos-tun:nos-tun": "sbin:555",
        },
        "man": [
            "//sbin/nos-tun:nos-tun.8",
        ],
    },
    {
        "dir": "sbin/nvmecontrol",
        "files": {
            "//sbin/nvmecontrol:nvmecontrol": "sbin:555",
        },
        "man": [
            "//sbin/nvmecontrol:nvmecontrol.8",
        ],
    },
    {
        "dir": "sbin/nvmecontrol/modules/intel",
        "files": {
            "//sbin/nvmecontrol/modules/intel:intel.so": "sbin:555",
        },
    },
    {
        "dir": "sbin/nvmecontrol/modules/micron",
        "files": {
            "//sbin/nvmecontrol/modules/micron:micron.so": "sbin:555",
        },
    },
    {
        "dir": "sbin/nvmecontrol/modules/samsung",
        "files": {
            "//sbin/nvmecontrol/modules/samsung:samsung.so": "sbin:555",
        },
    },
    {
        "dir": "sbin/nvmecontrol/modules/wdc",
        "files": {
            "//sbin/nvmecontrol/modules/wdc:wdc.so": "sbin:555",
        },
    },
    {
        "dir": "sbin/pfctl",
        "files": {
            "//sbin/pfctl:pfctl": "sbin:555",
        },
        "man": [
            "//sbin/pfctl:pfctl.8",
        ],
    },
    {
        "dir": "sbin/pfilctl",
        "files": {
            "//sbin/pfilctl:pfilctl": "sbin:555",
        },
        "man": [
            "//sbin/pfilctl:pfilctl.8",
        ],
    },
    {
        "dir": "sbin/pflogd",
        "files": {
            "//sbin/pflogd:pflogd": "sbin:555",
        },
        "man": [
            "//contrib/pf/pflogd:pflogd.8",
        ],
    },
    {
        "dir": "sbin/pflowctl",
        "files": {
            "//sbin/pflowctl:pflowctl": "sbin:555",
        },
        "man": [
            "//sbin/pflowctl:pflowctl.8",
        ],
    },
    # review: conditional LINKS
    # review: conditional MLINKS
    {
        "dir": "sbin/ping",
        "files": {
            "//sbin/ping:ping": "sbin:4555",
        },
        "man": [
            "//sbin/ping:ping.8",
        ],
    },
    {
        "dir": "sbin/ping/tests",
        "tests": ["//sbin/ping/tests:install", "//sbin/ping/tests:data", "usr/tests/sbin/ping"],
    },
    {
        "dir": "sbin/quotacheck",
        "files": {
            "//sbin/quotacheck:quotacheck": "sbin:555",
        },
        "man": [
            "//sbin/quotacheck:quotacheck.8",
        ],
    },
    {
        "dir": "sbin/rcorder",
        "files": {
            "//sbin/rcorder:rcorder": "sbin:555",
        },
        "man": [
            "//sbin/rcorder:rcorder.8",
        ],
    },
    # review: conditional MAN
    # review: conditional MLINKS
    {
        "dir": "sbin/reboot",
        "files": {
            "//sbin/reboot:reboot": "sbin:555",
        },
        "man": [
            "//sbin/reboot:reboot.8",
            "//sbin/reboot:nextboot.8",
        ],
        "mlinks": [
            "reboot.8 halt.8",
            "reboot.8 fastboot.8",
            "reboot.8 fasthalt.8",
        ],
        "links": [
            "sbin/halt:sbin/reboot",
            "sbin/fastboot:sbin/reboot",
            "sbin/fasthalt:sbin/reboot",
            "sbin/nextboot:sbin/reboot",
        ],
    },
    {
        "dir": "sbin/recoverdisk",
        "files": {
            "//sbin/recoverdisk:recoverdisk": "sbin:555",
        },
        "man": [
            "//sbin/recoverdisk:recoverdisk.1",
        ],
    },
    {
        "dir": "sbin/reroot_seed",
        "files": {
            "//sbin/reroot_seed:reroot_seed": "sbin:555",
        },
    },
    {
        "dir": "sbin/restore",
        "files": {
            "//sbin/restore:restore": "sbin:555",
        },
        "man": [
            "//sbin/restore:restore.8",
        ],
        "mlinks": [
            "restore.8 rrestore.8",
        ],
        "links": [
            "sbin/rrestore:sbin/restore",
        ],
    },
    {
        "dir": "sbin/route",
        "files": {
            "//sbin/route:route": "sbin:555",
        },
        "man": [
            "//sbin/route:route.8",
        ],
    },
    {
        "dir": "sbin/routed",
        "files": {
            "//sbin/routed:routed": "sbin:555",
        },
        "man": [
            "//sbin/routed:routed.8",
        ],
    },
    {
        "dir": "sbin/routed/rtquery",
        "files": {
            "//sbin/routed/rtquery:rtquery": "sbin:555",
        },
        "man": [
            "//sbin/routed/rtquery:rtquery.8",
        ],
    },
    {
        "dir": "sbin/rtsol",
        "files": {
            "//sbin/rtsol:rtsol": "sbin:555",
        },
    },
    {
        "dir": "sbin/savecore",
        "files": {
            "//sbin/savecore:savecore": "sbin:555",
        },
        "man": [
            "//sbin/savecore:savecore.8",
        ],
    },
    {
        "dir": "sbin/setkey",
        "files": {
            "//sbin/setkey:setkey": "sbin:555",
        },
        "man": [
            "//sbin/setkey:setkey.8",
        ],
    },
    {
        "dir": "sbin/shutdown",
        "files": {
            "//sbin/shutdown:shutdown": "sbin:4554",
        },
        "man": [
            "//sbin/shutdown:shutdown.8",
        ],
        "mlinks": [
            "shutdown.8 poweroff.8",
        ],
        "links": [
            "sbin/poweroff:sbin/shutdown",
        ],
    },
    {
        "dir": "sbin/swapon",
        "files": {
            "//sbin/swapon:swapon": "sbin:555",
        },
        "man": [
            "//sbin/swapon:swapon.8",
        ],
        "mlinks": [
            "swapon.8 swapoff.8",
            "swapon.8 swapctl.8",
        ],
        "links": [
            "sbin/swapoff:sbin/swapon",
            "sbin/swapctl:sbin/swapon",
        ],
    },
    {
        "dir": "sbin/sysctl",
        "files": {
            "//sbin/sysctl:sysctl": "sbin:555",
        },
        "man": [
            "//sbin/sysctl:sysctl.8",
        ],
    },
    {
        "dir": "sbin/tunefs",
        "files": {
            "//sbin/tunefs:tunefs": "sbin:555",
        },
        "man": [
            "//sbin/tunefs:tunefs.8",
        ],
    },
    {
        "dir": "sbin/umbctl",
        "files": {
            "//sbin/umbctl:umbctl": "sbin:555",
        },
        "man": [
            "//sbin/umbctl:umbctl.8",
        ],
    },
    {
        "dir": "sbin/umount",
        "files": {
            "//sbin/umount:umount": "sbin:555",
        },
        "man": [
            "//sbin/umount:umount.8",
        ],
    },
    {
        "dir": "sbin/zfsbootcfg",
        "files": {
            "//sbin/zfsbootcfg:zfsbootcfg": "sbin:555",
        },
        "man": [
            "//sbin/zfsbootcfg:zfsbootcfg.8",
        ],
    },
]
