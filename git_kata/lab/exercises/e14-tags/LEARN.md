# Learn: tags

A tag is a name for a commit, like a branch, but it **does not move**.
New commits never change where a tag points. That makes tags the way to
mark releases: `v1.0` means the same commit forever.

---

## 1. Two kinds of tags

| | Lightweight | Annotated |
|--|-------------|-----------|
| create | `git tag NAME` | `git tag -a NAME -m "msg"` |
| what it is | just a ref to a commit (like a branch that never moves) | a **tag object** with tagger, date and message, pointing to the commit |
| `git cat-file -t` | `commit` | `tag` |
| used by `git describe` | no (only with `--tags`) | yes |
| use for | private bookmarks | releases |

```
$ git show v1.0
tag v1.0
Tagger: Kata Student <student@git-lab>
Date:   Thu Dec 3 09:52:14 2026 +0000

Version 1.0

commit dcb636893cec931a803bc09a5756661a826c314f
Author: Ada Lovelace <ada@example.com>
Date:   Fri Mar 1 13:00:00 2024 +0000

    Release prep 1.0
```

An annotated tag can also be signed (`git tag -s`, exercise e22).

## 2. Creating, listing, deleting

```bash
git tag -a v1.0 -m "Version 1.0"           # on HEAD
git tag -a v1.0 -m "Version 1.0" dcb6368   # on another commit
git tag -a v1.0                            # write the message in the editor
git tag latest                             # lightweight

git tag                                    # list (sorted by name)
git tag -l 'v1.*'                          # matching a pattern (quote it)
git tag -n                                 # with the first line of the message
git tag --sort=-v:refname                  # newest version first (1.10 after 1.9)
git tag --contains HASH                    # which releases include this commit?

git tag -d v1.0-rc1                        # delete (locally)
git tag -f v0.9 HASH                       # move: replace the tag
```

```
$ git tag -n
latest          Add feature C
v0.9            Add feature A
v1.0            Version 1.0
v1.1            Version 1.1
```

For a lightweight tag `-n` shows the commit's subject; for an annotated
one, the tag's message.

## 3. Using tags

Wherever git wants a commit, a tag works:

```bash
git log --oneline v1.0..v1.1        # what changed between two releases
git diff v1.0 v1.1 --stat
git show v1.0:version.txt           # a file as released
git switch --detach v1.0            # look at the release (detached HEAD, e07)
git switch -c hotfix-1.0 v1.0       # start a branch from it
git archive -o app-1.0.tar.gz v1.0  # the files of a release as an archive
```

`git describe` names a commit relative to the nearest annotated tag:

```
$ git describe main
v1.1-1-ga47217b
```

`v1.1`, then 1 commit after it, then `g` + the short hash. On the
tagged commit itself it prints just `v1.1`. Build scripts use it as a
version number. `git describe --tags` also considers lightweight tags,
which is why `latest` would win there.

## 4. Sharing tags

`git push` does **not** push tags. Push them explicitly:

```bash
git push origin v1.0 v1.1           # these tags
git push origin --tags              # all tags (including private lightweight ones!)
git push --follow-tags              # with the commits: annotated tags that point into them
git config --global push.followTags true    # make that the default
git ls-remote --tags origin         # what the server has
```

```
$ git ls-remote --tags origin
65ff7a7c31c815ce8bfe1203c9320bc4c0d67c55	refs/tags/v1.0
dcb636893cec931a803bc09a5756661a826c314f	refs/tags/v1.0^{}
```

The first line is the tag object; `^{}` ("peeled") is the commit it
points to.

`git fetch` brings tags that point into the history it fetches.
`git fetch --tags` fetches all.

## 5. Don't move published tags

Moving or deleting a tag that others have fetched causes confusion:
their `v1.0` still points to the old commit, and `git fetch` does not
overwrite an existing tag. If a release was wrong, tag a new one
(`v1.0.1`). If you really must:

```bash
git tag -f v1.0 NEWHASH
git push --force origin v1.0              # replace on the server
git push origin --delete v1.0             # or delete it there (also: git push origin :refs/tags/v1.0)
```

and tell everybody to run `git fetch --tags --force`.

## 6. Naming

- `v` + semantic version is the common convention: `v1.0.0`, `v2.3.1`
  (major.minor.patch).
- Tag and branch names share a namespace in commands: don't create a
  tag `main` or a branch `v1.0`. If it happens, `refs/tags/v1.0` and
  `refs/heads/v1.0` are unambiguous.

---

## Cheat sheet

| Task | Command |
|------|---------|
| release tag | `git tag -a v1.0 -m "Version 1.0" [COMMIT]` |
| bookmark | `git tag NAME [COMMIT]` |
| list | `git tag`, `git tag -l 'v1.*'`, `git tag -n` |
| show | `git show v1.0` |
| delete / move | `git tag -d NAME` / `git tag -f NAME COMMIT` |
| changes between releases | `git log v1.0..v1.1` |
| version string | `git describe` |
| push some / all | `git push origin v1.0` / `git push origin --tags` |
| delete on server | `git push origin --delete v1.0` |
| releases containing a fix | `git tag --contains HASH` |
