# Initial original-source units

These three leaf contracts and two support contracts select a small real dependency closure. They do
not catalogue the whole source tree or constitute execution admission. Keep
discovered, registered, locked, admitted, built, tested, accepted and packaged
counts separate. Unselected inputs remain in their original source locations.
The [authority and acceptance map](../architecture/design-traceability.md) connects these
boundaries to the complete source-development requirements and missing evidence.

| Unit | Original inputs | Relationships |
| --- | --- | --- |
| libutil-header | `lib/libutil/libutil.h` | Shared public header owned once; all consumers bind its exact bytes. Other declarations remain present, without claiming their implementations. |
| expand-number | `lib/libutil/expand_number.c`, `lib/libutil/expand_number.3`, `lib/libutil/tests/expand_number_test.c` | Build dependency on the header; original signed/unsigned parser implementation and four original ATF cases. This is a parser slice, not the complete libutil library. |
| truncate | `usr.bin/truncate/truncate.c`, `usr.bin/truncate/truncate.1`, `usr.bin/truncate/tests/truncate_test.sh` | Build dependency on the header and runtime dependency on the parser slice; twenty original ATF shell cases. |
| native-build-support | Shared `share/mk`, selected parent/leaf Makefiles, profile and test/report helpers | Build dependency on the captured bootstrap; owned once for all three leaves. |
| native-bootstrap | Explicit captured compiler, sysroot, resources, runtime and test tools | Unknown host-bootstrap provenance; copying or locking these bytes does not admit their producer. |

The original `usr.bin/truncate/Makefile` declares `LIBADD=util`. A selected parser
slice must use a distinct private library identity and installation prefix; it
must not replace system libutil or claim all its symbols. Retain the original
Makefiles and shared native build rules as explicitly owned build inputs when
forming the executable manifest. The two support contracts own the selected
bootstrap/build/test infrastructure. Missing ownership must refuse
admission rather than assigning unreviewed files to an arbitrary leaf.

Compiler/linker binaries, resource directories, system headers, startup objects,
linker scripts, runtime libraries, ATF/Kyua and any report-producing interpreter
need explicit custody and bootstrap provenance. A copied host SDK has unknown
source-build provenance. Never attribute it to this fork without a recorded build.

Bind native target, ABI, options, flags, packaging and toolchain through selected
Flavors and the retained profile, separately from unit identity. The unit slots
require the local `source-freebsd` OS policy and the framework's pinned
`package-pkg` provider. The provider is imported at framework revision
`ab15e04e9fb6aadadf26c9a8085640eec275edcc`, including its retained-origin,
live-admission and independent native-inspection requirements.
These choices select OS and package intent, not a compiler or executable build
profile. Standard binding, admitted compiler/runtime inputs, actual execution
and package qualification remain required. The source target Flavor contributes
no generation command or ambient compiler fallback.

Prepare native amd64 profiles with `--machine-arch amd64` and native ARM64
profiles with `--machine-arch aarch64`. The constructor binds the selection in
every action, and the stage harness sets FreeBSD's corresponding machine pair.
It checks the captured compiler's actual FreeBSD target and exact linker before
make runs. The default remains amd64 for existing invocations. This selection
does not admit a compiler SDK, choose a worker or provide architecture coverage.

This adopted project has a Standard lifecycle binding and complete installed
test receipt policy. The initial reviewed plan/apply transaction used framework
revision `4613eda2447eca5ad02b1abee2130375b83b29de`, plan identity
`sha256:a8369c3fc540e0f8cf6d186eb23c6cc2fa45ab005e5e74e44dd228965dabf14f`,
and installed distribution identity
`sha256:6c341fe24f1c3fbc859620227ea453d122cd842fc73bc5c920a99063e4ad3cdb`.
The controller review's previous rebind used framework revision
`d6070ba530a743f323e12e23b37b2c7840d49a3b`, plan identity
`sha256:f274b56021aa1800589687b631fe41349fdff5ebf12a058c8dab0fc153bb95a0`,
and installed distribution identity
`sha256:45a9c62db237a2b5facee35f992b33fde07b8643c44eccf94f6a654debb633e4`.
The current controller binding uses installed framework revision
`2b29c1e621a9e4fee5c4f12d273010a142560cfd`, reviewed plan
`sha256:e6f8d2166412b774206eb260334b6ebd1c29d1ffcc6e311ba6a33b85b3b6ae1c`, and distribution
`sha256:ee2278f6f21cd9bfb320d4d42a481e4600e05027d826e631c0263aa51cfea15c`.
Its exact native ARM64 framework and 37 dependency distributions install offline
and pass CLI startup and native-extension imports. The
[renewal record](../../verification/standard-2b29c1e6.json) preserves the unchanged
Standard policy and sixteen evidence kinds. The current selected ARM64
[local-runtime run](../../verification/arm64-original-source-local-runtime-20261204.json)
now compiles the original units, passes all 24 original cases without skips and
passes eleven independent utility cases, with actual secondary-account access
and cleanup. Both physical readers verify the retained receipt and all archived
inputs/products. This is distinct from canonical Standard/SDK, complete-source,
per-unit package and release admission, which remain open.
A separate reviewed native project using installed `6e370033` now passes the
selected original and independent suites. The [development record](../../verification/source-native-development.json)
retains its local-runtime receipt and cleanup evidence; it does not advance this
checkout's Standard pin or qualify its source-built SDK.
The rebind preserves original-source authority but marks accepted source
membership and the test receipt stale until a complete rebuild. It grants no
native tool admission or execution qualification.

