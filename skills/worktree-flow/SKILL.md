---
name: worktree-flow
description: Use when starting feature work, or when deciding where a change should live, in a repo that keeps main integrate-only. Explains the worktree-only discipline and how finished branches get landed by the merge-agent.
---

# Worktree merge flow

This repo (or your workflow) treats the integration branch (`main`/`master`) as
**integrate-only**: no feature commits land on it directly. All changes happen on feature
branches inside git worktrees, and a dedicated **merge-agent** lands them one at a time.

A PreToolUse guard blocks file edits when you are on the integration branch outside an
active merge/rebase — so if an edit is refused with "branch is integrate-only", you are in
the wrong place: move to a worktree.

## Starting feature work

1. Create an isolated worktree on a new feature branch, branched from the latest local
   integration branch. Use your harness's native worktree support if it has one, otherwise:
   ```
   git worktree add .claude/worktrees/<slug> -b <feature-branch>
   ```
2. Do ALL of the change there. Commit on the feature branch. Never edit files checked out
   on the integration branch.

## Landing finished work

- Run `/land <branch...>` (or dispatch the `merge-agent`) once one or more feature branches
  are finished. The merge-agent rebases each onto the latest local integration branch,
  resolves conflicts, verifies (build + tests), and merges — **one branch at a time**.
- The merge-agent merges **locally only**: it never pushes and never opens a pull request.
  Pushing stays a deliberate manual step.

## Why this shape

- The integration branch always reflects verified, merged work — never half-finished edits.
- Parallel feature work never collides: each worktree is an isolated checkout.
- A single serialized merge queue means conflicts are resolved with full intent, one at a
  time, instead of racing.
