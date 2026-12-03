# Learn: attributes

`.gitattributes` assigns **attributes** to paths, the way `.gitignore`
assigns "ignored". Attributes tell git how to treat a kind of file: its
line endings, whether it is binary, how to diff it, how to merge it,
whether it goes into archives. The file is committed, so everybody gets
the same behaviour.

---

## 1. The file

```gitattributes
# pattern     attributes
*             text=auto
*.sh          text eol=lf
*.bat         text eol=crlf
*.png         binary
*.gz          diff=gzip
tests/        export-ignore
CHANGELOG.md  merge=union
```

Patterns work like in `.gitignore` (e04), but there is no `!` negation.
When several lines match a file, later lines win per attribute. An
attribute can be **set** (`text`), **unset** (`-text`), have a
**value** (`eol=lf`) or be unspecified.

```
$ git check-attr -a script.sh logo.png
script.sh: text: set
script.sh: eol: lf
logo.png: binary: set
logo.png: diff: unset
logo.png: merge: unset
logo.png: text: unset
```

## 2. Line endings

Windows uses CRLF (`\r\n`) at line ends, Linux and macOS LF (`\n`).
Mixed endings make every line look changed in diffs, and shell scripts
with CRLF fail (`/bin/sh^M: bad interpreter`).

The rule: store **LF in the repository**, convert on checkout where
needed.

| Attribute | In the repository | In your working directory |
|-----------|-------------------|--------------------------|
| `text=auto` | LF, if git thinks it's text | native (or `core.eol`) |
| `text eol=lf` | LF | always LF |
| `text eol=crlf` | LF | always CRLF |
| `-text` / `binary` | untouched | untouched |

Attributes apply when a file is **added**. After introducing them,
re-add existing files once so they are stored normalised:

```bash
git add --renormalize .
git commit -m "Normalize line endings"
```

The older per-user setting `core.autocrlf` (`true` on Windows, `input`
on Linux/macOS) does something similar, but only for the people who set
it. `.gitattributes` works for everybody, so prefer it.

## 3. Binary files

```gitattributes
*.png binary        # the same as: -text -diff -merge
*.pdf binary
```

Git guesses binary files well, but saying it explicitly avoids line
ending conversion damaging them, and avoids useless textual merges.
For big binaries, see LFS (e23).

## 4. Diff drivers: readable diffs for any format

A diff driver converts a file to text before diffing (`textconv`):

```gitattributes
*.gz   diff=gzip
*.pdf  diff=pdf
*.png  diff=exif
```

```bash
git config diff.gzip.textconv zcat           # the driver: any command that prints text
git config diff.pdf.textconv pdftotext       # (the command must be installed)
git config diff.exif.textconv exiftool
```

```
$ git show HEAD -- data.txt.gz
--- a/data.txt.gz
+++ b/data.txt.gz
@@ -1 +1,2 @@
 first line
+second line
```

The attribute is committed; the driver command goes in the config
(each person's, or a shared setup step), because git never runs
commands just because a repository says so.

Built-in diff drivers improve the `@@` hunk headers for some languages:
`*.py diff=python`, `*.md diff=markdown`, `*.java diff=java`.

## 5. Archives: `export-ignore` and `export-subst`

`git archive` makes a tar or zip of a commit, for release downloads:

```bash
git archive -o release.tar.gz v1.0
git archive main | tar -t           # list what would be in it
```

```gitattributes
tests/        export-ignore     # not in archives
.github/      export-ignore
VERSION       export-subst      # $Format:%H$ in the file is replaced with the commit hash
```

`git archive` reads `.gitattributes` from the commit being archived, so
commit the file first.

## 6. Merge drivers

A merge driver decides how a file is merged when both sides changed it.

```gitattributes
CHANGELOG.md      merge=union      # built in: keep the lines of both sides
package-lock.json merge=binary     # built in: don't merge, conflict (keep ours in the file)
config/local.ini  merge=keepmine   # custom, defined in the config
```

**union** keeps both sides' lines, without conflict markers. Good for
files where every branch only adds lines (changelogs, lists). Order is
not guaranteed, and it never notices real conflicts, so use it only for
such files.

```
# Changelog
- main: fix login
- feature: add search
- 1.0: first release
```

A **custom** driver is a command:

```bash
git config merge.keepmine.name "always keep our version"
git config merge.keepmine.driver true
```

Git calls the command with placeholders: `%O` (base), `%A` (ours, and
the result goes here), `%B` (theirs). Exit 0 means merged, non-zero
means conflict. `true` does nothing and succeeds, so the result is
simply ours. A real driver could be `"mytool merge %O %A %B"`.

The driver runs only when **both** sides changed the file. If only the
other branch changed it, git takes their version without asking any
driver.

---

## Cheat sheet

| Task | `.gitattributes` / command |
|------|----------------------------|
| normalise text | `* text=auto` |
| fixed endings | `*.sh text eol=lf`, `*.bat text eol=crlf` |
| re-add after changing rules | `git add --renormalize .` |
| binary | `*.png binary` |
| readable diff | `*.gz diff=gzip` + `git config diff.gzip.textconv zcat` |
| leave out of archives | `tests/ export-ignore` |
| keep both sides' lines | `CHANGELOG.md merge=union` |
| custom merge | `F merge=NAME` + `git config merge.NAME.driver CMD` |
| which attributes apply? | `git check-attr -a FILE` |
