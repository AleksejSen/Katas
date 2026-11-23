# Learn: Git Diff Advance

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **What is compared depends on the arguments**: no argument = working tree vs. index; `--staged` = index vs. HEAD; one commit = that commit vs. working tree; two commits = commit vs. commit.
- **Direction matters**: `git diff A B` describes the change from A to B. Swapping the arguments swaps every `+` and `-`.
- **Branch names are just pointers to commits**, so `git diff master pipeline-improvement` compares the snapshots at the tips of these branches.
- **Diff output is machine friendly**: options like `--name-only` make it easy to pipe into other tools to act only on changed files.

## Commands

### `git diff`

With no arguments: compares the **working directory** with the **staging area** (unstaged changes only). With a clean working tree, as right after setup, it prints nothing.

### `git diff --staged`

Compares the staging area with the last commit (what `git commit` would record).

Variants: `--cached` (same)

### `git diff <commit>`

Compares that commit with your **working directory**. shows how your current files differ from `master`.

```bash
git diff master
```

### `git diff <A> <B>`

Compares two commits/branches; the output shows how to turn A into B (`-` lines are in A, `+` lines are in B).

Variants: `A..B` (same thing)

```bash
git diff master pipeline-improvement
```

### `git diff A...B`

Compares B with the merge base of A and B, i.e. only what changed on B since it branched off A (what a pull request shows).

Variants: three dots

### `--word-diff`

Shows changes word by word instead of whole lines: `[-removed-]{+added+}` in plain mode, or only colors in `color` mode.

Variants: `--word-diff=color`, `--word-diff=plain`

```bash
git diff --word-diff master
```

### `--name-only`

Prints only the names of changed files (`--name-status` adds `M`/`A`/`D`, `--stat` adds a change summary).

Variants: `--name-status`, `--stat`

```bash
git diff --name-only master
```

### `git diff ... -- <path>`

Limits the diff to certain files.

```bash
git diff master -- step1.pipeline
```

### `grep <pattern>`

(Shell) keeps only input lines matching the pattern.

### `xargs <cmd>`

(Shell) turns input lines into arguments for `<cmd>`, e.g. `xargs cat` runs `cat file1 file2 ...`.

## Real-world use

- Review your work before committing (`git diff`, then `git diff --staged`) and before opening a pull request (`git diff master...my-branch`).
- `--word-diff` is great for prose, docs and long config lines where a single word changed.
- In CI, `git diff --name-only origin/main...HEAD` can select which services/tests to build. Tip: quote patterns in `grep` and prefer `grep '\.pipeline$'` to match the extension exactly.
