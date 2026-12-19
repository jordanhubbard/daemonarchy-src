#!/bin/sh
# mount-cache.sh [-u] [-s SERVER] [-e EXPORT] [-m MOUNTPOINT] [-v 4|3]
#
# Mount the shared Daemonarchy build cache (Bazel disk caches under bazel/<abi>, Nix binary caches under nix/<abi>)
# from the file server, NOT persistently: nothing is written to fstab, a reboot unmounts it, and this script is what
# you run again. Run it as the build user; it uses `sudo -n` for the mount itself.
#
# The server is never written into the repository. Give it as -s, or in DAEMONARCHY_CACHE_SERVER, or in the one-line
# file /usr/local/etc/daemonarchy-cache.server (host name or address).
#   -e EXPORT      exported path (default /meh4/daemonarchy-cache, or DAEMONARCHY_CACHE_EXPORT)
#   -m MOUNTPOINT  default /mnt/daemonarchy-cache (or DAEMONARCHY_CACHE)
#   -v 4|3         NFS version to try first (default 4; the other is the fallback)
#   -u             unmount
#
# The server squashes every client to one numeric uid, so files created by any build user are readable and writable by
# all others. After mounting, the script proves it by creating and removing a probe file in bazel/ and nix/ as the
# calling user. Exit status 0 only when the mount is in place and writable.
#
# On FreeBSD VMs behind user-mode networking the server sees the VM host's address, so the host (not the VM) must be an
# allowed client; the export uses insecure ports because NAT rewrites source ports.
set -e
MP=${DAEMONARCHY_CACHE:-/mnt/daemonarchy-cache}
EXP=${DAEMONARCHY_CACHE_EXPORT:-/meh4/daemonarchy-cache}
SRV=${DAEMONARCHY_CACHE_SERVER:-}
VER=4; UMOUNT=0
while getopts us:e:m:v: o; do
  case $o in
    u) UMOUNT=1 ;;
    s) SRV=$OPTARG ;;
    e) EXP=$OPTARG ;;
    m) MP=$OPTARG ;;
    v) VER=$OPTARG ;;
    *) sed -n '2,25p' "$0"; exit 2 ;;
  esac
done
if [ -z "$SRV" ] && [ -r /usr/local/etc/daemonarchy-cache.server ]; then SRV=$(head -1 /usr/local/etc/daemonarchy-cache.server); fi
# DAEMONARCHY_SUDO overrides the privilege command (set it to the empty string when already root).
if [ "$(id -u)" = 0 ]; then SUDO=; else SUDO=${DAEMONARCHY_SUDO-sudo -n}; fi
os=$(uname -s)

is_mounted() { mount | grep -q " on $MP "; }

if [ $UMOUNT = 1 ]; then
  if is_mounted; then $SUDO umount "$MP"; echo "unmounted $MP"; else echo "$MP is not mounted"; fi
  exit 0
fi


nfs_mount() { # version
  case $os in
    FreeBSD)
      if [ "$1" = 4 ]; then o=nfsv4,rw,noatime; else o=nfsv3,tcp,rw,noatime,nolockd; fi
      $SUDO mount -t nfs -o "$o" "$SRV:$EXP" "$MP" ;;
    Linux)
      $SUDO mount -t nfs -o "vers=$1,rw,noatime,nolock" "$SRV:$EXP" "$MP" ;;
    *) echo "unsupported OS $os" >&2; return 1 ;;
  esac
}

if ! is_mounted; then
  [ -n "$SRV" ] || { echo "mount-cache.sh: no server: use -s, DAEMONARCHY_CACHE_SERVER or /usr/local/etc/daemonarchy-cache.server" >&2; exit 2; }
  $SUDO mkdir -p "$MP"
  other=3; [ "$VER" = 3 ] && other=4
  if nfs_mount "$VER" 2>/dev/null; then used=$VER
  elif nfs_mount "$other"; then used=$other
  else echo "mount-cache.sh: cannot mount $SRV:$EXP on $MP" >&2; exit 1; fi
  echo "mounted $EXP on $MP (NFSv$used)"
else
  echo "$MP already mounted"
fi

# Read/write check as the calling (build) user.
rc=0
for d in bazel nix; do
  p=$MP/$d/.probe.$$
  if [ -d "$MP/$d" ] && : > "$p" 2>/dev/null && rm -f "$p"; then
    echo "$d: read/write as $(id -un)"
  else
    echo "$d: NOT writable as $(id -un)" >&2; rc=1
  fi
done
exit $rc
