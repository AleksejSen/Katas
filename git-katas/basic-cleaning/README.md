# Git Kata: Basic cleaning

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task
You are working on a project that involves generated files.  Say you are compiling C files into object files. Before checking out a new branch you want to start clean

1. Explore the directory with `ls -R`. There is a lot going on.  Code files, temp files, object files,..  Let's clean up!
2. Just to be safe, do a dry run and execute the clean command with the ` -n` option
3. Oh noes!  there's a `.c` file that would have been deleted!
4. Add `src/mylib.c` to the staging area. don't commit it.
5. Run the clean command with the ` -n` option. Notice that mylib.c will not be deleted. Also notice that the files in the obj directory are not listed
6. Run the clean command with the ` -n -d ` option.
7. Looks good! clean the repo ` -f -d `

## Useful commands
- `git clean -n`
- `git add`
- `git clean -n -d`
- `git clean -f -d`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git clean -n` | `--dry-run` | Dry run: lists the **untracked files** that would be deleted, without deleting anything. Always run this first. |
| `git clean -n -d` | `git clean -nd` | Dry run that also includes **untracked directories** (like `obj/`). Without `-d`, git clean skips untracked directories entirely. |
| `git clean -f -d` | `git clean -fd`, `git clean -i` | Actually deletes untracked files and directories. `-f` (force) is required by default (config `clean.requireForce`), as a safety catch. `-i` lets you choose interactively what to delete. |
| `git clean -x` | `git clean -fdx`, `git clean -fdX` | `-x` also deletes files matched by `.gitignore` (e.g. build output); `-X` deletes **only** ignored files. Not needed here since there is no `.gitignore`, but very common in practice. |
| `git add <file>` | `git add src/mylib.c` | Puts the file in the staging area. A staged file is *tracked*, so `git clean` will not touch it, even though it has never been committed. |
| `git status` | `git status -u` | Shows untracked files; `git status` lists `obj/` as a directory, `-u` (`--untracked-files=all`) lists each file inside it. |
| `ls -R` | | Shell command that lists a directory recursively, so you can see every file in `src/` and `obj/`. |

## Concepts

- **Tracked vs untracked:** a file is *tracked* if it is in the last commit or in the staging area. Everything else in the working directory is *untracked*. `git clean` only ever deletes untracked files; it never touches tracked files or history.
- **Clean is not undoable:** deleted untracked files were never stored in git, so there is no reflog or commit to bring them back. That is why git requires `-f` and why the dry run `-n` matters.
- **Directories need `-d`:** `obj/` is an untracked directory, so it only shows up in `git clean` output when you add `-d`.
- **Staging protects a file:** `src/mylib.c` is new work that has never been committed. Adding it with `git add` makes it tracked, so clean leaves it alone.
- **Ignored files:** normally generated files like `*.o` and editor backups `*~` belong in `.gitignore`. Ignored files are skipped by `git clean` unless you pass `-x`/`-X`.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Explore what is there:

   ```bash
   ls -R
   git status
   ```

   Committed: `README.txt`, `src/myapp.c`, `src/myapp.h`. Untracked: `README.txt~`, `src/myapp.c~`, `src/oldfile.c~`, `src/mylib.c` and the whole `obj/` directory.

2. Dry run:

   ```bash
   git clean -n
   ```

   Lists `README.txt~`, `src/myapp.c~`, `src/mylib.c` and `src/oldfile.c~`. Oh noes, `src/mylib.c` is real code! Notice that nothing in `obj/` is listed.

3. Protect `src/mylib.c` by staging it (do not commit):

   ```bash
   git add src/mylib.c
   git clean -n
   ```

   `src/mylib.c` is no longer listed; the `~` backup files still are.

4. Include untracked directories in the dry run:

   ```bash
   git clean -n -d
   ```

   Now `obj/` is listed as well.

5. Clean for real:

   ```bash
   git clean -f -d
   ls -R
   git status
   ```

   The backup files and `obj/` are gone. `git status` shows only `src/mylib.c` as a new file to be committed.

</details>

## Real-world use

- `git clean -fdx` gives you a "fresh checkout" state before a release build or when a build is behaving strangely because of stale generated files.
- Always do `git clean -n` (or use `-i`) first. Anything you delete with clean is gone for good, including new files you forgot to `git add`.
- Add generated files (`*.o`, `obj/`, `*~`) to `.gitignore` so they don't clutter `git status`, and remember `git clean -x` will still remove them.
