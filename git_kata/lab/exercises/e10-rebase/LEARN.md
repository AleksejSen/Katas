# Learn: rebase

Merging joins two lines of history with a merge commit. **Rebasing**
takes your commits and replays them, one by one, on top of another
commit, as if you had started your work there. The result is a straight
line. This guide covers how rebase works, conflicts during a rebase,
`--onto`, and when **not** to rebase.

---

## 1. What rebase does

```
before:  A ← B ← E ← F            main
               ↖
                C ← D             feature/a

git switch feature/a
git rebase main

after:   A ← B ← E ← F            main
                       ↖
                        C' ← D'   feature/a
```

Git finds the commits on feature/a that are not on main (C and D),
then for each one applies the same change on top of F, creating **new**
commits C' and D'. Same changes and messages, but a different parent,
so a **different hash**. The old C and D are left behind (the reflog
still has them).

```
$ git switch feature/a
$ git rebase main
Successfully rebased and updated refs/heads/feature/a.
$ git log --oneline --graph --all
* 49141f5 Improve a
* 4671fda Add a
* eb42414 Add license
* b607b54 Add README
* ec0a868 Initial commit
```

Now main can take the feature as a fast-forward, with no merge commit:

```bash
git switch main
git merge --ff-only feature/a
```

`git rebase main feature/a` does the switch and the rebase in one
command.

## 2. Rebase or merge?

| | Merge | Rebase |
|--|-------|--------|
| history | true: shows that work happened in parallel | rewritten: looks like it happened in order |
| shape | merge commits, a graph | a straight line |
| commits | unchanged | new hashes |
| conflicts | resolved once, in the merge commit | resolved per replayed commit |
| safe on shared branches | yes | **no** |

A common workflow uses both: rebase your own feature branch onto main to
catch up and tidy it, then merge it (fast-forward, or `--no-ff` for a
visible merge).

## 3. The golden rule

**Don't rebase commits that others already have.** Rebase replaces
commits with new ones. If someone else built on the old ones, their
history and yours no longer match, and the next pull mixes old and new
copies of the same commits.

Rebasing your own branch that only you use is fine, even after pushing
it, as long as you push with `git push --force-with-lease` (e15) and
nobody else works on it.

## 4. Conflicts during a rebase

Each replayed commit can conflict, just like a merge:

```
$ git rebase main
Auto-merging config.yml
CONFLICT (content): Merge conflict in config.yml
error: could not apply 2387100... Add retries
hint: Resolve all conflicts manually, mark them as resolved with
hint: "git add/rm <conflicted_files>", then run "git rebase --continue".
hint: You can instead skip this commit: run "git rebase --skip".
hint: To abort and get back to the state before "git rebase", run "git rebase --abort".
```

```
name: app
<<<<<<< HEAD
timeout: 30
=======
timeout: 20
retries: 3
>>>>>>> 2387100 (Add retries)
log: info
```

**Ours and theirs are swapped** compared to a merge. During a rebase,
`HEAD` is the new base (main plus the commits replayed so far), and
*theirs* is your own commit being replayed. So `git checkout --ours
FILE` takes main's version, `--theirs` takes your commit's version.

```bash
# edit the file, then
git add config.yml
git rebase --continue     # replays the rest (opens the editor for the message)
git rebase --skip         # drop this commit and go on
git rebase --abort        # back to exactly where you were before the rebase
```

`git status` during a rebase shows how far it got:

```
interactive rebase in progress; onto 16e6144
Last command done (1 command done):
   pick 2387100 Add retries
Next command to do (1 remaining command):
   pick fc8a61b Add docs
```

If the same conflict comes up on every rebase, turn on `rerere` (e09).

## 5. `--onto`: move a range of commits

`git rebase --onto NEWBASE OLDBASE BRANCH` replays the commits that are
on BRANCH but not on OLDBASE onto NEWBASE:

```
before:  A ← R                     main
           ↖
            X                      feature/a  (experiment, never merged)
              ↖
               B1 ← B2             feature/b

git rebase --onto main feature/a feature/b

after:   A ← R                     main
               ↖
                B1' ← B2'          feature/b  (no X)
```

Plain `git rebase main` on feature/b would take X along, since X is on
feature/b and not on main.

Other uses:

```bash
git rebase --onto HEAD~3 HEAD~2    # drop the commit HEAD~2, keep the two after it
git rebase --onto main old-base topic   # topic was based on a branch that got rebased
```

## 6. Keeping a branch up to date

```bash
git switch feature/x
git rebase main                 # replay feature/x on the newest main
git pull --rebase               # fetch, then rebase your local commits on the server's (e15)
git config --global pull.rebase true   # make that the default for git pull
```

For long-running branches, rebase often: small conflicts now rather than
a big one at the end.

## 7. Undo a rebase

The rebase moved the branch; the old commits are still there:

```bash
git reset --hard ORIG_HEAD      # right after the rebase
git reflog                      # find "rebase (start)" and the hash before it (e16)
git reset --hard feature/a@{1}  # where feature/a pointed before its last change
```

---

## Cheat sheet

| Task | Command |
|------|---------|
| replay current branch on main | `git rebase main` |
| ... for another branch | `git rebase main feature` |
| then fast-forward main | `git switch main && git merge --ff-only feature` |
| after resolving a conflict | `git add FILE && git rebase --continue` |
| drop the current commit | `git rebase --skip` |
| give up | `git rebase --abort` |
| move only some commits | `git rebase --onto NEW OLD BRANCH` |
| pull with rebase | `git pull --rebase` |
| undo the rebase | `git reset --hard ORIG_HEAD` |
| in a rebase: main's side / my side | `git checkout --ours F` / `--theirs F` |
