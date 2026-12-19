#!/bin/sh
# check-nix.sh [SRCROOT]: every directory that owns members of build/world_members.bzl must have a Nix component in
# nix/comp_*.bzl. Prints the member directories without one and the counts; exit status 1 if any is missing.
# A component is added by running nix/gen-components.py (see its header) and landing the result.
R=${1:-.}
sed -n 's|^ *"//\([^:]*\):.*|\1|p' "$R/build/world_members.bzl" | sort -u > /tmp/nix-members.$$
sed -n 's|^ *"dir": "\([^"]*\)".*|\1|p' "$R"/nix/comp_*.bzl | sort -u > /tmp/nix-comps.$$
comm -23 /tmp/nix-members.$$ /tmp/nix-comps.$$ > /tmp/nix-missing.$$
echo "member directories: $(wc -l < /tmp/nix-members.$$)  with a Nix component: $(comm -12 /tmp/nix-members.$$ /tmp/nix-comps.$$ | wc -l)  components in all: $(wc -l < /tmp/nix-comps.$$)"
cat /tmp/nix-missing.$$
rc=0; [ -s /tmp/nix-missing.$$ ] && rc=1
rm -f /tmp/nix-members.$$ /tmp/nix-comps.$$ /tmp/nix-missing.$$
exit $rc
