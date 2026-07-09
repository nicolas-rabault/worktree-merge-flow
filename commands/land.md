---
description: Land finished worktree branches onto local main via the merge-agent
---

Dispatch the **merge-agent** (Task tool, `subagent_type: "merge-agent"`) to land finished
worktree branches onto the local integration branch, one at a time, rebasing and verifying
each.

Branches to land: $ARGUMENTS

If no branches are named above, first run `git worktree list` to show the active worktrees
and their branches, then ask the user which ones to land. Pass the chosen branches — plus
any conflict-resolution intent the user gives — to the merge-agent.

Do not push and do not open a pull request; the merge-agent lands locally only.
