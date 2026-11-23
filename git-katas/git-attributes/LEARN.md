# Learn: Git attributes file

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **`.gitattributes` assigns attributes to paths.** Each line is a pattern (like `*.txt`) followed by attributes. The file is committed, so the whole team gets the same rules, unlike `git config` settings which are personal.
- **Line endings: `text` and `eol`.** Windows uses CRLF (`\r\n`), GNU/Linux and macOS use LF (`\n`). With `text` (or `text=auto`, which lets git detect text files), git stores the file with **LF in the repository**. `eol=lf` or `eol=crlf` decides what line endings git writes into your **working directory** on checkout.
- **Why only one setting gives the warning.** `file1.txt` has CRLF on disk. With `eol=lf`, git will change it to LF the next time it writes the file, so it warns you. With `eol=crlf`, CRLF is exactly what the working copy should have, so there is nothing to warn about (the repository copy is still LF). `eol=auto` is not a valid value: git ignores it, falls back to the default (`core.eol`, which is LF on Linux and macOS) and warns again.
- **`working-tree-encoding`.** Git stores text as UTF-8 in the repository. With this attribute git converts files from/to another encoding (e.g. `UTF-16`) in the working directory. With `UTF-8` nothing needs converting.
- **Diff drivers for binary files.** `diff=<driver>` tells git to use a driver from your config. A `textconv` command (here `exiftool`) turns the binary file into text, and git diffs that text. The image itself is stored unchanged.

## Commands

### `file <file>`

Not a git command. Tells you the type of a file, its encoding and its line endings, e.g. `file1.txt: Unicode text, UTF-8 text, with CRLF line terminators`.

Variants: –

### `git add <file>`

Stages the file. This is the moment git applies the `.gitattributes` rules (line ending conversion, encoding), so warnings about CRLF show up here. `git add --renormalize .` re-applies the rules to files that are already tracked.

Variants: `--renormalize`

### `git rm --cached <file>`

Removes the file from the staging area only and keeps it on disk. Handy to "un-add" and re-add a file after you change `.gitattributes`.

Variants: –

### `git status`

Shows staged, changed and untracked files.

Variants: –

### `git ls-files --eol`

Shows the line endings of each tracked file in the index (`i/lf`) and in the working directory (`w/crlf`), plus the attributes that apply (`attr/...`). Best way to see what git really did.

```bash
git ls-files --eol <file>
```

### `git check-attr -a <file>`

Prints the attributes from `.gitattributes` that apply to a file. Useful to check that your patterns match.

```bash
git check-attr eol <file>
```

### `git config diff.<driver>.textconv <cmd>`

Defines a diff driver that converts a binary file to text before diffing. Same as writing the `[diff "useexif"]` section by hand.

Variants: `--global`, `diff.<driver>.cachetextconv true`

```bash
git config diff.useexif.textconv exiftool
```

### `git diff` / `git diff --staged`

`git diff` compares the working directory with the staging area; `git diff --staged` compares the staging area with the last commit. With a `textconv` driver, binary files are shown as text.

Variants: `--staged` (= `--cached`)

### `iconv -f <from> -t <to> <file>`

Not a git command. Converts a file between character encodings.

Variants: `iconv -f ISO-8859-1 -t UTF-8 in.txt > out.txt`

## Real-world use

- Add a `.gitattributes` with `* text=auto` (and rules like `*.sh text eol=lf`, `*.bat text eol=crlf`) to projects where people use different operating systems. It stops "every line changed" diffs and broken scripts caused by line endings.
- Mark generated or binary files explicitly, e.g. `*.png binary` or `package-lock.json -diff`, and use `textconv` drivers to get readable diffs of images, PDFs or office documents.
- Safety: when you add or change line ending rules in an existing repository, run `git add --renormalize .` and commit the result in its own commit, so the line ending changes do not hide inside a real change.