The project declares `verification/current.json` as the eventual Standard test
receipt path. This is an output destination, not a receipt or evidence claim; the
file remains absent until the complete lifecycle earns one. The first installed
binding needs this path before adding a receipt policy.

The parser cases are `expand_number__ok`, `expand_number__bad`,
`expand_unsigned` and `expand_generic`. Preserve the utility's complete original
inventory; its `deallocate` case requires root. An unprivileged skip does not
establish complete coverage. Use the closed native Kyua database reporter
described in `tools/daemonarchy/README.md` without inventing pass reports.
`bad_truncate` and `cannot_open` require an unprivileged user. The original
Kyua requirements checker rejects these when invoked as root without configured
`unprivileged_user`; bind that selection explicitly in the reviewed guest
configuration. Preserve each case's required-user semantics rather than running
all cases as root or counting a context-related skip as complete coverage.

`tools/daemonarchy/retained/original-cases.json` is the reviewed selection consumed
by the existing Kyua report producer. It declares the four original parser and
twenty original utility registrations as `parser.*` and `truncate.*` report IDs,
using test-program names `expand_number_test` and `truncate_test`. Before a run,
compare the actual newly built ATF listings with this exact selection. The source
registration check and inventory parser validate authoring only. The later native
run matches the complete inventory and passes all 24 cases without skips. No
selected case has an authorized skip.

Independent acceptance must inspect actual file sizes/content preservation and
malformed-input refusal separately from original tests. Changed source, shared
header, dependency, options or compiler must invalidate the affected plan,
actions, receipts and packages. Package source/build support units as well as
runtime products. Preserve license notices and observed dependency metadata.

### Prepared utility verifier policy

`verification/retained-project-acceptance.json` uses the framework's typed
retained acceptance policy and filesystem cases. Eleven cases declare exact
fixture bytes, expected file lengths/content digests, command results and bounded
resources. They cover prefix preservation, zero-filled growth, relative sizes,
creation, no-create, reference sizes, multiple operands, binary suffixes,
rounding up and invalid-size refusal without changing the fixture.

The policy binds all five current Component lock identities. Its intended
sealed executable is `products/bin/truncate`, with acceptance action
`accept-truncate`. The eventual profile must select that policy identity, declare
the same exact acceptance inventory and include the executable in its build and
package inventories. Use the existing Standard acceptance owner; do not add a
shell runner that independently awards acceptance.

Keep this verifier policy outside the retained input manifest's roots: the
framework withholds independent expectations from build commands and rejects a
policy included among build inputs. Component lock changes require a fresh
review of the policy binding. The separate native run now matches all eleven
declared cases against the built utility and admits its local-runtime receipt. That result does not supply an
admitted SDK, the canonical Standard lifecycle receipt, per-unit package
acceptance or installation/update/rollback qualification.


### Independent sealed parser consumer checkpoint — December 4

The [native linked-consumer record](../../verification/arm64-sealed-parser-consumers-20261204.json)
uses the exact parser archive and shared header from retained receipt
`6214c713`. Four C11 consumer variants cover direct and generic signed/unsigned
calls. Their [source](../../verification/parser-consumers-20261204/consumer.c)
and [declared expectations](../../verification/parser-consumers-20261204/cases.json)
are preserved separately from the original build inputs. All 160 cases match
before and after moving the private payload: zero, negative zero, signs and
leading whitespace, native bases, binary suffixes, signed/unsigned range limits,
overflow and malformed inputs. The 320 observations include 168 deliberately
expected API errors; the probe processes themselves exit zero.

All consumers run as UID 65534. Native symbol inspection confirms the selected
archive supplies both parser entrypoints, and dependency inspection finds the
declared source-built SDK runtime with no system libutil dependency. Direct and
generic recipes produce the same respective signed/unsigned binary bodies;
four variants are two distinct ELF bodies, not four distinct packages. Complete
SDK inventories verify before and after, and the original CAS product bytes
still match in the root postflight. The guest kernel and ELF interpreter remain
platform dependencies. The final continuation takes 8.257 seconds, reusing one
successful compile/link from the failed inspector attempt; it is not a clean
full-lifecycle timing or a measured speedup.

