# Git Workflow Standard (`GIT_WORKFLOW.md`)

All repositories follow **Trunk-Based Development** with short-lived task branches, **Conventional Commits**, **Squash & Merge**, and automatic issue/milestone lifecycle tracking.

## Branch Naming

- **Protected branch:** `main` (direct pushes, force pushes, and deletion are disabled).
- **Task branches:** `<type>/issue-<N>-<slug>` or `<type>/<slug>` (`[a-z0-9-]`, `<= 50` chars).

## Conventional Commits

`<type>(<scope>): <imperative lowercase description>` (`feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `ci`, `build`).
