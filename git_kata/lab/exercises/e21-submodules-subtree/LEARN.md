# Learn: submodules and subtree

Sometimes a project needs code from another repository: a shared
library, a theme, documentation. Git offers two ways to include it:

- **Submodule**: your repository stores a *pointer* (the other
  repository's URL and one commit hash). The files stay in their own
  repository, checked out inside yours.
- **Subtree**: the other repository's files are *copied* into a folder
  of yours, and their history is merged into yours. Afterwards they are
  ordinary files.

---

## 1. Adding a submodule

```bash
git submodule add https://example.com/lib.git vendor/lib
git commit -m "Add lib as submodule"
```

This clones the library into `vendor/lib` and stages two things:

```
$ cat .gitmodules
[submodule "vendor/lib"]
	path = vendor/lib
	url = /home/student/practice/e21/lib.git
```

and `vendor/lib` itself, which in your repository is not a folder of
files but a **gitlink**: one commit hash, mode `160000`.

```
$ git ls-tree HEAD vendor
160000 commit f58ee7891c745d52bca22e41b622f86a9ffd1045	vendor/lib
```

So your project records **exactly which commit** of the library it
uses. That is the point: the library can move on without changing your
build.

## 2. Changing the submodule's version

Inside `vendor/lib` you are in a normal repository. Check out the
version you want, then record it in the outer project:

```bash
git -C vendor/lib fetch
git -C vendor/lib checkout v1.1
git status                     # modified:   vendor/lib (new commits)
git add vendor/lib
git commit -m "Update lib to v1.1"
```

```
$ git diff vendor/lib
diff --git a/vendor/lib b/vendor/lib
index f58ee78..5e6b969 160000
--- a/vendor/lib
+++ b/vendor/lib
@@ -1 +1 @@
-Subproject commit f58ee7891c745d52bca22e41b622f86a9ffd1045
+Subproject commit 5e6b969f18efe76ad732d73c2469ae38f58dea67
```

`git submodule update --remote` moves submodules to the newest commit
of their tracked branch instead of choosing yourself.

```
$ git submodule status
 f58ee7891c745d52bca22e41b622f86a9ffd1045 vendor/lib (v1.1)
```

The first character says: ` ` checked out at the recorded commit, `+`
checked out at a different commit, `-` not initialised (empty folder).

## 3. Cloning a project with submodules

A plain clone leaves submodule folders **empty**:

```
$ git clone team-app.git t
$ git -C t submodule status
-f58ee7891c745d52bca22e41b622f86a9ffd1045 vendor/lib
```

```bash
git clone --recurse-submodules URL           # clone and fill in all submodules
git submodule update --init --recursive      # after a plain clone
git pull --recurse-submodules                # pull and update submodules
git config --global submodule.recurse true   # make checkout/pull/switch recurse by default
```

After `git pull` in the outer project, the recorded commit may have
changed while the folder still has the old one. `git submodule update`
checks out what is recorded.

## 4. Submodule pitfalls

- The submodule is checked out in **detached HEAD** (e07) at the
  recorded commit. Commits you make there are on no branch; switch to a
  branch inside the submodule before you work on it.
- You must **push the submodule first**, then the outer project.
  Otherwise others get a pointer to a commit that doesn't exist on the
  server. `git push --recurse-submodules=check` refuses in that case.
- Everybody must remember `--recurse-submodules` or `submodule update`.
  Forgetting it is the most common submodule problem.

Removing a submodule:

```bash
git rm vendor/lib            # removes the gitlink and its .gitmodules entry
rm -rf .git/modules/vendor/lib
git commit -m "Remove lib"
```

## 5. Subtree

`git subtree` copies another repository into a folder and records it in
your history. Nobody who clones needs to know: the files are simply
there.

```bash
git subtree add  --prefix=docs https://example.com/docs.git main --squash
git subtree pull --prefix=docs https://example.com/docs.git main --squash
git subtree push --prefix=docs https://example.com/docs.git main    # send local changes back
```

With `--squash`, the other repository's history becomes a single
commit each time, which is merged in:

```
*   8a20935 Merge commit '1801f5a0...'
|\
| * 1801f5a Squashed 'docs/' changes from 0571a05..4bc5bae
* | 9e50c16 Merge commit 'e69938b2...' as 'docs'
|\|
| * e69938b Squashed 'docs/' content from commit 0571a05
* a65b87b Update lib to v1.1
```

Without `--squash`, all of the other repository's commits become part
of yours.

## 6. Which one?

| | Submodule | Subtree |
|--|-----------|---------|
| your repository stores | URL + one commit hash | the files themselves |
| cloning | needs `--recurse-submodules` | nothing special |
| exact version pinned | yes, explicit | yes, by what you pulled |
| changing the included code | commit and push in the submodule, then update the pointer | edit normally; `subtree push` to send it back |
| repository size | small | grows with the included code |
| tools understand it | most do | it's just files, everybody does |

Rules of thumb: a submodule for a large dependency that changes
independently and that you rarely edit; a subtree for smaller things you
want to "vendor" and maybe patch. Often a package manager (pip, npm,
cargo) is better than both.

---

## Cheat sheet

| Task | Command |
|------|---------|
| add a submodule | `git submodule add URL PATH` |
| state | `git submodule status` |
| pin a version | `git -C PATH checkout TAG && git add PATH && git commit` |
| newest of tracked branch | `git submodule update --remote` |
| clone with submodules | `git clone --recurse-submodules URL` |
| fill in after a clone/pull | `git submodule update --init --recursive` |
| recurse by default | `git config --global submodule.recurse true` |
| add a subtree | `git subtree add --prefix=DIR URL REF --squash` |
| update a subtree | `git subtree pull --prefix=DIR URL REF --squash` |
| send changes back | `git subtree push --prefix=DIR URL REF` |
