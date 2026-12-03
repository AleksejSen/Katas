# Learn: remotes

A **remote** is another copy of the repository that you exchange commits
with: usually a server such as GitHub or GitLab, but any repository
works, even a folder on the same disk. Git is distributed: your clone
has the complete history, and you only talk to the remote when you
fetch, pull or push.

---

## 1. Cloning

```
$ git clone server.git mine
Cloning into 'mine'...
done.
```

```bash
git clone https://github.com/user/project.git       # HTTPS
git clone git@github.com:user/project.git            # SSH (needs your key, e22)
git clone /path/to/server.git mine                    # a local path
git clone --depth 1 URL                               # only the latest snapshot (shallow)
```

A clone gets every commit and creates:

- a remote called `origin` pointing to where you cloned from,
- a **remote-tracking branch** `origin/NAME` for every branch on the
  server,
- one local branch (the server's default, usually `main`) that
  **tracks** `origin/main`.

```
$ git remote -v
origin	/home/student/practice/e15/server.git (fetch)
origin	/home/student/practice/e15/server.git (push)
$ git branch -r
  origin/HEAD -> origin/main
  origin/develop
  origin/main
  origin/old-branch
```

A **bare** repository (`server.git`) has no working directory, only
what is normally inside `.git/`. Servers use bare repositories because
nobody works in them directly. `git init --bare` makes one.

## 2. Remote-tracking branches

`origin/main` is your clone's **memory of where main was on the server
the last time you talked to it**. It changes only on fetch, pull and
push, never on its own. You don't commit on it; you compare with it and
merge from it.

```
             your clone                          the server
 main         → your latest commit              main → ...
 origin/main  → main on the server, as of your last fetch
```

## 3. Tracking (upstream) branches

A local branch can track a remote-tracking branch. Then `git status`
compares them, and plain `git pull` / `git push` know where to go:

```
$ git branch -vv
  develop a4ffa2b [origin/develop] Start next version
* main    113be2b [origin/main: ahead 1, behind 1] A
```

```bash
git switch develop                       # origin/develop exists: create + track automatically
git switch -c feat --track origin/feat   # the long form
git push -u origin feature/mine          # push a new branch and track it (-u = --set-upstream)
git branch -u origin/main                # set tracking for the current branch
git rev-parse --abbrev-ref @{upstream}   # which branch am I tracking?
```

**Ahead 1** means you have 1 commit the server doesn't; **behind 1**
means the server has 1 you don't. Remember that "behind" is only as
fresh as your last fetch.

## 4. Fetch, then decide

```bash
git fetch                    # get new commits from origin, update origin/*
git fetch --all              # from every remote
git fetch --prune            # also forget origin/X for branches deleted on the server
```

```
$ git fetch
From /home/student/practice/e15/server
   ca1a35e..d3043a6  main       -> origin/main
```

Fetch **never** changes your branches or your files. It is always safe.
Then look at what came in:

```bash
git log --oneline main..origin/main      # commits on the server I don't have
git log --oneline origin/main..main      # commits I have that the server doesn't
git diff main origin/main                # what would change
```

and integrate: `git merge origin/main` or `git rebase origin/main`.

## 5. Pull = fetch + integrate

`git pull` runs `git fetch` and then merges (or rebases) the tracked
branch into yours. If both sides have new commits, git needs to know
which you want:

```
$ git pull
hint: You have divergent branches and need to specify how to reconcile them.
hint: You can do so by running one of the following commands sometime before
hint: your next pull:
hint:
hint:   git config pull.rebase false  # merge
hint:   git config pull.rebase true   # rebase
hint:   git config pull.ff only       # fast-forward only
```

| Command | Result when both sides moved |
|---------|------------------------------|
| `git pull --rebase` | your local commits are replayed on top of the server's: a straight line |
| `git pull --no-rebase` | a merge commit "Merge branch 'main' of ..." |
| `git pull --ff-only` | refuses; you decide what to do |

For everyday work on a shared branch, `git pull --rebase` keeps history
tidy (your commits aren't pushed yet, so rebasing them is fine). Set it
once with `git config --global pull.rebase true`.

## 6. Push

```bash
git push                             # the current branch to its upstream
git push origin main                 # explicitly
git push -u origin feature/mine      # a new branch, and track it
git push origin --delete old-branch  # delete a branch on the server
git push origin v1.0                 # a tag (tags are not pushed by default, e14)
```

The server accepts a push only if it is a **fast-forward**: your branch
must contain everything the server's branch has. If someone pushed
first:

```
$ git push
To /home/student/practice/e15/server.git
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '/home/student/practice/e15/server.git'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally. This is usually caused by another repository pushing to
hint: the same ref. If you want to integrate the remote changes, use
hint: 'git pull' before pushing again.
```

The fix is always: integrate first (`git pull --rebase`), then push.

## 7. Force pushing

After you rewrite commits that are already on the server (amend,
rebase), a normal push is rejected because the old commits would be
lost. Overwrite the server's branch only if it is **your own** branch:

```bash
git push --force-with-lease      # overwrite, but only if the server still has what I last fetched
git push --force                 # overwrite no matter what (dangerous)
```

`--force-with-lease` refuses if someone else pushed to the branch since
your last fetch, so you can't silently destroy their work. Never force
push `main` or other shared branches.

## 8. Several remotes

```bash
git remote add upstream https://github.com/original/project.git
git fetch upstream
git rebase upstream/main             # bring your fork up to date with the original
git remote rename upstream orig
git remote remove orig
git remote set-url origin NEWURL     # the server moved
git remote show origin               # branches, tracking, what is stale
```

The usual names: `origin` for your copy (your fork), `upstream` for the
project you forked from.

---

## Cheat sheet

| Task | Command |
|------|---------|
| copy a repository | `git clone URL [DIR]` |
| list remotes | `git remote -v` |
| remote-tracking branches | `git branch -r`, all: `git branch -a` |
| tracking and ahead/behind | `git branch -vv`, `git status` |
| download, change nothing | `git fetch` (`--prune` to drop deleted branches) |
| what's new on the server | `git log main..origin/main` |
| download and integrate | `git pull --rebase` (or `--no-rebase`, `--ff-only`) |
| upload | `git push` |
| new branch, with tracking | `git push -u origin BRANCH` |
| track a server branch | `git switch BRANCH` |
| delete on the server | `git push origin --delete BRANCH` |
| overwrite your own branch | `git push --force-with-lease` |
| add a remote | `git remote add NAME URL` |
