# Learn: hooks

A hook is a script that git runs at a certain moment: before a commit,
after a checkout, before a push. If a "pre" hook exits with a non-zero
status, git stops the action. Hooks automate checks that people forget:
linting, tests, commit message rules, no secrets, no debug prints.

---

## 1. Where hooks live

By default in `.git/hooks/`, named after the event, with no extension:

```
.git/hooks/pre-commit
.git/hooks/commit-msg
.git/hooks/pre-push
```

Every new repository comes with examples (`pre-commit.sample` and so
on); remove `.sample` to activate one. A hook must be **executable**
(`chmod +x`) and can be written in any language (the `#!` line decides).

`.git/hooks/` is not part of the repository, so hooks there are never
shared. To share them, commit them to a normal folder and point git at
it:

```bash
mkdir .githooks
git config core.hooksPath .githooks      # every clone has to run this once
```

Many projects add that `git config` line to their setup instructions or
a `make setup` target. Hook frameworks (pre-commit.com, husky, lefthook)
do the same thing with more convenience.

## 2. The common client-side hooks

| Hook | Runs | Arguments / input | Non-zero exit |
|------|------|-------------------|---------------|
| `pre-commit` | before the message is asked for | none | aborts the commit |
| `prepare-commit-msg` | before the editor opens | `$1` = message file | aborts |
| `commit-msg` | after the message is written | `$1` = message file | aborts the commit |
| `post-commit` | after the commit | none | (ignored) |
| `pre-rebase` | before a rebase | upstream, branch | aborts the rebase |
| `post-checkout` | after checkout/switch | old HEAD, new HEAD, flag | (ignored) |
| `post-merge` | after a merge | squash flag | (ignored) |
| `pre-push` | before anything is sent | `$1` remote name, `$2` URL; refs on stdin | aborts the push |

Hooks run in the top folder of the repository, with `GIT_DIR` set.

## 3. pre-commit: check what is staged

The hook must look at the **staged** content, not the files on disk:
you might have staged a fixed version and still have DEBUG in your
working copy, or the other way round.

```sh
#!/bin/sh
for f in $(git diff --cached --name-only --diff-filter=ACM -- '*.py'); do
    if git show ":$f" | grep -q DEBUG; then
        echo "pre-commit: $f contains DEBUG" >&2
        exit 1
    fi
done
```

- `git diff --cached --name-only`: the staged files. `--diff-filter=ACM`
  keeps Added, Copied, Modified (no deleted files).
- `git show ":$f"`: the staged version of a file (`:path` = the index).
- Messages go to stderr. The user sees them, then git aborts.

## 4. commit-msg: enforce a message format

```sh
#!/bin/sh
if ! head -n1 "$1" | grep -qE '^(feat|fix|docs|chore): .+'; then
    echo "commit-msg: start the subject with feat:, fix:, docs: or chore:" >&2
    exit 1
fi
```

The hook may also **change** the file `$1`, for example to append a
ticket number taken from the branch name.

## 5. pre-push: check what is about to be sent

Git writes one line per ref to the hook's stdin:

```
<local ref> <local sha> <remote ref> <remote sha>
refs/heads/main 67a1f2c... refs/heads/main 3d4e5f6...
```

The commits being pushed are `remote_sha..local_sha`. Two special cases
use 40 zeros: a **new** branch (remote sha is zero) and a **deleted**
branch (local sha is zero).

```sh
#!/bin/sh
zero=0000000000000000000000000000000000000000
while read -r local_ref local_sha remote_ref remote_sha; do
    [ "$local_sha" = "$zero" ] && continue
    if [ "$remote_sha" = "$zero" ]; then range=$local_sha; else range=$remote_sha..$local_sha; fi
    if git log --format=%s "$range" | grep -q WIP; then
        echo "pre-push: refusing to push WIP commits" >&2
        exit 1
    fi
done
```

A pre-push hook is a good place for the full test suite: slow enough
to annoy on every commit, but it must pass before code leaves your
machine.

## 6. Skipping hooks

```bash
git commit --no-verify     # skips pre-commit and commit-msg (also -n)
git push --no-verify       # skips pre-push
```

So client-side hooks are a **help**, not a guarantee: anyone can skip
them, or never install them. Rules that must hold go on the server.

## 7. Server-side hooks

On the server (a bare repository) these run when someone pushes:

| Hook | Runs | Can refuse? |
|------|------|-------------|
| `pre-receive` | once, before any ref is updated | yes, the whole push |
| `update` | once per ref | yes, that ref |
| `post-receive` | after the push | no (used for deploys, notifications) |

Hosting sites don't let you install hooks on their servers; they offer
the same with **branch protection** rules and **CI** checks that must
pass before a merge.

## 8. Testing a hook

Run it by hand, or make a commit that should fail:

```bash
sh .githooks/pre-commit; echo "exit: $?"
echo 'print("DEBUG")' > t.py && git add t.py && git commit -m "feat: t"
git commit --allow-empty -m "bad message"     # test commit-msg without changing files
GIT_TRACE=1 git commit ...                    # see which hooks git runs
```

---

## Cheat sheet

| Task | Command / file |
|------|----------------|
| share hooks in the repo | `git config core.hooksPath .githooks` |
| make a hook active | executable file named after the hook |
| staged files | `git diff --cached --name-only --diff-filter=ACM` |
| staged content | `git show :PATH` |
| message file in commit-msg | `$1` |
| refs in pre-push | stdin: `local_ref local_sha remote_ref remote_sha` |
| skip client hooks | `--no-verify` |
| server-side check | `pre-receive` (or branch protection + CI) |
| examples | `.git/hooks/*.sample`, `git help githooks` |
