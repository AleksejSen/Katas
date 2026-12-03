# Learn: merge conflicts

A conflict happens when both branches changed the **same lines** (or one
deleted a file the other changed) since they split. Git cannot know
which version is right, so it stops, marks the spots and lets you
decide. Conflicts are normal and not dangerous: until you commit, you
can always `git merge --abort`.

The same markers and commands apply when a rebase, cherry-pick, revert
or `stash pop` stops with a conflict.

---

## 1. What git tells you

```
$ git merge feature/welcome
Auto-merging greeting.txt
CONFLICT (content): Merge conflict in greeting.txt
Automatic merge failed; fix conflicts and then commit the result.
```

Everything that merged cleanly is already staged. `git status` lists
the rest under **Unmerged paths**:

```
$ git status
On branch main
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Changes to be committed:
	modified:   api.py

Unmerged paths:
  (use "git add/rm <file>..." as appropriate to mark resolution)
	deleted by us:   old_api.py
```

| Status | Means |
|--------|-------|
| `both modified` | both sides changed the same lines |
| `both added` | both sides created a file with this name |
| `deleted by us` | your branch deleted it, theirs changed it |
| `deleted by them` | theirs deleted it, yours changed it |

`git diff --name-only --diff-filter=U` lists only the conflicted files.

## 2. Reading the markers

Git writes both versions into the file:

```
<<<<<<< HEAD
Hello, world!
=======
Hello world and welcome
>>>>>>> feature/welcome

This file greets visitors.
```

- `<<<<<<< HEAD` to `=======`: **ours**, the branch you are on.
- `=======` to `>>>>>>> feature/welcome`: **theirs**, the branch you
  are merging.
- Everything outside the markers merged without problems.

Often you can't decide without knowing what the line looked like
**before** both changes. Turn on the base section:

```bash
git config --global merge.conflictStyle zdiff3
```

```
<<<<<<< HEAD
Hello, world!
||||||| 0194030
Hello world
=======
Hello world and welcome
>>>>>>> feature/welcome
```

Now it is obvious: the original was `Hello world`; one side added
punctuation, the other added a welcome. The right result has both:
`Hello, world! And welcome.` (`diff3` is the older style; `zdiff3`
moves identical lines out of the block, which is easier to read.)

## 3. Resolving

1. Edit the file. Replace each whole block, markers included, with what
   the result should be. That may be ours, theirs, both, or something
   new.
2. Check that no markers are left: `grep -n '<<<<<<<\|>>>>>>>' FILE`,
   and test the code if it is code.
3. `git add FILE` marks it resolved.
4. When `git status` shows no unmerged paths: `git commit` (the message
   is prepared, `Merge branch '...'`) or `git merge --continue`.

```bash
git diff                   # during a conflict: shows the conflict regions
git add greeting.txt       # resolved
git commit --no-edit       # finish with the prepared message
```

**Real code** needs thought, not just picking lines. If one side added a
`key=` argument and the other a `reverse=` argument to the same
function, the correct result often matches neither side: you write
the version that has both, then run the tests.

## 4. Taking a whole side: ours and theirs

For files you don't want to merge line by line (generated lock files,
binaries), pick one side completely:

```bash
git checkout --theirs deps.lock      # the version from the branch being merged
git checkout --ours settings.ini     # the version from your branch
git add deps.lock settings.ini
```

`git restore --theirs FILE` / `--ours` do the same in newer git.

To resolve **every** conflict in favour of one side at the start:

```bash
git merge -X theirs feature/deps     # conflicting hunks: take theirs (clean ones merge normally)
git merge -X ours feature/deps       # conflicting hunks: take ours
```

Watch out: in a **rebase**, ours and theirs swap. During a rebase you
are replaying your commits onto the other branch, so *ours* is the
branch you rebase onto and *theirs* is your own commit (e10).

## 5. Deleted versus modified

```
CONFLICT (modify/delete): old_api.py deleted in HEAD and modified in feature/fix.
Version feature/fix of old_api.py left in tree.
```

Decide whether the file should exist:

```bash
git rm old_api.py          # keep it deleted
git add old_api.py         # keep it, with their changes
```

## 6. The three versions behind a conflict

During a conflict, the index holds all three versions of the file,
numbered as **stages**:

```
$ git ls-files -u
100644 39ebc974785311918e105d314f04f480abcd6216 1	greeting.txt
100644 5329396f755a7b56dfe414818941e87772afec41 2	greeting.txt
100644 a7c955ccdbd2e8054c9bb0027eb23832b55d6073 3	greeting.txt
```

| Stage | Version | Show it |
|-------|---------|---------|
| 1 | base (before both) | `git show :1:greeting.txt` |
| 2 | ours | `git show :2:greeting.txt` |
| 3 | theirs | `git show :3:greeting.txt` |

`git add` replaces the three stages with your one resolved version.

## 7. Merge tools

`git mergetool` opens each conflicted file in a visual tool, usually
with four panes: base, ours, theirs and the result.

```bash
git config --global merge.tool vimdiff      # or nvimdiff, meld, kdiff3, vscode
git config --global mergetool.keepBackup false   # no *.orig files left behind
git mergetool
```

In vimdiff: `]c` / `[c` jump to the next / previous conflict;
`:diffget LOCAL`, `:diffget BASE` or `:diffget REMOTE` takes that
side's version of the current block; `:wqa` saves and quits all
windows.

## 8. Fewer conflicts

- Merge (or rebase) the main branch into long-running branches often:
  small conflicts now instead of a huge one later.
- Keep commits focused; don't reformat whole files in the same commit
  as a fix.
- `git config --global rerere.enabled true` makes git **re**use
  **re**corded **re**solutions: once you have resolved a conflict, the
  same conflict later (for example on a repeated rebase) is resolved
  for you.

---

## Cheat sheet

| Task | Command |
|------|---------|
| show the base too | `git config --global merge.conflictStyle zdiff3` |
| which files conflict? | `git status`, `git diff --name-only --diff-filter=U` |
| mark resolved | `git add FILE` (or `git rm FILE`) |
| finish | `git commit --no-edit` or `git merge --continue` |
| give up | `git merge --abort` |
| take one side for a file | `git checkout --ours FILE` / `--theirs FILE` |
| prefer one side everywhere | `git merge -X ours BRANCH` / `-X theirs` |
| the three versions | `git show :1:F`, `:2:F`, `:3:F` |
| visual tool | `git mergetool` |
| remember resolutions | `git config --global rerere.enabled true` |
