# Learn: stash

`git stash` takes your uncommitted changes, saves them on a stack, and
resets your files to the last commit. You can switch branches, pull, or
fix something else, and bring the changes back later, on the same branch
or another one.

---

## 1. Stash and get it back

```
$ git stash push -u -m "half-done login"
Saved working directory and index state On feature/login: half-done login
$ git status
On branch feature/login
nothing to commit, working tree clean
```

```bash
git switch main          # do something else
...
git switch feature/login
git stash pop            # apply the newest stash and remove it from the stack
```

```
$ git stash pop
...
	modified:   app.py
	modified:   config.ini

Untracked files:
	notes.txt

Dropped refs/stash@{0} (6f2fb6780c341d89a5be76002ae29f259a2284b6)
```

Plain `git stash` is the same as `git stash push`.

## 2. What gets stashed

| Changes | `git stash` | `-u` | `-a` |
|---------|-------------|------|------|
| tracked files, staged or not | yes | yes | yes |
| untracked files | no | yes | yes |
| ignored files | no | no | yes |

Without `-u`, new files stay in your working directory and travel with
you to the other branch. Usually you want `-u`.

**Staged versus unstaged.** The stash remembers both. But `pop` and
`apply` put everything back **unstaged** unless you add `--index`:

```bash
git stash pop --index    # config.ini comes back staged, as it was
```

Other ways to stash only part:

```bash
git stash push b.py              # only these paths (or: -- b.py)
git stash push -p                # choose hunks, like add -p
git stash push --staged          # only what is staged
git stash push --keep-index      # stash everything, but leave the staged part in place too
```

## 3. The stash stack

Each stash gets a name `stash@{N}`; 0 is the newest. Pushing renumbers
the older ones.

```
$ git stash list
stash@{0}: On main: bigger font
stash@{1}: On main: experiment colors
stash@{2}: On main: old junk
```

Always use `-m "message"`, or a stash is named after the commit
it was made on (`WIP on main: 1a2b3c4 ...`), which tells you nothing a
week later.

```bash
git stash show stash@{1}             # which files changed
git stash show -p stash@{1}          # the diff
git stash show -p -u stash@{0}       # ... including untracked files
git stash apply stash@{1}            # apply, keep it in the list
git stash pop stash@{1}              # apply and drop
git stash drop stash@{2}             # delete one
git stash clear                      # delete all (careful)
```

After `drop`, older stashes move up a number. Check `git stash list`
again before the next drop.

## 4. When applying conflicts

If the files changed since you stashed, `pop` can conflict:

```
$ git stash pop
Auto-merging greet.py
CONFLICT (content): Merge conflict in greet.py
```

Resolve it like any conflict (e09), then `git add` the file. A `pop`
that conflicted does **not** drop the stash; once you are done,
`git stash drop` it yourself.

Or avoid the conflict: create a branch at the commit the stash was made
from, and apply it there, where it fits exactly:

```bash
git stash branch fix-from-stash stash@{0}   # create, switch, apply, drop
```

## 5. Under the hood

A stash is a commit (actually two or three: the working directory, the
index, and the untracked files) that is on no branch. `refs/stash`
points to the newest, and its reflog is the list. So you can use it
wherever git expects a commit:

```bash
git diff stash@{0} main               # compare with a branch
git checkout stash@{0} -- app.py      # take one file out of a stash
git log -g stash --oneline            # the stack as a log
```

A dropped stash can be found again for a while (until garbage
collection) with `git fsck --unreachable | grep commit`, but don't rely
on it.

## 6. Stash or commit?

A stash is meant to be short-lived. For work you leave for longer than
a few minutes, a commit is safer and easier to find:

```bash
git commit -am "WIP: login"          # on your feature branch
...
git reset HEAD~1                     # later: undo the commit, keep the changes (e05)
```

`git worktree add ../hotfix main` is another way: a second working
directory on another branch, so you don't have to put anything aside.

---

## Cheat sheet

| Task | Command |
|------|---------|
| stash everything, with new files | `git stash push -u -m "msg"` |
| stash some files | `git stash push PATH...` |
| list | `git stash list` |
| look inside | `git stash show -p stash@{N}` |
| restore and remove | `git stash pop` (`--index` to restore staging) |
| restore, keep it | `git stash apply stash@{N}` |
| delete | `git stash drop stash@{N}` |
| turn into a branch | `git stash branch NAME stash@{N}` |
| one file from a stash | `git checkout stash@{N} -- FILE` |
