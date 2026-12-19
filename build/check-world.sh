#!/bin/sh
# Compare WORLD_MEMBERS with the native programs and shared libraries in the tree: nothing may be built and left out
# of //:world, and nothing may be listed that no longer exists. Run from the repository root with Bazel on PATH.
set -eu
q=$(mktemp); l=$(mktemp)
trap 'rm -f "$q" "$l"' EXIT
# Build-time generator programs are private to their packages and are not part of the world.
bazel query --config=freebsd 'kind("cc_binary", //...)' 2>/dev/null | grep -v -e '//sbin/init:reroot_seed_static' -e '//usr.bin/awk:maketab' | sort > "$q"
sed -n 's/^    "\(\/\/[^"]*\)",$/\1/p' build/world_members.bzl | sort > "$l"
if diff -u "$l" "$q"; then echo "world: $(wc -l < "$l" | tr -d ' ') members, complete"; else echo "world: members differ from the tree"; exit 1; fi
