# ARM64 broadcast TLBI completion: review candidate

The selected source already implements the repeat-TLBI workaround for
Cortex-X925 erratum 4193781 and related Arm processors. Its per-CPU early
feature check sets `pmap_multiple_tlbi`; this candidate preserves that matching.

Three additional stage-1 broadcast paths omit the conditional completion
sequence used by the existing page, range and full-invalidation helpers:

- `pmap_reset_asid_set()` broadcasts `vmalle1is` before reclaiming ASIDs.
- `pmap_set_cnp()` broadcasts `vmalle1is` after changing the CnP bit.
- `exec_setregs()` broadcasts `aside1is` after changing `TCR_EL1.TBI0`.

The candidate adds the same conditional `dsb ish`, `tlbi vale1is, xzr`
sequence before each existing final `dsb ish`. The stage-2 branch and the
following ASID bookkeeping remain unchanged. On CPUs for which the feature
flag stays false, neither additional instruction executes.

The exec path now calls `pmap_s1_invalidate_all_user()`, which reads the active
TTBR0 ASID and performs its broadcast invalidation and conditional completion
inside pmap. It preserves the original invalidation target and final barriers,
and adds the store barrier used by the other pmap invalidation helpers.
The public declaration is alongside the existing kernel invalidation helper.
This replaces the source's TODO about moving the inline exec sequence to pmap.

A source audit finds that the boot CPU calls
`pmap_s1_invalidate_all_kernel()` before `enable_cpu_feat(CPU_FEAT_EARLY_BOOT)`;
`start_mmu` also broadcasts from assembly before that C feature setup. The
secondary CPU enables early features before reporting itself started, and CnP
initialization runs later at `SI_SUB_SMP`. These observations bound the runtime
repair; they do not establish safe coverage of the earlier invalidations.

This is an inferred coverage defect from the implementation and documented
workaround, not a reproduced hardware failure. It does not identify a CPU
startup hang's cause. Early assembly invalidations, EL2/stage-2 paths, late-CPU
feature timing and speculative-SSBS errata need separate review. No claim of
complete ARM errata coverage follows from these two changes.

The original `pmap.c`, `exec_machdep.c`, `identcpu.c` and `pmap.h` bodies at owned integration `6dedd5f0fb9533e1c2451dc470d89036d9101761`
and selected source `6cbe1e6a71567c05f7ec119775a60a51a9968f18` are byte-identical.
The candidate is on a separate branch and does not alter the frozen source,
sets or package construction already in progress.

For an independent description, NVIDIA's pinned
[Arm errata table](https://github.com/NVIDIA/NV-Kernels/blob/ae07646a606b3f18707246b0762464452cb40cbe/Documentation/arch/arm64/silicon-errata.rst)
maps X925 4193781 to ARM64_ERRATUM_4118414. Its
[broadcast completion helper](https://github.com/NVIDIA/NV-Kernels/blob/ae07646a606b3f18707246b0762464452cb40cbe/arch/arm64/include/asm/tlbflush.h#L162-L178)
uses a separate repeat-invalidation completion sequence. No Linux source is
copied into this patch; the completion sequences use the existing BSD pattern.

The changed `pmap.c`, `exec_machdep.c` and `identcpu.c` objects now compile
natively with FreeBSD Clang 21.1.8, the retained GENERIC configuration and
`-Werror`. The new helper is defined in the pmap object and referenced by the
exec object. All three outputs are AArch64 ELF objects. The first isolated
identcpu compile missed the adjacent `gicv5reg.h`; restoring the original
source directory's quoted-header search fixes the compile without changing
source or warning settings. Both the failed attempt and corrected output are
retained, and two physical hosts independently reopen all 37 evidence members.
The [development record](../verification/arm64-tlbi-completion-development-20261203.json)
binds the source, compiler, configuration and object hashes.

A fresh complete ARM64 kernel build and affected-hardware ASID, CnP,
exec/TBI, TLB/mmap/fork and idle-transition checks are pending. Compiler success
alone cannot reproduce or qualify the silicon erratum.

A read-only check of the running selected-source ARM64 VM binds the baseline
kernel to SHA-256 `9db66c02880fac2c02f527cbf27b831df32ef26381097f999de206ccbe375c77`.
It has 16 vCPUs reporting both A725 and X925 models (the current identification
string calls X925 "Cortex-A925"). After boot,
`hw.feat.errata_multi_tlbi=1` and `hw.feat.feat_tlbi_range=1`.
This establishes existing-kernel feature enablement for that VM boot; it does
not test the patch, establish early-boot timing or reproduce the erratum.

The candidate also corrects the displayed CPU name for
`CPU_PART_CORTEX_X925` from `Cortex-A925` to `Cortex-X925`, placing the entry
with the other Cortex-X models. Arm's
[Cortex-X925 Technical Reference Manual](https://documentation-service.arm.com/static/665741bb876c8d213b78610b#page=385)
identifies its MIDR part number as `0xD85`, matching the existing header.
The name is consumed by the diagnostic formatter; the numeric identity and
erratum matching stay unchanged. The baseline inventory above deliberately
retains what the unchanged running kernel printed. Corrected boot output is
pending a newly built kernel.

The owning queue entry is [ARM-TLBI-001](roadmap/active-work.md).
This document also retains the provider-neutral upstream report draft;
upstream filing and acceptance have not occurred.