Initial workspace-path and missing-inspector failures remain retained. Both
physical hosts independently reopen all 712 archived members and replay the
case, stream, symbol, dependency and artifact checks. This checkpoint does not
mint a canonical retained acceptance or Standard receipt, admit the SDK, reopen
per-unit pkg products, rerun original suites or close SRC-UNIT-001. Bind the
independent parser policy through the canonical lifecycle and qualify package,
installation/update/rollback and complete-tree requirements separately.

The native package-stage checkpoint first completes original compilation, then
refuses snapshot file permissions before original tests or package construction.
Retained execution enforces read-only 0444/0555 inputs. The corrected source
stager reconstructs their reviewed 0644/0755 logical modes on new output copies,
retaining bytes and both link forms; it leaves inputs and private backing roots
unchanged. Other private or shared-write modes still refuse before export.
[The repair record](../../verification/native-unit-readonly-source-stage-repair-20261204.json)
retains the failed boundary and host controls; a fresh native run is required.

The next native attempt reaches source/build export capture, where the original
nullable tree policy refuses the preserved links. The unit-package variant now
selects the framework's existing faithful topology capability for its input
manifest and inherited export capture. Case-folding collision checks remain
conservative; closed symbolic and physical hard links retain their topology,
and escaping links refuse. The default profile keeps its preceding policy.
[The native export-reader control](../../verification/native-unit-export-topology-repair-20261204.json)
reopens all 5,061 output members, including 28 links and four consumers, without
modifying them or granting admission. Original tests, independent acceptance
and package qualification still require the fresh complete lifecycle.

### Prepare the selected native unit packages

`prepare-unit-packages.py` authors exact package intent for the five selected
units. The committed default is `FreeBSD:16:amd64`. For a native ARM64 variant,
use a separate working tree and explicitly select `FreeBSD:16:aarch64`; never
rewrite declarations after reviewing an execution plan. ABI changes alter the
request bytes, locks, withheld policy binding and retained plan. The profile
constructor refuses declarations for another ABI instead of changing them.

```sh
python3 tools/daemonarchy/prepare-unit-packages.py --abi FreeBSD:16:aarch64
# Lock in dependency order, with the existing FreeBSD/pkg selections:
for unit in native-bootstrap native-build-support libutil-header expand-number truncate; do
    litai lock tools/daemonarchy/components/$unit --target freebsd || exit
done
python3 tools/daemonarchy/prepare-unit-packages.py --abi FreeBSD:16:aarch64 --bind-policies --unit-acceptance
python3 tools/daemonarchy/prepare-retained-profile.py --name unit-arm64 \
    --machine-arch aarch64 --secondary-account REVIEWED_ACCOUNT --unit-packages
```

The explicit `--unit-acceptance` selection writes all 171 expectations to the
framework's canonical withheld `verification/retained-project-acceptance.json`.
The eleven original utility case objects remain intact. The committed default
keeps the original eleven-case profile; package profile preparation refuses a
policy for the wrong variant before creating generated inputs. An alternate
policy filename alone cannot select the installed verifier's expectations.

Use the installed public `litai package retained-units observe-tools` operation
on the actual FreeBSD worker to obtain the current pkg/libarchive observations.
Retain those observations outside build inputs. The existing public
`execution-plan` operation takes the generated manifest/profile, the explicit
`verification/retained-unit-package-policy.json` budgets and that tools file.
Review its exact retained-plan and package authorization identities before the
corresponding `execute` operation with explicit host-execution acknowledgment.
A preview grants no execution or package admission. Native execution rechecks
the actual tools and ABI. Retain original verification evidence for the later
fresh-admission `verify-plan` and `verify` operations; historical `inspect` alone
does not qualify the packages.

The opt-in profile keeps all 24 original cases and eleven utility cases. It
adds four parser-consumer executables and 160 withheld parser cases; API error
checks compare the declared return/errno values without asserting unspecified
output values. The consumer programs are private verification resources rather
than desktop applications. Source, build support and the exact captured external
bootstrap tree are exported under separate source/build unit prefixes. The
source copy preserves relative file symlinks and same-unit hard links, and
refuses escaping or cross-unit aliases without an explicit tree-link design.
Original source paths, test bodies and the 300-second action limits remain intact.

Each private package uses `/usr/local/share/daemonarchy-src/retained`, with an
explicit output partition and ABI/version-bound build-input edges. The parser
slice remains a private static library; it does not replace system libutil. All
packages carry their unit declaration, license reference, Component/lock and
source/resolved BOM evidence. The bootstrap package retains observed external
origin and incomplete source/license provenance; the source root copyright is
not a claim to license every captured third-party tool. These preparation and
archive checks do not admit a source-built SDK, qualify installation/update/
rollback, cover amd64 execution, establish full-tree ownership or authorize a
release. Complete those requirements before product package qualification.
