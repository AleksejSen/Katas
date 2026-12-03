# Interactive rebase: reorder, squash, fixup, reword, drop, edit, autosquash, exec

**Scenario:** before you share your work, make the history tell a clear
story: typo fixes folded into the commit they fix, junk dropped, commits
in a sensible order with good messages. `git rebase -i` lets you do all
of that in one editor session.

Practice repositories: `~/practice/e11/{history,autosquash,exec,split}/`
Answers: `~/answers/e11/qN`

None of these commits are pushed, so rewriting them is fine.

---

## Tasks

**history/**: look at `git log --oneline`. Make it exactly this, oldest
first:

```
Initial commit
Add parser               (with the "fix typo" commit folded in)
Add tests for parser
Add formatter            (with "Formatter: handle empty input" folded in)
Add formatter docs       (was "Add formater docs": fix the message)
Add CLI
Add tests for CLI        (the tests now come after the CLI)
```

1. Do it with **one** `git rebase -i`. The `WIP` commit (it only adds
   `debug.txt`) must disappear completely. All other files stay exactly
   as they are now.

**autosquash/**: `Add login` has a bug: `login()` should return
`user in USERS`, not `user == 'admin'`. Two more commits came after it.

2. Fix the bug in a new commit made with `git commit --fixup` pointing at
   `Add login`.
3. Let `git rebase -i --autosquash` fold the fix into `Add login`. The
   history must again be the four original commits.

**exec/**: `test.sh` checks that `add(2, 2) == 4`. It passes now?
Try `sh test.sh`. Somewhere in the history it started failing.

4. Use `git rebase --exec` to run `sh test.sh` after **every** commit
   (from the very first one: `--root`). The rebase stops at the first
   commit that fails. Save its subject in `q4`.
5. Fix the bug **in that commit** while the rebase is stopped there,
   then continue. In the end every commit must pass `test.sh`, and the
   commit list is unchanged.

**split/**

6. `Add a and b` should be two commits: `Add a` (only `a.txt`) and
   `Add b` (only `b.txt`), in that order, before `Add c`. Use the `edit`
   command of `rebase -i`.
7. Which todo command melds a commit into the one above it **and
   discards its message**? Write it into `q7`.

Check your work with `kata check e11`.
