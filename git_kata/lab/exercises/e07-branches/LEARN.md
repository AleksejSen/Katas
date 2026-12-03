# Learn: branches

A branch is a **name for a commit**, nothing more: a small file in
`.git/refs/heads/` containing a hash. Creating one is instant, and
deleting one deletes no commits by itself. This guide covers working with
branches and what "detached HEAD" means.

---

## 1. Branches and HEAD

```
* 2fb1c31 Check the user          ← feature/login, HEAD
* e8f8c19 Add login form
| * 7a381ac Try a new parser      ← spike
|/
* 4d226b8 Add README              ← main
* 0fb7f98 Turn off debug          ← bugfix
* 36fe2e3 Release 1.0
* f3c1f7a Initial commit
```

- Each branch points to one commit, its **tip**. The branch "contains"
  that commit and all its ancestors.
- `HEAD` says where you are. Normally it points to a branch
  (`HEAD → feature/login → 2fb1c31`).
- A new commit is made on top of HEAD, and **the branch HEAD points to
  moves forward** to it. Other branches stay where they are.

```bash
cat .git/HEAD                     # ref: refs/heads/feature/login
cat .git/refs/heads/main          # 4d226b8... (a full hash)
```

## 2. Listing branches

```
$ git branch -v
  bugfix        0fb7f98 Turn off debug
* feature/login 2fb1c31 Check the user
  main          4d226b8 Add README
  spike         7a381ac Try a new parser
```

```bash
git branch                        # local branches, * = current
git branch --show-current         # just the current one
git branch -v                     # with tip commit
git branch -a                     # also remote-tracking branches (e15)
git branch --merged main          # branches whose tip is already in main
git branch --no-merged main       # branches with work not in main
git branch --contains HASH        # branches that include a commit
git log --oneline --graph --all   # the picture
```

## 3. Creating and switching

```bash
git switch main                   # go to an existing branch
git switch -c feature/search      # create from HEAD and switch to it
git switch -c hotfix v1.0         # create from another commit and switch
git branch hotfix HASH            # create, but stay where you are
git switch -                      # back to the previous branch
```

`git checkout` is the older command that does both switching branches
and restoring files. `git checkout -b NAME` = `git switch -c NAME`.
You will see it in many tutorials; `switch` and `restore` split its two
jobs into clearer commands.

**Switching with uncommitted changes.** Git carries your uncommitted
changes over to the other branch if it can. If a changed file differs
between the two branches, git refuses:

```
error: Your local changes to the following files would be overwritten by checkout:
	app.py
Please commit your changes or stash them before you switch branches.
```

Commit, stash (e13) or restore the change first.

Branch names may contain `/` (`feature/login`, `fix/123-crash`), which
is a common way to group them. No spaces, no `..`, and not ending in `/`.

## 4. Comparing branches: `A..B`

```bash
git log --oneline main..feature/login    # on feature/login, not on main
git log --oneline feature/login..main    # on main, not on feature/login
git rev-list --count main..feature/login # how many: 2
git diff main...feature/login            # changes on feature/login since it forked
```

`A..B` in `log` means "reachable from B but not from A": what B has
that A does not. With three dots in `diff`, git compares B with the
point where the two branches split, which is what a pull request shows.

## 5. Renaming and deleting

```bash
git branch -m feature/login feature/auth   # rename
git branch -m new-name                     # rename the current branch
git branch -d bugfix                       # delete, only if merged
git branch -D spike                        # delete even if not merged
```

```
$ git branch -d spike
error: the branch 'spike' is not fully merged.
If you are sure you want to delete it, run 'git branch -D spike'
```

`-d` protects you from losing commits that exist only on that branch.
After a `-D`, the commits are still in the repository for a while; with
the hash (from your notes, the terminal or `git reflog`) you can make a
branch again: `git branch spike 7a381ac`.

You cannot delete the branch you are on. Switch away first.

## 6. Detached HEAD

When you check out a **commit** (or a tag) instead of a branch, HEAD
points directly to the commit:

```
$ git switch --detach 0fb7f98          # or: git checkout 0fb7f98
HEAD is now at 0fb7f98 Turn off debug
$ git status
HEAD detached at 0fb7f98
nothing to commit, working tree clean
```

This is normal and useful: look at an old version, run its tests,
build a release. You can even commit. But the new commits are on **no
branch**, so when you switch away, nothing points to them:

```
$ git switch main
Warning: you are leaving 1 commit behind, not connected to
any of your branches:

  9a7ba3a exp

If you want to keep it by creating a new branch, this may be a good time
to do so with:

 git branch <new-branch-name> 9a7ba3a
```

To keep work made in detached HEAD, give it a branch **before** you
leave, or right after with the hash git printed:

```bash
git switch -c experiment-1.0        # while still detached: branch here
git branch experiment-1.0 9a7ba3a   # after leaving, with the hash
```

Lost the hash? `git reflog` lists every commit HEAD was on (e16).

Common ways to end up detached: `git checkout HASH`, `git checkout v1.0`
(a tag), `git checkout origin/main` (a remote-tracking branch), and in
the middle of a rebase or bisect.

---

## Cheat sheet

| Task | Command |
|------|---------|
| list | `git branch -v`, `git branch -a` |
| current branch | `git branch --show-current` |
| create + switch | `git switch -c NAME [START]` |
| create only | `git branch NAME [START]` |
| switch | `git switch NAME`, `git switch -` |
| rename | `git branch -m OLD NEW` |
| delete merged / any | `git branch -d NAME` / `git branch -D NAME` |
| merged / not merged | `git branch --merged main` / `--no-merged main` |
| what B has that A lacks | `git log A..B` |
| look at an old commit | `git switch --detach HASH` |
| keep work from detached HEAD | `git switch -c NAME` |
| the picture | `git log --oneline --graph --all` |
