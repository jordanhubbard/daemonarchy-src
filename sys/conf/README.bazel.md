# Native Bazel build of the kernel (Daemonarchy 1.7, BAZEL-001)

`//sys:kernel` builds the GENERIC kernel of the machine Bazel runs on, for amd64 and for aarch64 (`sys/arm64`),
without make.  `bazel build //sys:kernel` leaves

| Bazel output | make build (`/usr/obj/.../sys/GENERIC`) |
| --- | --- |
| `bazel-bin/sys/kernel/kernel` | `kernel` (stripped, with a debuglink) |
| `bazel-bin/sys/kernel/kernel.debug` | `kernel.debug` |
| `bazel-bin/sys/kernel/kernel.full` | `kernel.full` (the link result, with debug info) |
| `bazel-bin/sys/kernel_gen/` | the generated headers and sources: `opt_*.h`, `vnode_if.h`, `*_if.[ch]`, `assym.inc`, `offset.inc`, `config.c`, `env.c`, `hints.c`, `vers.c`, `machine/`, `x86/`, `elf-vdso*.so.o`, `acpi_wakecode.*` (amd64), the Tegra firmware stub (arm64) |
| `bazel-bin/sys/kernel_objs/*.o` | the objects |

`//sys:kernel_amd64` and `//sys:kernel_arm64` name the architecture explicitly (tagged `manual`: each builds only on
a host of its own architecture).  Each has `_gen` and `_objs` companions.

## How it works

The kernel build is driven by `config(8)`, which is already native (`//usr.sbin/config:config`).  `config` reads
`sys/<arch>/conf/GENERIC`, `sys/conf/files`, `files.<arch>`, `options`, `options.<arch>` and writes a build
directory with the `opt_*.h` headers, `config.c`, `env.c`, `hints.c` and a `Makefile`.  That Makefile is plain
data (the variables `OBJS`, `CFILES`, `SFILES`, `MFILES`, `BEFORE_DEPEND` and one rule per object).  Nothing here
runs make; the Makefile is only read as text.

1. **`sys/conf/kplan.py`** reads config's Makefile and the hand-evaluated flag definitions of `kern.pre.mk`,
   `kern.mk`, `kern.post.mk`, `Makefile.<arch>` (clang 21, default `src.conf`: no `CPUTYPE`, `SSP` on,
   `KERNEL_RETPOLINE` off, `FORMAT_EXTENSIONS` on, `REPRODUCIBLE_PATHS` behaviour: `-ffile-prefix-map` to
   `/usr/src/sys`), and writes `sys/conf/kplan_<arch>.bzl`: the base `CFLAGS`, the distinct compiler argument
   lists (`NORMAL_C`, `NORMAL_S`, `NORMAL_M`, `OFED_C`, `ZSTD_C`, ... expanded), and the object list in link order
   with each object's source and argument list.  The plan is checked in.  `//sys:kplan_check_amd64` and
   `//sys:kplan_check_arm64` re-run config and kplan.py and fail when a plan is stale, so a change to `files`,
   `options`, a kernel configuration file or a `.mk` shows up as a failing check, not as a wrong kernel.
   To regenerate: `config -d DIR -I sys/<arch>/conf sys/<arch>/conf/GENERIC` then
   `python3 sys/conf/kplan.py DIR sys sys/conf/kplan_<arch>.bzl` (arch is `amd64` or `arm64`; config's `-d`
   directory may be anywhere).
2. **`kernel_gen`** (`sys/conf/kernel.bzl`, script `sys/conf/kgen.sh`) is one action that makes the generated
   half of the build directory in the order make does: config, the `machine`/`x86`/`i386` include views (copies
   instead of `ln -s`, so the output is one self-contained tree artifact), the awk header generators of
   `sys/tools`, `vnode_if.[ch]`, `makeobjops.awk` for every `.m` file, `genoffset` -> `offset.inc`, `genassym` ->
   `assym.inc`, and the machine dependent pieces (amd64: `ia32_assym.h`, both vdso objects, `acpi_wakecode`;
   arm64: the Tegra xHCI firmware object).  `vers.c` is made by `sys/conf/kvers.sh`, the reproducible (`-r`)
   output of `newvers.sh` (which would ask make for `KERN_IDENT`).  The tools are `//usr.sbin/config:config`,
   `//usr.bin/rpcgen:rpcgen` and `//usr.bin/file2c:file2c` from this tree; awk, cc, ld, nm, objcopy, size and
   uudecode are the host's base tools, as in the other native rules.
