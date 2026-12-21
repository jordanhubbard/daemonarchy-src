# Shared build cache (1.7)

> **The NFS export is retired (2026-12-20).** The shared cache runs over a Bazel HTTP remote cache and an S3 endpoint only
> (see "Object-store mode" below). `mount-cache.sh`, `nfs-forward` and the file:// Nix cache described in the NFS sections are
> kept for reference and for building without the object store; the server no longer exports the dataset.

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

    <os><release>-<cpu>-<12 hex>        freebsd16.0-amd64-1c0b27ac5e5a

The 12 hex digits are a SHA-256 over three parts (`abi-id -v` prints them):

- **sysroot**: the hash of `bazel-bin/sysroot/fingerprint.<amd64|arm64>`, written by `bazel build //sysroot:fingerprint`
  (the digest of the headers staged from the source tree plus the compiler's identity). `bz` builds that target first
  (a few seconds) with its own startup options and `--config`s, so builders agree exactly. Without a fingerprint file
  (a workspace without `//sysroot`, or `BZ_NO_SYSROOT=1`) `abi-id` falls back to scanning the host `/usr/include`.
  `DAEMONARCHY_SYSROOT_FINGERPRINT` names a fingerprint file, and `DAEMONARCHY_SYSROOT_DIGEST` overrides the whole
  sysroot part with a digest you supply.
- **libs**: the host system libraries and start files that programs still link against (`/lib/lib*`, `/usr/lib/lib*`,
  `/usr/lib/*.o`). Dropped with `ABI_HERMETIC_LINK=1` when `--//sysroot:hermetic_link` is the default.
- **rescue**: the static `/rescue` tools, which Nix derivations use as their builder. They stay in the key until
  `//sysroot` removes that dependency.

Two hosts with different sysroot sources, libraries or `/rescue` get different ids and never see each other's entries:
a header changed in the tree changes the id and starts a new partition. The host scan costs about a second idle (a
minute at load 50); the fingerprint is a cached Bazel action.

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
`--config=freebsd`, a fresh `--output_user_root` for every run, the same source snapshot on the hosts, ABI from
`//sysroot:fingerprint`. The hardware builders were busy with other builds (load 13 to 55), so seconds are indicative.

| Run | ABI | Seconds | Result |
| --- | --- | ---: | --- |
| cold, amd64 hardware builder, empty partition | amd64-1c0b27ac5e5a | 203 (165 for the first measurement with the host scan) | 7889 executed |
| same builder, fresh output root | amd64-1c0b27ac5e5a | 35 | 7889 of 7889 disk cache hits |
| second amd64 builder (a VM on another host), fresh tree | amd64-1c0b27ac5e5a | 35 | 7889 of 7889 disk cache hits |
| the same VM with `include/stdio.h` changed in its tree | amd64-acc3e8b8e281 | - | new partition, 47 of 47 executed, 0 disk cache hits (4 targets) |
| the same VM after the change is reverted | amd64-1c0b27ac5e5a | - | 47 of 47 disk cache hits |
| cold, aarch64 VM (same full tree, 7952 actions) | aarch64-5db5c08e923a | 195 | 7952 executed |
| same VM, fresh output root | aarch64-5db5c08e923a | 46 | 7952 of 7952 disk cache hits |
| same builder and cache directory, only `DAEMONARCHY_ABI` differs (host scan ABI) | | 17 | 0 hits: the ABI is in the action keys |

Nix, under the sysroot-fingerprint id: the 354 `bin` and `usr.bin` packages were pushed (9 s, 357 KB of zstd nars) to
`nix/freebsd16.0-amd64-1c0b27ac5e5a`. A second hardware host with the same ABI id (its id computed with the first host's
sysroot fingerprint file and its own libraries and `/rescue`) then fetched them with `nix copy --from`: 341 paths in 2 s
(13 were already there from a first attempt), all 354 present and `nix-store --verify-path` clean. Under the host-scan id,
`NIX_CACHE=1 nix/install-world.sh` fetched all 354 into the real store in 14 s with no build, against 71 s to build them.
`nix-store -r` with many substitutions at once crashed (segfault) on Nix 2.32.4 here; use `nix copy` or `nix-build`.
After a reboot the second host had a new address and had to be re-exported; mounts are not persistent.

Caveat: Bazel does not always re-run the sysroot repository rule while its server is alive after a header in the tree is
edited and edited back, so the printed id can lag (it printed the changed id after the revert). Only the partition name is
affected, not correctness: the compile actions carry the staged headers as inputs. `bazel shutdown` refreshes it.

## What this does not do

It is a shared disk cache, not remote execution: each builder still runs its own actions on a miss. It does not make
two different hosts agree on outputs beyond the sysroot headers: programs still link against the host libraries until
`--//sysroot:hermetic_link` is the default.

## Object-store mode (replaces NFS)

A shared filesystem without locking can store a partial write as a finished file (zero-byte `cas/` blobs were seen after
concurrent builds), and doing it properly needs full NFSv4 on server and guests. The preferred mode therefore uses two
network services with atomic uploads and no mount:

- Bazel: an HTTP remote cache (`bazel-remote`), `bz` passes `--remote_cache=URL --remote_upload_local_results`. The ABI id is
  in every action key through `--action_env=DAEMONARCHY_ABI`, so one store serves all ABIs without mixing them.
- Nix: an S3-compatible endpoint (MinIO, Garage or a cloud bucket), one bucket `da-nix-<abi>` per ABI; `nix-push` creates the
  bucket and runs `nix copy --to s3://...`, `nix-pull -o` prints the substituter; `NIX_CACHE=1 nix/install-world.sh` passes the credentials.

Configuration is never in the repository. A builder sets it in `/usr/local/etc/daemonarchy-cache.env` or
`~/.config/daemonarchy-cache.env` (mode 600):

    DAEMONARCHY_CACHE_HOST=<server>          # Bazel cache at http://HOST:9200, S3 at HOST:9100
    DAEMONARCHY_S3_KEY=<access key>
    DAEMONARCHY_S3_SECRET=<secret>

Overrides: `DAEMONARCHY_BAZEL_CACHE_URL`, `DAEMONARCHY_S3_ENDPOINT`, `DAEMONARCHY_S3_SCHEME`, `DAEMONARCHY_S3_REGION`; `BZ_NO_REMOTE=1`
forces the legacy disk cache. Server side, two containers: `bazel-remote --dir /data --max_size N` (GB, its own collector
replaces `gc`) and `minio server /data`; run both as an unprivileged user. Because plain HTTP and S3 work through
NAT, hosts that cannot mount NFS (the QEMU user-mode guests) need no `nfs-forward` relay. The NFS scripts (`mount-cache.sh`,
`gc`, `nfs-forward`, the file:// Nix cache) are obsolete now that all builders use the object store. The dev Nix cache is still unsigned.
