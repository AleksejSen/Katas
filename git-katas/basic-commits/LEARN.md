# Learn: Basic Commits

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three areas:** git tracks your work in three places: the *working directory* (files on disk you edit), the *staging area / index* (what will go into the next commit) and the *repository* (the committed history stored in `.git`). `git add` moves changes from working directory to staging area, `git commit` moves them from staging area into history.
- **A commit is a snapshot:** each commit records the full state of the staged files, plus author, date, message and a pointer to its parent commit. Commits are identified by a hash such as `3e01ae0`.
- **Staging is a snapshot too:** `git add` stages the file content *as it is at that moment*. If you edit the file again after `git add`, the new edit is unstaged until you add it again, which is why the file can appear in both sections of `git status` (step 13-15).
- **Branches and HEAD:** a fresh repository starts on the branch `master` (or `main`) with no commits. Your first commit creates the branch, and each new commit moves the branch pointer forward. `HEAD` tells git which branch you are currently on.
- **Untracked vs tracked:** a new file is *untracked* until you add it the first time. After that it is *tracked*, and git reports any modification to it.

## Commands

### `git status`

Shows which branch you are on and the state of every changed file: *untracked* (git has never seen it), *changes not staged* (modified in the working directory only) and *changes to be committed* (in the staging area). Read-only, it never changes anything.

```bash
git status
git status -s   # short format
```

### `git log`

Shows the commit history reachable from `HEAD`, newest first. `-n 5` limits output to 5 commits, `--oneline` shows one short hash + subject per commit, `--graph` draws the branch/merge structure as ASCII art. In a repository with no commits yet it prints an error like `fatal: your current branch 'master' does not have any commits yet`.

```bash
git log
git log -n 5
git log --oneline
git log --oneline --graph
```

### `git add <file>`

Copies the *current* content of the file from the working directory into the staging area (also called the *index*). Later edits to the file are **not** included until you `git add` again.

```bash
git add file.txt
git add .          # everything in current directory
```

### `git commit`

Takes a snapshot of everything in the staging area and stores it as a new commit in the history. The current branch (and therefore `HEAD`) moves forward to point at the new commit. Changes that are only in the working directory are left behind.

```bash
git commit                # opens your editor for the message
git commit -m "message"
```

### `git config`

Sets configuration. `--global` stores it in `~/.gitconfig` for all your repositories. Name and email are written into every commit you make.

```bash
git config --global user.name "John Doe"
git config --global user.email "john@example.com"
git config --global core.editor nano
```

### `touch file`

Shell command (not git): creates an empty file.

```bash
touch file.txt
```

### `echo ... > file` / `echo ... >> file`

Shell redirection: `>` overwrites the file, `>>` appends a line to it.

```bash
echo hello > file.txt
echo world >> file.txt
```

## Real-world use

- Make small, focused commits with a message that explains *why* the change was made. Running `git status` before every `git add`/`git commit` is a good habit that avoids committing the wrong files.
- Use `git add -p` to stage only some of the changes in a file, so one commit contains one logical change.
- Set `user.name` and `user.email` once with `git config --global` before your first commit, otherwise your commits will carry a wrong or machine-generated identity.
