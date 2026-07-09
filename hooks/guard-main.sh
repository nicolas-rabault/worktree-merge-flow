#!/usr/bin/env bash
# worktree-merge-flow: keep the integration branch (main/master) integrate-only.
#
# Blocks Edit/Write/MultiEdit/NotebookEdit when the target file lives on the
# main (or master) branch, forcing feature work into a git worktree that sits
# on its own branch. Conflict resolution during an active merge/rebase is
# allowed, and WMF_ALLOW_MAIN_EDIT=1 is a one-shot escape hatch.
#
# PreToolUse contract: exit 0 = allow, exit 2 = block (stderr shown to Claude).

input=$(cat)

extract() {
  printf '%s' "$input" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -n1
}

file=$(extract file_path)
[ -z "$file" ] && file=$(extract notebook_path)
[ -z "$file" ] && file=$(extract cwd)
[ -z "$file" ] && exit 0

dir=$file
[ -d "$dir" ] || dir=$(dirname "$file")

branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
[ -z "$branch" ] && exit 0                       # not a git repo -> nothing to guard

if [ "$branch" != "main" ] && [ "$branch" != "master" ]; then
  exit 0                                          # feature branch / worktree -> allow
fi

gitdir=$(git -C "$dir" rev-parse --git-dir 2>/dev/null)
if [ -n "$gitdir" ]; then
  if [ -f "$gitdir/MERGE_HEAD" ] || [ -d "$gitdir/rebase-merge" ] || [ -d "$gitdir/rebase-apply" ]; then
    exit 0                                        # active merge/rebase -> conflict resolution allowed
  fi
fi

[ "${WMF_ALLOW_MAIN_EDIT:-}" = "1" ] && exit 0    # explicit one-shot override

echo "BLOCKED: branch '$branch' is integrate-only. Make this change in a git worktree on a feature branch, then let the merge-agent land it onto '$branch'. (One-shot override: set WMF_ALLOW_MAIN_EDIT=1.)" >&2
exit 2
