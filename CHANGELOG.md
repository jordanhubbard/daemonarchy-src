# Daemonarchy source development changes

## Unreleased

- Bind native retained source actions to an explicit amd64 or aarch64 machine
  selection and refuse compiler plans for another architecture or operating
  system before invoking the original make targets. Native suite and canonical
  SDK/lifecycle qualification remain separate.

- Stop the Apple T2 (ANS2, 106b:2005) NVMe controller from raising a fatal
  status under concurrent writes. The driver now rings the completion queue head
  doorbell once per completion, before the tracker and its command ID can be
  reused, and never rewrites the doorbell with an unchanged value. Before the
  fix, a MacBookPro16,1 faulted within seconds at queue depth 4 or more, on
  both the 1.1.1 and 1.3.1 kernels. With it, five rounds over all 1,906 cached
  packages and 4.8 million 4 KiB random writes at queue depth 48 completed
  without a recovery event.

- Restore the root coding-agent entry point to the existing source-development
  `SKILL.md` and require repository-owned, ignored worktree placement.

- Snapshot the selected debug NIC MAC and actual local/peer addresses separately
  from ordinary netboot variables. Refuse a partial environment export so the
  kernel cannot receive mixed handoff identity. Native sanitizer checks cover
  every export failure and independence from later netboot metadata changes.

- Propagate EFI metadata and boot-service exit errors before final module copying.
  Native production-code fixtures reproduce the ignored-error failure, then pass
  map/allocation/exit/retry/success checks with address/undefined-behavior sanitizers.
- Preserve fragmented NFS traffic while the debug console shares the NIC. The old
  parser mistakes fragment payload for a UDP port; corrected code passes native
  checks and an actual 8192-byte fragmented NFS transfer that stalls on the old EFI.
  The rebuilt EFI also passes adversarial sessions, TFTP/queue pressure and remote
  kernel boot followed by independent SSH. Physical firmware remains unqualified.

- Add native tests of the actual EFI networking driver with scripted firmware
  callbacks. Timeouts, late/error completions, shutdown quarantine, RX ownership,
  allocator failure and polling bounds pass address/undefined-behavior checks.
  Fix the reproduced frame-size overflow and reject missing/invalid SNP modes.
  Refuse native FreeBSD kernel handoff while the debug NIC remains active or
  firmware shutdown failed, preserving loader memory with uncertain DMA ownership.
  FreeBSD lacks LeakSanitizer; explicit RX allocation balance remains checked.

- Implement an opt-in authenticated wired UEFI loader console and standalone
  controller, retaining local recovery, bounded output and fresh-session replay
  protection. The native FreeBSD EFI build and initial real UEFI VM checks pass,
  including remote variable inspection/update, retransmission, reconnect and boot
  followed by independent kernel/SSH observation. Physical firmware/NIC and
  remaining fault/netboot checks still block release acceptance.

- Add single-attempt EFI receive polling for a zero timeout, preserving the
  existing timed receive path and negative-timeout refusal.

- Run all 24 original parser/utility cases successfully in a disposable FreeBSD
  guest against the unchanged retained native products, including privileged
  deallocation and both unprivileged cases. Verify the closed Kyua database
  against the exact inventory and restore the probe permissions and account
  state. This manual capability result does not supply installed framework
  grants, independent acceptance or per-unit package admission.

- Rebind reviewed project authority to the exact installed framework wheel with
  the shared retained `build`/`test` frontend, preserving all sixteen Standard
  evidence requirements. Native profile execution and package admission remain
  unfinished.

- Bind the selected original parser and utility suites to an exact 24-case
  inventory for the existing Kyua report producer. A direct native probe
  now records 23 passes and the root-required deallocation skip. Canonical
  program-list comparison, installed lifecycle execution and privileged acceptance
  remain pending; no case may silently disappear or become an authorized skip.

- Prepare eleven independent utility filesystem acceptance cases through the
  existing typed verifier policy, bound to the current source-unit locks. Check
  exact file contents and lengths as well as command results; execution against
  sealed, newly compiled products remains pending.

- Select explicit original-FreeBSD OS and pinned native-pkg policies through
  each unit's Flavor slots. Preserve retained origin and live-admission guards;
  a selected provider is not a constructed or qualified package.

- Preserve both root-only deallocation and unprivileged permission-error case
  requirements in the original utility acceptance contract and test plan.

- Add initial canonical original-source contracts for the libutil public header,
  number-parser slice and truncate utility, with explicit dependencies, public
  interfaces and original-test/independent-acceptance requirements. Preserve all
  upstream source locations. Contract validation and target locks are separate
  from native execution and per-unit package qualification, which remain open.
- Document original authority, source/build provenance, complete-tree coverage,
  incremental invalidation and VM installation/recovery requirements.
- Bind the reviewed original-source adoption boundary without moving source or
  advancing legacy conversion stages. This metadata grants no execution admission.
- Keep the standard `docs/` queue and review paths usable and separate the owned
  `daemonarchy` integration branch from upstream-tracking `main`.
