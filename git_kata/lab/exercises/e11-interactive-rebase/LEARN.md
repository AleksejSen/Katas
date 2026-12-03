# Learn: interactive rebase

`git rebase -i` replays commits like a normal rebase (e10), but first
shows you the **plan** in your editor. By editing the plan you can
reorder commits, fold small fixes into the commit they fix, reword
messages, drop commits, split them, and run commands between them.

The usual use: tidy your own local commits before you push or open a
pull request. The golden rule from e10 applies: only rewrite commits
nobody else has.

---

## 1. Starting

```bash
git rebase -i HEAD~4        # the last 4 commits
git rebase -i main          # everything on this branch that is not on main
git rebase -i --root        # every commit, including the first one
git rebase -i a1b2c3d       # every commit AFTER a1b2c3d (it stays as is)
```

The commit you name is the **base**: it is not in the plan. To edit
commit X, start the rebase at X's parent (`X~1`).

## 2. The plan (todo list)

Git opens the editor with one line per commit, **oldest first** (the
reverse of `git log`):

```
pick d71e2bf Formatter: handle empty input
pick ac812a6 Add formater docs
pick 22c5c91 Add tests for CLI
pick 7fb6c80 Add CLI

# Rebase afd4187..7fb6c80 onto afd4187 (4 commands)
#
# Commands:
# p, pick <commit> = use commit
# r, reword <commit> = use commit, but edit the commit message
# e, edit <commit> = use commit, but stop for amending
# s, squash <commit> = use commit, but meld into previous commit
# f, fixup [-C | -c] <commit> = like "squash" but keep only the previous
#                    commit's log message, unless -C is used, in which case
#                    keep only this commit's message; -c is same as -C but
#                    opens the editor
# x, exec <command> = run command (the rest of the line) using shell
# b, break = stop here (continue rebase later with 'git rebase --continue')
# d, drop <commit> = remove commit
...
# These lines can be re-ordered; they are executed from top to bottom.
#
# If you remove a line here THAT COMMIT WILL BE LOST.
#
# However, if you remove everything, the rebase will be aborted.
```

Edit the lines, save and close the editor. Git then executes the plan
from top to bottom. Close without changes (or delete every line) to do
nothing.

| Command | Does |
|---------|------|
| `pick` | keep the commit as it is |
| `reword` | keep it, but stop to edit the message |
| `edit` | keep it, then stop so you can amend it or split it |
| `squash` | meld into the commit above; edit the combined message |
| `fixup` | meld into the commit above; **keep the message above**, drop this one |
| `drop` | remove the commit (deleting the line does the same) |
| `exec CMD` | run a shell command at that point; stop if it fails |
| `break` | stop here; `git rebase --continue` goes on |

**Reorder** by moving lines. **Squash/fixup** always melds into the line
directly **above**, so first move the fix below the commit it belongs to:

```
pick 2b2b2b2 Add parser
fixup 4d4d4d4 fix typo              ← moved up from further down
pick 3c3c3c3 Add tests for parser
```

## 3. When the rebase stops

It stops for `edit`, `reword`, `break`, a failing `exec`, and conflicts.
`git status` always tells you where you are and what is left:

```bash
git status                  # which command, what remains
git commit --amend          # change the commit you stopped at
git rebase --continue       # go on
git rebase --edit-todo      # change the rest of the plan
git rebase --skip           # drop the current commit (after a conflict)
git rebase --abort          # cancel everything: back to before the rebase
```

Conflicts work as in e10 (remember: ours = the new base, theirs = your
commit). Reordering commits that touch the same lines causes conflicts;
moving unrelated commits does not.

## 4. Splitting a commit

Mark it `edit`. When the rebase stops right after that commit:

```bash
git reset HEAD~1            # undo the commit, keep its changes in the files
git add a.txt
git commit -m "Add a"
git add b.txt               # or git add -p for parts of a file (e02)
git commit -m "Add b"
git rebase --continue
```

## 5. Fixup commits and `--autosquash`

When you notice a bug in an older commit, you don't have to rebase
right away. Commit the fix marked for that commit:

```bash
git commit -a --fixup=7e66eb5    # message: "fixup! Add login"
git commit -a --squash=7e66eb5   # message: "squash! Add login" (combine messages)
```

Later, `--autosquash` moves each one below its target and sets the
command for you:

```
$ git log --oneline
586eaea fixup! Add logout
5d97ffd Add profile
f41d661 Add logout
7e66eb5 Add login
$ git rebase -i --autosquash HEAD~3
pick f41d661 Add logout
fixup 586eaea fixup! Add logout
pick 5d97ffd Add profile
```

Just save. `git config --global rebase.autoSquash true` makes it the
default for every `rebase -i`.

`git commit --fixup=amend:HASH` also replaces the target's message,
`--fixup=reword:HASH` changes only its message.

## 6. Running tests on every commit: `--exec`

```bash
git rebase --exec 'sh test.sh' main     # test after each replayed commit
git rebase -i --exec 'make test' HEAD~5
git rebase -x 'npm test' --root         # -x is short for --exec
```

Git inserts `exec sh test.sh` after every `pick`. When a command fails,
the rebase **stops right after that commit**:

```
Executing: sh test.sh
Traceback (most recent call last):
  File "<string>", line 1, in <module>
AssertionError
warning: execution failed: sh test.sh
You can fix the problem, and then run

  git rebase --continue
```

Fix the code, `git commit -a --amend --no-edit`, and
`git rebase --continue` to go on. That way every commit builds and
passes tests, which matters for `git bisect` (e17). Without changing
anything, `--exec` is also a quick check: "do all my commits pass?"

## 7. Editing the plan without an editor

Git takes the editor from `GIT_SEQUENCE_EDITOR` (for the plan) and
`GIT_EDITOR` (for messages). Any command that changes a file works,
which is handy in scripts:

```bash
GIT_SEQUENCE_EDITOR="sed -i 's/^pick \(.*\) WIP$/drop \1 WIP/'" git rebase -i HEAD~5
GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash main   # accept the plan as is
```

## 8. Undo

Everything before the rebase is still in the reflog:

```bash
git reset --hard ORIG_HEAD       # right after the rebase
git reflog                       # find "rebase (start)"; the line below is where you were
```

---

## Cheat sheet

| Task | Plan / command |
|------|----------------|
| start | `git rebase -i BASE` (`HEAD~N`, `main`, `--root`) |
| reorder | move lines |
| fold a fix into the commit above | `fixup` |
| combine, edit message | `squash` |
| change a message | `reword` |
| remove | `drop` / delete the line |
| stop to amend or split | `edit`, then `git reset HEAD~1` to split |
| run a command between commits | `exec CMD` / `git rebase -x CMD BASE` |
| mark a fix for later | `git commit --fixup=HASH` |
| apply marked fixes | `git rebase -i --autosquash BASE` |
| go on / give up | `git rebase --continue` / `git rebase --abort` |
| undo | `git reset --hard ORIG_HEAD` |
