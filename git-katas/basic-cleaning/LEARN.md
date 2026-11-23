# Learn: Basic cleaning

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Tracked vs untracked:** a file is *tracked* if it is in the last commit or in the staging area. Everything else in the working directory is *untracked*. `git clean` only ever deletes untracked files; it never touches tracked files or history.
- **Clean is not undoable:** deleted untracked files were never stored in git, so there is no reflog or commit to bring them back. That is why git requires `-f` and why the dry run `-n` matters.
- **Directories need `-d`:** `obj/` is an untracked directory, so it only shows up in `git clean` output when you add `-d`.
- **Staging protects a file:** `src/mylib.c` is new work that has never been committed. Adding it with `git add` makes it tracked, so clean leaves it alone.
- **Ignored files:** normally generated files like `*.o` and editor backups `*~` belong in `.gitignore`. Ignored files are skipped by `git clean` unless you pass `-x`/`-X`.

## Commands

### `git clean -n`

Dry run: lists the **untracked files** that would be deleted, without deleting anything. Always run this first.

Variants: `--dry-run`

### `git clean -n -d`

Dry run that also includes **untracked directories** (like `obj/`). Without `-d`, git clean skips untracked directories entirely.

```bash
git clean -nd
```

### `git clean -f -d`

Actually deletes untracked files and directories. `-f` (force) is required by default (config `clean.requireForce`), as a safety catch. `-i` lets you choose interactively what to delete.

```bash
git clean -fd
git clean -i
```

### `git clean -x`

`-x` also deletes files matched by `.gitignore` (e.g. build output); `-X` deletes **only** ignored files. Not needed here since there is no `.gitignore`, but very common in practice.

```bash
git clean -fdx
git clean -fdX
```

### `git add <file>`

Puts the file in the staging area. A staged file is *tracked*, so `git clean` will not touch it, even though it has never been committed.

```bash
git add src/mylib.c
```

### `git status`

Shows untracked files; `git status` lists `obj/` as a directory, `-u` (`--untracked-files=all`) lists each file inside it.

```bash
git status -u
```

### `ls -R`

Shell command that lists a directory recursively, so you can see every file in `src/` and `obj/`.

## Real-world use

- `git clean -fdx` gives you a "fresh checkout" state before a release build or when a build is behaving strangely because of stale generated files.
- Always do `git clean -n` (or use `-i`) first. Anything you delete with clean is gone for good, including new files you forgot to `git add`.
- Add generated files (`*.o`, `obj/`, `*~`) to `.gitignore` so they don't clutter `git status`, and remember `git clean -x` will still remove them.
