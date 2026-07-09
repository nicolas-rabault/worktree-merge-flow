# worktree-merge-flow

A Claude Code plugin for **worktree-only development with a serialized merge queue**.

The integration branch (`main`/`master`) stays *integrate-only*: no feature commits land on
it directly. All work happens on feature branches inside git worktrees, and a dedicated
**merge-agent** lands finished branches one at a time — rebasing, resolving conflicts, and
verifying (build + tests) each before merging. It merges **locally only**: it never pushes
and never opens a pull request.

## What's in the box

| Piece | What it does |
|---|---|
| `hooks/guard-main.sh` | PreToolUse guard: blocks `Edit`/`Write`/`MultiEdit`/`NotebookEdit` on the integration branch (outside an active merge/rebase), forcing feature work into worktrees. |
| `agents/merge-agent.md` | The integration subagent. Lands finished worktree branches onto local main one-by-one, auto-detecting the repo's test command. |
| `commands/land.md` | `/land <branch...>` — dispatches the merge-agent on the named (or picked) worktree branches. |
| `skills/worktree-flow/` | Explains the discipline: how to start feature work in a worktree and land it. |

## Install

```
/plugin marketplace add nicolas-rabault/worktree-merge-flow
/plugin install worktree-merge-flow@worktree-merge-flow
```

Then restart Claude Code so the hook, agent, command, and skill load.

## Use

1. Start feature work in a worktree on its own branch (the `worktree-flow` skill has the
   commands). Editing files on `main` is blocked by the guard.
2. Finish and commit on the feature branch.
3. Run `/land <feature-branch>` — or just tell Claude to "land these branches". The
   merge-agent rebases, verifies, and merges each onto local main, one at a time, and
   reports what merged and what was held back.
4. Push when *you* decide to. The plugin never pushes for you.

## Notes / customization

- **Integration branch**: detected automatically (`main`, else `master`, else the repo
  default). No config needed.
- **Verification command**: the merge-agent detects `npm`/`pnpm`/`yarn test`, `make test`,
  `cargo test`, `pytest`, `go test`, and asks if none match. Edit `agents/merge-agent.md`
  to hard-wire your own gate.
- **Escape hatch**: a deliberate one-off edit on the integration branch is allowed with
  `WMF_ALLOW_MAIN_EDIT=1` in the environment.

## License

MIT
