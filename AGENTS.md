# Literate AI agent entry point

## STOP — All post-1.6.x work has moved to the monorepo

All ongoing development (Daemonarchy 1.7 and later) takes place in the unified
monorepo:

- **Canonical repository:** `https://github.com/jordanhubbard/daemonarchy` (`main`)

Do **not** open PRs or land new 1.7+ changes on this repository's `main` branch.
Direct all subsequent changes to `jordanhubbard/daemonarchy`.

The **only** active resident of the pre-monorepo multi-repository layout is
maintenance for **`1.6.x` releases** (e.g., `release/1.6*`), which still use
the legacy repository structure.

Read and follow `SKILL.md` before changing this framework or any project that uses its
canonical taxonomy. Treat that file as the provider-neutral onboarding authority.

Before creating a linked Git worktree, run
`litai project worktree location . --json` and use the returned repository-owned
`worktree_root` with a short, portable name. Keep that `.worktrees/` directory
ignored. Do not create sibling worktrees or use external temporary directories
as placement fallbacks.
