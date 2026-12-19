#!/bin/sh
# install-world.sh BAZEL-BIN/nix/world.nix SCRATCH-PREFIX
# Builds every package of world.nix with Nix and lays them out in SCRATCH-PREFIX the way `make install DESTDIR=` does:
# files with the real modes of nix-support/install-manifest (the store keeps setuid and write bits off), links as the
# manifest says. Prints, to stdout, a layout list: path, type, mode, size or link target, and the SHA-256 of regular files,
# sorted by path, so layouts of two hosts can be compared with diff. The Nix store is the host's; on FreeBSD it is
# /nix/store and the build runs as root without build users (`sudo`, build-users-group empty, no sandbox).
set -e
W=$1; D=$2
NIXOPTS="--option sandbox false --option build-users-group ''"
# NIX_CACHE=1: substitute from the shared build cache of this host's ABI (build/cache/nix-pull; the development cache is
# unsigned, see build/cache/README.md) instead of rebuilding what a builder with the same ABI already pushed.
if [ -n "$NIX_CACHE" ]; then NIXOPTS="$NIXOPTS $("$(dirname "$0")/../build/cache/nix-pull" -o)"; fi
SUDO=${SUDO-sudo -n}
mkdir -p "$D"
# NO_NIX=1 (a host without Nix): take the staged files and install.list straight from the Bazel output, which is what the
# derivation's builder copies, so the layout can still be compared.
if [ -n "$NO_NIX" ]; then
  outs=$(for d in $(dirname "$W")/*/install.list; do dirname "$d"; done)
else
  outs=$($SUDO sh -c "nix-build --no-out-link $NIXOPTS -E 'builtins.attrValues (import $W {})'")
fi
for o in $outs; do
  if [ -n "$NO_NIX" ]; then m=$o/install.list; F=$o/files; else m=$o/nix-support/install-manifest; F=$o; fi
  while read -r k a b c; do
    case $k in
    f) mkdir -p "$D/${c%/*}"; rm -f "$D/$c"; cp "$F/$c" "$D/$c"; chmod "$b" "$D/$c" ;;
    esac
  done < "$m"
  while read -r k a b c; do
    case $k in
    h) mkdir -p "$D/${a%/*}"; ln -f "$D/$b" "$D/$a" ;;
    s) mkdir -p "$D/${a%/*}"; rm -f "$D/$a"; ln -s "$b" "$D/$a" ;;
    esac
  done < "$m"
done
# Layout list.
(cd "$D" && find . -mindepth 1 | sort | while read -r p; do
  if [ -L "$p" ]; then printf '%s\tl\t-\t%s\n' "$p" "$(readlink "$p")"
  elif [ -d "$p" ]; then printf '%s\td\t-\t-\n' "$p"
  else printf '%s\tf\t%s\t%s\t%s\n' "$p" "$(stat -f '%Lp' "$p" 2>/dev/null || stat -c '%a' "$p")" "$(wc -c < "$p" | tr -d ' ')" "$(sha256 -q "$p" 2>/dev/null || sha256sum "$p" | cut -d' ' -f1)"; fi
done)
