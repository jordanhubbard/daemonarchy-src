# Shared original native build support contract

Own the selected original share/mk rules, source and test Makefiles and parent Makefile.inc inputs once, together with the reviewed native-profile constructor, stage harness, original-case inventory, test/report configuration and release-policy binding. Preserve original source and tests; the wrapper must execute their real make targets with isolated objects, staging and explicit captured tools.

The retained profile declares `amd64` or `aarch64` through every stage command.
The build stage uses the corresponding FreeBSD machine pair and refuses a
compiler plan for a different architecture or OS before invoking make.
