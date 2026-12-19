# Shared build cache (1.7)

Builders share one cache so that a component built by one of them is not built again by another of the same ABI.
The cache is a directory tree on a file server, mounted over NFS on every builder, with one partition per ABI:

    $DAEMONARCHY_CACHE/               default /mnt/daemonarchy-cache
        bazel/<abi>/                  Bazel disk cache (ac/ cas/), used through bz
        nix/<abi>/                    Nix binary cache (file:// store: *.narinfo, nar/*.nar.zst), used through nix-push, nix-pull

| Script | Purpose |
| --- | --- |
| `mount-cache.sh` | Mount the share (not persistent; no fstab) and prove it is writable as the build user. |
| `nfs-forward` | Relay for QEMU guests on a Mac host that cannot reach the LAN (see Mounting). |
| `abi-id` | Print the ABI id of this host. |
| `bz` | Bazel with `--disk_cache` and `--action_env=DAEMONARCHY_ABI` for this host's ABI. |
| `gc` | Collect old entries per partition; run it from cron on one host. |
| `nix-push` | Push `//nix:world` store paths (or any store paths) to this ABI's binary cache. |
| `nix-pull` | Print or write the Nix substituter settings for this ABI's cache. |

No host name, address, key or credential is kept here: the server comes from the environment
(`DAEMONARCHY_CACHE_SERVER`) or the local file `/usr/local/etc/daemonarchy-cache.server`.

## ABI id

    <os><release>-<cpu>-<12 hex>        freebsd16.0-amd64-463e7a800b81

The 12 hex digits are a SHA-256 over what native rules read from the host and cannot see in their declared inputs:
the whole `/usr/include` tree (path and content hash of every file, target of every link), the system libraries and
start files (`/lib/lib*`, `/usr/lib/lib*`, `/usr/lib/*.o`) and the static `/rescue` tools that Nix derivations use as
their builder. Scanning takes about one second on an idle host (about a minute on a host with load 50); `bz` runs it
for every build, so export `DAEMONARCHY_ABI` for a session to avoid that.

Two hosts with different system headers or libraries get different ids and never see each other's entries. This is
what keeps the native rules, which still read the host `/usr/include`, correct under sharing. Same release and CPU but
different content is a different partition, not a collision: an image rebuild that changes one header starts a new
partition. When the sysroot becomes a hermetic Bazel target (ag-hs), set `DAEMONARCHY_SYSROOT_DIGEST` to the digest of
that target and it replaces the host scan; nothing else changes.

Demonstration (`ABI_ROOT` points `abi-id` at a copy of the tree; one line appended to `stdio.h`):

    unchanged copy:     freebsd16.0-amd64-7f1007149316
    one header changed: freebsd16.0-amd64-a8220cc19b75

## Mounting

    DAEMONARCHY_CACHE_SERVER=<server> build/cache/mount-cache.sh      # as the build user; uses sudo -n for mount(8)
    build/cache/mount-cache.sh -u                                      # unmount

NFSv4 first, NFSv3 as the fallback. The server maps every client to one numeric user, so files written by any
build user are readable and writable by all the others; the script ends by creating and removing a probe file in
`bazel/` and `nix/` as the calling user. Nothing is written to fstab; a reboot unmounts.

A VM that uses QEMU user-mode networking reaches the server through its host, so the host's address must be an allowed
client of the export, and the export must allow non-reserved source ports. On a Mac host where macOS denies the QEMU
process local-network access (the guest cannot connect to any LAN address, but connects to its host at 10.0.2.2), run
`nfs-forward <server>` on the Mac host **inside an ssh session that stays open** (a detached process loses the
local-network permission when its session ends), then in the guest `mount-cache.sh -s 10.0.2.2`. It binds loopback only.

## Bazel

    build/cache/bz [startup options] build --config=freebsd //bin/... //usr.bin/...

For `build`, `test`, `run` and `coverage`, `bz` adds `--disk_cache=$DAEMONARCHY_CACHE/bazel/<abi>` and
`--action_env=DAEMONARCHY_ABI=<abi>`; other commands pass through. The ABI is thus in the directory name and in every
action's environment, hence in every action key, so a directory renamed, copied or mounted under the wrong name still
cannot serve a foreign entry. If the cache is not mounted `bz` warns and builds without it (`BZ_REQUIRE_CACHE=1`
makes that an error). The cache is shared between workspaces and output roots: Bazel's action keys use workspace
relative paths, so a fresh `--output_user_root` or another checkout of the same sources hits.

A hit is reported in the summary line of the build: `N processes: X disk cache hit, Y linux-sandbox/processwrapper-sandbox`.

### Garbage collection and size

Bazel 9 can collect a disk cache itself (`--experimental_disk_cache_gc_max_size`, `--experimental_disk_cache_gc_max_age`,
`--experimental_disk_cache_gc_idle_delay`, run by an idle server). Many builders sharing one directory would all run
that collector against the same tree, so it is off by default; `BZ_GC=bazel` turns it on for a builder
(`BZ_GC_MAX_SIZE`, default 400G, `BZ_GC_MAX_AGE`, default 60d). The default policy is `gc`, run from cron on one host:

    # daily, on the file server or one builder
    17 3 * * * DAEMONARCHY_CACHE=/mnt/daemonarchy-cache /path/to/build/cache/gc

- per Bazel partition: remove entries not modified for 60 days (Bazel touches an entry when it serves it), then if the
  partition is above 400 GB remove the least recently used until it is 10 percent below;
- a whole partition (Bazel or Nix) whose `.last-used` marker (touched by `bz`, `nix-push`, `nix-pull`) is older than
  180 days is removed, so the ABI of a retired image disappears;
- Nix binary caches are never trimmed file by file: a `.narinfo` and its nar must stay together.

`gc -n` prints what it would do. The hard limit is the dataset quota (8 TB); the number of live ABIs times the
per-partition limit should stay well below it.

## Nix

    build/cache/nix-push -w bazel-bin/nix/world.nix      # builds the //nix:world packages with nix-build, pushes them
    build/cache/nix-push /nix/store/...-pkg ...          # or any store paths, with their closure
    NIX_CACHE=1 nix/install-world.sh bazel-bin/nix/world.nix DEST    # substitutes from the cache
    build/cache/nix-pull -o                              # the nix options, for any nix command
    build/cache/nix-pull -w /etc/nix/nix.conf.d/daemonarchy-cache.conf

`nix-push` runs `nix copy --to file://<cache>/nix/<abi>?compression=zstd`. Store paths of the world are
input-addressed from files that Bazel built, so a second host of the same ABI that built (or fetched from the Bazel
cache) identical outputs computes the same store paths and substitutes them instead of building. `scripts/nix-set-export.sh`
in the daemonarchy repository takes the same switch (`NIX_CACHE=1`, `NIX_CACHE_PULL` names `nix-pull`).

### Signatures

The development cache is **unsigned**, and `nix-pull` sets `require-sigs = false` for this one `file://` substituter only.
It is meant for build workers that already trust the shared dataset, which every client writes as one user. Do not use
it where the cache is not trusted, and do not publish it.

No script here creates, reads, copies or moves a signing key (SIGN-001). The release cache is signed later by the holder
of the release key, outside these hosts. Hooks for that step:

- `nix-push` calls `$NIX_CACHE_SIGN_HOOK <cache-dir>` after copying, if the variable is set; the key holder's own script
  signs the finished cache there (`nix store sign --key-file ... --to file://...` runs where the key lives);
- `nix-pull` with `NIX_CACHE_PUBLIC_KEY=<name:base64 public key>` (and `NIX_CACHE_URL` for a different cache location)
  writes `trusted-public-keys` and leaves `require-sigs = true`.

## Measured on 2026-12-19

Scope `//bin/... //usr.bin/... -//usr.bin/clang/...` (7889 compile and link actions that run in a sandbox), Bazel 9.3.3,
`--config=freebsd`, a fresh `--output_user_root` for every run, source snapshot identical on the hosts. The two hardware
hosts were busy with other builds (load 20 to 55) during part of this, so seconds are indicative.

| Run | ABI | Seconds | Result |
| --- | --- | ---: | --- |
| cold, amd64 hardware builder, empty partition | amd64-463e7a800b81 | 165 | 7889 executed, partition 385 MB |
| same builder, fresh output root | amd64-463e7a800b81 | 25 | 7888 disk cache hits, 1 executed (99.99 percent) |
| second amd64 builder (a VM on another host), fresh tree | amd64-463e7a800b81 | 28 | 7889 disk cache hits (100 percent) |
| cold, aarch64 VM (smaller sparse tree, 771 actions) | aarch64-c929962522c2 | 48 | 771 executed, own partition 55 MB |
| same VM, fresh output root | aarch64-c929962522c2 | 25 | 771 hits (100 percent) |
| same builder, ABI id of a host whose `stdio.h` differs | amd64-a8220cc19b75 | 17 | 0 hits, 47 of 47 executed (4 targets) |
| same builder and same cache directory, only `DAEMONARCHY_ABI` differs | amd64-463e7a800b81 dir | 17 | 0 hits: the ABI is in the action keys |

All amd64 builders computed the same id (the hardware builders and the VMs run the same image); all aarch64 VMs
computed the same id, a different one. Nix: 354 `bin` and `usr.bin` packages built in 71 s, pushed in 9 s (357 KB of
zstd nars); after deleting them from the local store, `NIX_CACHE=1 nix/install-world.sh` fetched all 354 from the
cache with no build in 14 s. Substitution on a second host of the same ABI is not yet shown (the second hardware
builder was down at the end of the run); the derivations are input-addressed from Bazel outputs that the Bazel cache
reproduces byte for byte, so the store paths should agree.

## What this does not do

It is a shared disk cache, not remote execution: each builder still runs its own actions on a miss. It does not make
two different hosts agree on outputs: that needs the hermetic sysroot (the fingerprint then becomes its digest).
