# Learn: fixing commits

A commit can never change. Its hash is computed from everything in it:
the files, the message, the author, the date, the parent. "Changing" a
commit really means making a **new** commit and moving the branch to it.
That is fine for commits only you have. For pushed commits, read the
warning in section 5.

---

## 1. `git commit --amend`

`--amend` replaces the last commit with a new one, made from the current
index and the old commit's message (unless you give a new one):

```bash
git commit --amend -m "Add search"     # new message
git commit --amend                      # edit the message in your editor
git add test_search.py
git commit --amend --no-edit            # add a forgotten file, keep the message
```

```
$ git commit --amend -m "Add search"
[main 14e24e0] Add search
 Author: Ada Lovelace <ada@example.com>
 Date: Fri Mar 1 11:00:00 2024 +0000
 1 file changed, 2 insertions(+)
 create mode 100644 search.py
```

Before and after:

```
A ← B          main → B   (Add sarch)
A ← B'         main → B'  (Add search, new hash)
```

B still exists for a while (the reflog knows it, e16) but no branch
points to it.

Amend keeps the original **author and author date**. The committer and
committer date become you and now.

`git commit --amend` with nothing staged and no new message just opens
the editor with the old message: a quick way to fix a typo.

## 2. Changing the author

```bash
git commit --amend --reset-author --no-edit            # author = your config, date = now
git commit --amend --author="Grace Hopper <grace@example.com>" --no-edit
```

`--author` takes `"Name <email>"`. `--reset-author` uses your
`user.name` and `user.email`, so fix those first (e00) if they were the
problem.

To set the identity for **one** command without touching any config:

```bash
git -c user.name="Grace Hopper" -c user.email=grace@example.com commit -m "..."
```

## 3. Changing older commits

Amend only reaches the last commit. For older ones, replay the commits
and amend each one on the way. `git rebase --exec` runs a command after
every replayed commit:

```bash
git rebase HEAD~3 --exec 'git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"'
git rebase -i HEAD~3 --exec '...'   # the same, but you see and can edit the plan
```

With `-i`, the editor shows the plan:

```text
pick 1a2b3c4 Add a
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
pick 5d6e7f8 Add b
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
pick 9a8b7c6 Add c
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
```

`HEAD~3` is the commit **before** the first one to change; it stays as
it is. Every commit after it gets a new hash. Interactive rebase is
exercise e11.

For a whole repository (every commit by a wrong email, on all branches),
the tool is `git filter-repo --mailmap` (a separate program; challenge 06
uses it).

## 4. `.mailmap`: fix names without rewriting

When history is already shared, don't rewrite it. A `.mailmap` file at
the top of the repository tells git how to **show** names:

```
# Proper Name <proper email>  [Commit Name] <commit email>
Ada Lovelace <ada@example.com>
Ada Lovelace <ada@example.com> <ada@old-laptop.example>
Grace Hopper <grace@example.com> grace <grace@laptop.local>
```

| Line | Means |
|------|-------|
| `Proper <e>` | commits with email e: show the name Proper |
| `Proper <e> <old>` | commits with email old: show Proper <e> |
| `Proper <e> Old <old>` | only commits by exactly "Old <old>" |

```
$ git shortlog -sne          # before
     1	A. Lovelace <ada@example.com>
     1	Ada Lovelace <ada@example.com>
     1	Linus Torvalds <linus@example.com>
     1	ada <ada@old-laptop.example>
$ git shortlog -sne          # after
     3	Ada Lovelace <ada@example.com>
     1	Linus Torvalds <linus@example.com>
```

`shortlog`, `blame` and `log --format=%aN`/`%aE` (capital N/E) use the
mailmap. Commit the file so everybody sees the same names.

## 5. Rewriting shared history

Amend and rebase make new commits. If you already pushed the old ones:

- `git push` is rejected, because your branch no longer contains what is
  on the server. Pushing anyway needs `git push --force-with-lease`
  (e15).
- Everybody who pulled the old commits now has a diverged history and
  must fix their clone.

So the rule: **rewrite only what you have not pushed** (or what only you
use, like your own feature branch). For shared history: `git revert`
(e05) for content, `.mailmap` for names.

---

## Cheat sheet

| Task | Command |
|------|---------|
| fix the last message | `git commit --amend -m "msg"` |
| add a forgotten file | `git add F && git commit --amend --no-edit` |
| last commit's author = me | `git commit --amend --reset-author --no-edit` |
| last commit's author = someone | `git commit --amend --author="N <e>" --no-edit` |
| author of the last N commits | `git rebase HEAD~N --exec 'git commit --amend --no-edit --author="N <e>"'` |
| one-off identity | `git -c user.name=N -c user.email=E commit ...` |
| fix names in shared history | `.mailmap`, then `git shortlog -sne` |
| show mapped name in log | `git log --format='%aN <%aE>'` |
