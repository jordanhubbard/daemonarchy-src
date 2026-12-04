# Current UFS, SDIO and SDHCI kernel integration

This source candidate composes reviews #101, #136 and #138 with owned main
`b321ba9f5f24`, retaining every original review history and exact source blob and
mode. The native-tested implementation is `22eb15f7ba99`; later commits only
record evidence. All 115,703 tracked source members match Git, including files
normally omitted by archive attributes.

The changes preserve UFS ctime during deferred non-directory link accounting,
wait for bounded SDIO readiness and prioritize SDHCI transfer completion over
SDMA boundary reload. Original source, Makefiles and test bodies remain in place.

## Fresh native results

A four-CPU, eight-GiB ARM64 guest running FreeBSD 16.0-CURRENT API 1600032 and
Clang 21.1.8 builds the original complete `GENERIC-MMCCAM` kernel and configured
module selection in 238 seconds. Ordinary private `installkernel` stages 1,573
records, including 749 modules. A separate disposable guest boots that exact
kernel and matching module tree while preserving the original installed base.

| Original UFS suite | Passed | Failed | Skipped or broken |
| --- | ---: | ---: | ---: |
| Unchanged baseline kernel | 77 | 4 | 0 |
| Newly built combined kernel | 81 | 0 | 0 |

Both runs use the same test binary: all 72 original sync cases and nine ctime
controls. Independent review of both original closed Kyua databases verifies
integrity, identical case names and the actual result categories. The baseline
failures are precisely the rename/unlink controls with soft updates, with and
without journaling. Source bytes, original base files and the package database
remain unchanged; all test mounts and memory disks are restored.

All 19 SDHCI and 36 SDIO production-excerpt controls pass natively on ARM64 and
under Linux sanitizers. A separate native AMD64 API 1600029/Clang 21.1.8 worker
also passes all 55; original-code controls compile and reproduce ten SDHCI and
28 SDIO assertion failures. These explicit service-stub controls do not establish
kernel ABI, controller hardware or matching-current AMD64 kernel acceptance.

All 1,623 producer records, 14 acceptance records and 56 AMD64 control records
independently reopen on a second physical host. Both ARM VMs shut down with
QEMU exit 0 within their original allocations and unchanged parent disks. The
[evidence record](../verification/current-kernel-native-development-20261130.json)
binds the source, kernel, identical test binary, archives and original databases.

Preparation failures remain retained. The first blank-disk guard stops before
formatting because it assumes UFS instead of the actual ZFS root. The corrected
case proves the real root device before formatting its separate blank owned disk.
The first acceptance attempt stops before UFS testing because reboot cleared its
temporary source manifest; the exact manifest is then restored to durable work
storage. No native test or deadline is weakened and no failed case is rewritten.

## Matching-current AMD64 results

A fresh four-CPU, eight-GiB KVM guest with matching kernel/userland API 1600032
and Clang 21.1.8 also builds the original complete `GENERIC` kernel and configured
module selection. Ordinary private installation stages 1,785 records, including
889 modules. All 55 production-excerpt controls pass on this matching-current
AMD64 SDK as well; the older-API controls above retain their original scope.

The same original AMD64 UFS binary runs all 81 cases on both kernels: baseline
77 passes/four failures, then 81 passes with no skips or broken cases after a
separate guest boots the exact new kernel and matching module tree. Independent
closed-database review confirms identical case names and precisely the same four
baseline defect cases as ARM64. Source, original base files and package database
remain unchanged; all test mounts and memory disks are restored.

All 1,835 producer records and ten acceptance records independently reopen on a
second physical host. Both guests shut down with QEMU exit 0 within their
original allocations; original SDK/ISO and producer root/work disks remain
unchanged. The retained long-console-command truncation is resolved with short
bounded control commands, without changing authentication or any native test.
A local observation-directory mistake is also retained and corrected from the
authoritative worker launch; it changes no source, test or product result.

## Remaining qualification

Renewed full SD controller and SDIO runtime on this composed kernel,
physical native SD/Ethernet/Wi-Fi, the
separate MMCCAM discovery warning and resulting world/pkgbase/image acceptance
remain open. The original source #101 installed-wheel gate still has its later
HTML-journey failure; this UFS result does not promote that gate to success.
Canonical SDK/TCB, per-unit packaging and lifecycle admission are also open.
Five locks are current; documentation authority review remains stale and the
canonical receipt is unearned. No marker or receipt is fabricated.

All seventeen Daemonarchy 1.6 goals retain their original scope. Published media,
the tested R14 image and the unwritten physical USB stick remain unchanged.
