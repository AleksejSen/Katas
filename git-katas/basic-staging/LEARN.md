# Learn: Basic Staging

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three trees:** every file can exist in three versions at once: in `HEAD` (last commit), in the staging area (index), and in the working directory. `git diff` compares working directory vs index, `git diff --staged` compares index vs `HEAD`.
- **Why `git diff --staged` is empty at first:** right after `echo 2 > file.txt`, nothing has been staged, so the index still equals `HEAD`. Only the working directory differs.
- **Staging stores content, not a reference to the file:** after `git add` (content `2`) followed by `echo 3 > file.txt`, the index holds `2` and the working directory holds `3`. A commit at this point would record `2`.
- **Unstage vs discard:** `git restore --staged` is safe (it only changes the index), while `git restore` without `--staged` overwrites your working file and cannot be undone.
- **`git restore` restores from the index by default:** if nothing is staged, the index equals `HEAD`, so the file goes back to its last committed content.

## Commands

### `git diff`

Shows the changes in the **working directory** that are **not yet staged** (working directory compared to the staging area). Empty output means everything you changed is already staged (or nothing changed).

```bash
git diff
git diff file.txt
```

### `git diff --staged`

Shows the changes that are **staged** and will go into the next commit (staging area compared to the last commit, `HEAD`).

```bash
git diff --cached   # also spelled
```

### `git add <file>`

Copies the current working-directory version of the file into the staging area.

```bash
git add file.txt
```

### `git status`

Summarises both diffs above: *Changes to be committed* (staged) and *Changes not staged for commit* (working directory). A file listed in both sections has different content in all three areas.

```bash
git status
git status -s
```

### `git restore --staged <file>`

**Unstages** the file: the staging area copy is reset to the version in `HEAD`. Your working directory is **not** touched, so no work is lost.

```bash
git restore --staged file.txt   # . Older equivalent
git reset HEAD file.txt
```

### `git restore <file>`

**Discards** unstaged changes: overwrites the working-directory file with the version from the staging area. This permanently throws away your uncommitted edits.

```bash
git restore file.txt       # . Older equivalent
git checkout -- file.txt
```

### `git commit -m "msg"`

Records the staging area as a new commit and moves the branch forward.

```bash
git commit -m "3"
```

### `git log`

Shows the commit history of the current branch.

```bash
git log --oneline
git log -n 5
git log --oneline --graph
```

### `git config --global alias.<name>`

Creates a shortcut, so `git lol` runs `git log --oneline --graph --all`.

```bash
git config --global alias.lol 'log --oneline --graph --all'
```

## Real-world use

- Before committing, run `git diff --staged` to review exactly what will go into the commit, and `git diff` to see what you are leaving out.
- Accidentally staged a file (for example a config file with secrets)? `git restore --staged <file>` takes it out of the next commit without losing your edits.
- Be careful with `git restore <file>` (and `git checkout -- <file>`): uncommitted changes it discards cannot be recovered. If unsure, use `git stash` instead so you can get them back.
