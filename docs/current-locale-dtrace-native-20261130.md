# Current locale, time and DTrace source checkpoint

This development branch composes source reviews #130, #131, #140 and #141
with owned main `9720a99c26cb`. All sixteen changed paths retain their reviewed
Git blobs and modes exactly; all other main paths are unchanged. The timezone
production correction is already in main, so that review adds its regressions.
The native-tested implementation is `bb8b1d0e6932`; documentation follows it.

## Fresh ARM results

The complete input snapshot matches all 115,693 tracked Git files, including
archive-ignored files. Every native case checks all input bytes, modes and
symbolic links before and after execution. The observed SDK is FreeBSD
16.0-CURRENT, API 1600032, with FreeBSD Clang 21.1.8. Builds and ordinary private
installs use original Makefiles, isolated objects and the original test bodies.

| Declared candidate inventory | Fresh result |
| --- | --- |
| Complete locale suite, including the Big5 regressions | 41 passes, one original expected failure |
| Complete default stdtime suite, including weekday regression | Nine passes |
| GB18030 generator regression | Original tool fails; candidate passes |
| DTrace C and C++ header cases | Original ARM tool fails both; candidate passes both, with all original optimization/reprocessing variants |

There are 54 distinct candidate cases: 53 passes, one expected failure and no
skips or unexpected source-test failures. The locale `iconv_samples` result
retains its upstream-declared PR lib/59019 expected-failure category. The two
Big5 regressions fail with original data and pass after the ordinary numeric
install; the sole added locale payload is its original eight-byte definition.
Every previous locale payload remains unchanged.

The private DTrace executable links the newly built static archive through
the original `LDADD_dtrace` hook and retains the declared library dependencies.
Its native link record and dynamic dependency check precede the tests. The
incorrectly bound earlier executable remains retained and unqualified.

Seven case records preserve six failed preparation, observer or binding
attempts and the successful continuation. Successful products and completed
tests with unchanged inputs are reused explicitly; no failed campaign status
is rewritten. The [development record](../verification/current-locale-dtrace-native-development-20261130.json)
maps results to their actual cases. All 1,404 selected evidence/product records
independently reopen on another physical host. The VM shuts down with all
buffers synced, QEMU exit 0 and unchanged source/ancestor images, within its
original allocation. Global base files, package database, locales and mounts
remain unchanged throughout the cases.

## Fresh matching-current AMD64 results

The same complete Git snapshot also passes fresh AMD64 execution on FreeBSD
16.0-CURRENT API 1600032 with Clang 21.1.8 in a four-CPU, four-GiB KVM guest.
Its complete inventory has the same 53 passes and one original expected failure,
with no skips or unexpected failures. Both GB18030 and Big5 baseline controls
reproduce their defects. The original AMD64 DTrace tool passes both header
cases, as expected for the ARM-specific defect; the candidate passes both too.
All 115,693 input members, global base files, package database, locales and
mounts remain unchanged.

All 1,349 selected AMD64 evidence/product records independently reopen on a
second physical host. The guest shuts down cleanly with QEMU exit 0 after
2,073.913 seconds of its original 3,600-second allocation; immutable root and
input ISO hashes remain unchanged. The initial memory-admission failure and
original SSH-readiness failure remain recorded. The successful allocation
retains the original memory/disk floors and uses bounded verification of owned
inputs. A separate worker-only SSH listener disables reverse DNS while retaining
the original host keys and key-only authentication. These preparation results
do not grant canonical lifecycle admission.

## Remaining qualification

The complete DTrace provider suite, full resulting
world/kernel/package/image qualification, canonical input/SDK/lifecycle
admission and release acceptance remain open. The configured canonical test
receipt is missing, and the documentation follow-up needs renewed human authority
review. No review marker is changed. This checkpoint changes neither published releases nor
the already-tested, unwritten R14 engineering image. All seventeen Daemonarchy
1.6 release goals retain their scope.