3. **`kernel_objs`**: one `cc` action per object of the plan, with the argument list of that object's make rule,
   followed (for the objects whose make rule runs `${NORMAL_CTFCONVERT}`) by `ctfconvert -L VERSION -g`
   (`//cddl/usr.bin/ctfconvert:ctfconvert`).
4. **`kernel_link`**: `ld -m <emulation> -Bdynamic -T sys/conf/ldscript.<arch> ...` of `locore.o`, the objects in
   `OBJS` order, `config.o env.o hints.o vnode_if.o`, `force-dynamic-hack.pico` and `vers.o` into `kernel.full`
   (arm64: with `text_start` and the mapping symbols stripped, as in `Makefile.arm64`); `ctfmerge -L VERSION -g`
   (`//cddl/usr.bin/ctfmerge:ctfmerge`) of the same objects into `kernel.full`; then `kernel.debug`
   (`objcopy --only-keep-debug`) and `kernel` (`--strip-debug --add-gnu-debuglink`).

## Hermeticity: what is declared and what is not

The kernel includes any header under `sys/`, and `sys/` contains dozens of sub-packages (`sys/kern`,
`sys/dev/usb/net`, ...), so its files cannot be listed as labels or a glob.  The compile actions therefore read
`sys/` straight from the workspace through the execution root (`no-sandbox`, `local`) and declare one input for it:
`@ksys_stamp//:stamp`, a repository (`sys/conf/ksrc.bzl`, `MODULE.bazel`) that holds the digest of every file under
`sys/` except BUILD files, `.bzl` and `.md` files and `sys/modules`.  Bazel refetches the repository when anything under
`sys/` changes (`watch_tree`); when the digest changes every kernel action reruns.  Consequences:

* correct, but coarse: a one-line change in one driver recompiles all 2,200 objects (about 2.5 minutes on 24 CPUs), where
  make's `.depend` files would recompile one.  Finer granularity (a depfile per object, or per-directory stamps)
  is the next step.
* local execution only: no remote cache or sandbox for these actions.
* the host's `/usr/bin/cc`, `ld`, `awk`, ... are not declared inputs (the same is true of the other native rules).

## What is not built

* `ctfconvert` of the arm64 Tegra firmware wrapper object (`tegra210_xusb.fwo`, no debug info).
* `kernel.bin` (arm64 `MK_KERNEL_BIN`, off by default) and the device tree blobs (`MODULES_EXTRA=dtb/...`, those are
  `sys/modules` and belong to the modules work).
* Other kernel configurations (`GENERIC-NODEBUG`, `MINIMAL`, ...): add `kplan_<ident>`, they only need a plan.
* `kldxref` and the modules (`sys/modules`) are separate.

## Comparison with the installed GENERIC kernel (amd64, same toolchain: clang/lld 21.1.8)

* `nm`: 75,814 symbols in each, the names identical.
* Section sizes: identical for `.text`, `.data`, `.bss`, every `set_*` section and the symbol tables.  Different:
  `.rodata` (-51 KB: `__FILE__` and similar strings name `/usr/src/sys/...` here, a longer build path in the
  installed kernel), `.dynstr` (+48 bytes), `.SUNW_ctf` (one byte).  The stripped `kernel` is 31,560,104 bytes in
  both.
* Not byte identical (they would not be between two make builds in different directories either): the `.text`
  of the two differ in 2% of the bytes, the addresses of the strings that moved.

## Comparison with the installed GENERIC kernel (aarch64, clang/lld 21.1.8, `--fix-cortex-a53-843419` as MACHINE_CPU defaults)

The installed kernel there was built from an older source (before "arm64: repeat broadcast TLBIs where the errata
workaround needs it", 2026-12-16), so the comparison is looser than on amd64.

* `size`: data and bss identical (1,669,547 and 3,690,496 bytes); text 14,463,458 against 14,512,782 before the
  `--fix-cortex-a53-843419` flag was added and within 0.01% of the installed kernel after.
* `nm`: 67,147 symbols against 67,145.  Differences: one Cortex-A53 erratum veneer, and `pmap_s1_invalidate_all_user`,
  which is a separate function with the newer pmap.c.
* `.rodata` -50 KB (shorter `__FILE__` paths), `.dynstr`/`.symtab`/`.strtab` a few bytes.
