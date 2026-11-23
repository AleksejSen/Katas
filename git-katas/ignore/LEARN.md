# Learn: Basic Ignore

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Tracked vs. untracked vs. ignored**: a file is *tracked* once it is in the index/last commit. `.gitignore` only affects *untracked* files; it never hides changes to a file Git already tracks (that is why `file1.txt` still shows as modified).
- **Patterns**: `*.s` matches by extension anywhere, `build/` matches a directory, a leading `/` anchors to the folder of the `.gitignore`, and `!pattern` re-includes something an earlier line excluded. Later lines win.
- **Stop tracking without deleting**: `git rm --cached` removes a file from the index (the next commit deletes it from the repository) while leaving your local copy alone.
- **`.gitignore` is a normal file**: commit it so everyone on the team ignores the same things. Personal ignores go in `.git/info/exclude` or a global excludes file.

## Commands

### `git status`

Shows the state of the working directory and staging area: untracked (`??`), modified (` M`), staged (`M `, `A `, `D `). Ignored files are hidden unless you add `--ignored`.

Variants: `-s` (short), `--ignored`

### `git add <path>`

Stages a file (copies its current content into the index). Adding an ignored, untracked file is refused unless you use `-f`.

Variants: `-f` / `--force`

```bash
git add .gitignore
```

### `git commit -m "<msg>"`

Records what is staged as a new commit on the current branch.

```bash
git commit -m "Add .gitignore"
```

### `git rm <file>`

Deletes the file from the working directory **and** stages the deletion (same as `rm file` + `git add file`).

### `git rm --cached <file>`

Stages the deletion but keeps the file on disk. The file becomes untracked (and, if it matches `.gitignore`, ignored).

Variants: `-r` for folders

```bash
git rm --cached file1.txt
```

### `git check-ignore -v <path>`

Tells you which `.gitignore` file and line ignores a path. prints `.gitignore:2:*.txt	file2.txt`.

```bash
git check-ignore -v file2.txt
```

## Real-world use

- Ignore build output, dependencies and editor files (`build/`, `node_modules/`, `*.class`, `.idea/`); see [github/gitignore](https://github.com/github/gitignore) for templates.
- Use `!` exceptions to keep one specific file, e.g. ignore `*.env` but keep `!example.env`.
- Safety tip: if you accidentally committed a secret, `git rm --cached` only removes it from future commits; it is still in history, so rotate the secret.
