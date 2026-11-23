# Learn: git-merge-driver

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three-way merge**: When both branches changed a file, Git compares three versions: the common ancestor (`%O`), ours (`%A`) and theirs (`%B`). The default text driver merges line by line and writes conflict markers when it cannot decide.
- **Custom merge drivers**: For file types that a line-based merge handles badly (generated files, lock files, special formats), you can plug in your own program. Git calls it with the three versions, and the program must write the result into the `%A` file and exit `0` for success.
- **Configuration vs. attributes**: The *driver definition* (what command to run) lives in Git config, which is **not** versioned or pushed. The *mapping* (which files use it) lives in `.gitattributes`, which **can** be committed and shared.
- **Built-in merge attribute values**: `merge=text` (default), `merge=binary` (always conflict, keep ours in the working tree) and `merge=union` (keep lines from both sides, no markers) work without any configuration.

## Commands

### `git config`

Writes settings into `.git/config` (use `--global` for `~/.gitconfig`). A `merge.<name>.driver` entry defines a custom merge driver called `<name>`. Git runs the command through the shell and replaces `%O` (ancestor/base version), `%A` (current version, *ours*) and `%B` (other version, *theirs*) with temporary file names. `%P` gives the real path of the file.

```bash
git config merge.tst.name "TST merge driver"
git config merge.tst.driver "merge-tst-files.sh %O %A %B"
```

### `.gitattributes`

Not a command but a file. Each line is `<pattern> <attribute>`. `merge=tst` tells Git to use the driver named `tst` for matching files.

Variants: `*.tst merge=tst`

### `export PATH`

Shell command (not Git) that adds the current folder to the places the shell looks for programs, so Git can find `merge-tst-files.sh`. It only lasts for the current terminal session.

Variants: `export PATH="$PATH:$(pwd)"`

### `git check-attr`

Shows which value an attribute has for a path. Handy to check that your `.gitattributes` pattern matches.

```bash
git check-attr merge -- the-file.tst
```

### `git merge`

Combines another branch into the current one. For each file changed on both sides Git runs a three-way merge, using your driver for `.tst` files. If the driver exits with `0` the file is considered resolved and Git creates the merge commit. A non-zero exit leaves the file conflicted.

```bash
git merge feature/1
```

### `git log`

Shows the two branches before the merge and the merge commit with two parents afterwards.

```bash
git log --oneline --graph --all
```

### `git branch` / `git switch`

List branches / move `HEAD` to another branch. Setup uses the older `git checkout -b feature/1 HEAD~1` to create `feature/1` from the parent commit.

```bash
git branch -a
git switch feature/1
```

### `git show`

Prints a file as it is in a given commit, without checking it out.

```bash
git show feature/1:the-file.tst
```

### `git reset`

Undo the merge commit to try again. `ORIG_HEAD` points to where `HEAD` was before the merge. `--hard` also resets the staging area and working directory.

```bash
git reset --hard ORIG_HEAD
```

## Real-world use

- Custom merge drivers are useful for files like changelogs, lock files, translation files or generated metadata where a smart tool can merge better than line-by-line text merging.
- `merge=union` in `.gitattributes` is a simple built-in option for files where "keep both sides' lines" is always right (e.g. a list of entries).
- Remember the driver runs arbitrary code during merges. Only configure drivers you trust, and note that hosting platforms (GitHub/GitLab merge buttons) ignore your local driver.
