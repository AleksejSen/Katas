# Learn: ignoring and cleaning

Every project makes files that must never be committed: build output,
downloaded dependencies, logs, editor files, secrets. Ignore rules keep
them out of `git status` and out of `git add .`. `git clean` deletes
untracked files when you want a clean folder.

---

## 1. `.gitignore`

A text file, usually at the top of the repository, with one pattern per
line. It is committed, so everybody on the project shares the rules.

```gitignore
# build output and dependencies
build/
node_modules/
# logs and temp files
*.log
*.tmp
.env
```

After that, `git status` and `git add .` skip those files.

A comment must be on its own line. In `build/   # output` the whole line,
spaces and `# output` included, is the pattern, and it matches nothing.

Ignore rules only affect **untracked** files. A file that is already
tracked stays tracked, even when it matches a pattern (section 4).

## 2. Patterns

| Pattern | Matches |
|---------|---------|
| `debug.log` | a file or folder of that name, in any folder |
| `*.log` | any name ending in `.log`, in any folder |
| `build/` | a **folder** named build, anywhere (not a file named build) |
| `/TODO` | `TODO` at the top only (a leading `/` anchors to the .gitignore's folder) |
| `docs/*.md` | `.md` files directly in docs/ (a `/` in the middle anchors too) |
| `docs/**/*.md` | `.md` files anywhere under docs/ |
| `**/cache` | `cache` in any folder (the same as plain `cache`) |
| `!important.log` | **not** ignored, even if an earlier line ignores it |
| `\#notes` | a name that starts with `#` |

Rules are read top to bottom and **the last matching line wins**. So an
exception (`!`) must come after the rule it overrides:

```gitignore
*.log
!important.log
```

One trap: if a **folder** is ignored, git never looks inside it, so a
`!` rule for a file inside it has no effect. Ignore the contents
instead:

```gitignore
logs/*            # ignore what is in logs/ ...
!logs/.gitkeep    # ... except this file (works, logs/ itself is not ignored)
```

A `.gitignore` can also be placed in a subfolder; its patterns are
relative to that folder.

## 3. Which rule ignores this file?

```
$ git check-ignore -v logs/error.log important.log TODO build/app.min.js
.gitignore:1:*.log	logs/error.log
.gitignore:2:!important.log	important.log
.gitignore:3:/TODO	TODO
.gitignore:4:build/	build/app.min.js
```

File, line number, pattern, path. A pattern starting with `!` means the
file is **not** ignored. A path that no rule matches is not printed.

```bash
git check-ignore -v FILE          # why is FILE ignored?
git check-ignore -v --no-index F  # also for tracked files
git status --ignored              # list ignored files too (marked !!)
git status --short --ignored      # ... in short form
```

## 4. Stop tracking a committed file

`.gitignore` does not untrack anything. If `debug.log` is already
committed, git keeps tracking it. Remove it from the index, keep it on
disk, and commit:

```bash
git rm --cached debug.log         # untrack (the file stays on disk)
git rm -r --cached build/         # a whole folder
git commit -m "Stop tracking debug.log"
```

The file is gone from the **next** commit, but it is still in the old
ones. If it contained a password, change the password: anyone with the
history can read it (removing it from history is challenge 06).

And for everybody else: when they pull this commit, git deletes the
file from **their** disk, because it was tracked and now is removed.

## 5. Three places for ignore rules

| File | Shared? | Use for |
|------|---------|---------|
| `.gitignore` (in the repo) | yes, committed | build output, dependencies, logs: what nobody wants |
| `.git/info/exclude` | no, this clone only | your personal files in one project |
| global excludes file | no, all your repos | your editor and OS: `*.swp`, `.DS_Store`, `.idea/` |

```bash
echo 'docs/draft.md' >> .git/info/exclude

echo '*.swp' >> ~/.gitignore_global
git config --global core.excludesFile ~/.gitignore_global
```

Without `core.excludesFile`, git reads `~/.config/git/ignore` if it
exists.

Keep editor files out of the project's `.gitignore`: there are too many
editors. Each person ignores their own globally.

## 6. `git clean`: delete untracked files

`git clean` deletes untracked files for good. They were never committed,
so git cannot bring them back. Always look first:

```bash
git clean -n          # dry run: what would be deleted
git clean -n -d       # ... including untracked folders
git clean -f          # really delete untracked files (not folders)
git clean -f -d       # ... and untracked folders
git clean -i          # interactive: choose what to delete
git clean -f -d -x    # untracked AND ignored files: a pristine checkout
git clean -f -d -X    # ONLY ignored files (build output, ...)
git clean -f -d -X build/   # ... only under build/
git clean -n -e '*.txt'     # -e PATTERN: also spare these
```

```
$ git clean -n -d
Would remove notes.txt
Would remove scratch/
```

| Option | Means |
|--------|-------|
| `-n` | dry run |
| `-f` | force: without it (or `-n`/`-i`), git refuses to run |
| `-d` | include untracked folders |
| `-x` | also ignored files |
| `-X` | only ignored files |

By default `git clean` never touches ignored files: your `.env` and
`node_modules/` are safe unless you add `-x` or `-X`.

Related: `git restore .` throws away changes to **tracked** files;
`git clean` removes **untracked** ones. Both together give you exactly
the last commit (`git reset --hard` + `git clean -fd`, exercise e05).

---

## Cheat sheet

| Task | Command |
|------|---------|
| ignore for everybody | add a pattern to `.gitignore`, commit it |
| un-ignore one file | `!file` after the ignoring rule |
| ignore at the top only | `/name` |
| ignore just for me, one repo | `.git/info/exclude` |
| ignore in all my repos | `git config --global core.excludesFile ~/.gitignore_global` |
| why is it ignored? | `git check-ignore -v FILE` |
| show ignored files | `git status --ignored` |
| untrack, keep on disk | `git rm --cached FILE` (+ commit) |
| what would clean delete? | `git clean -n -d` |
| delete untracked | `git clean -f -d` |
| delete only ignored | `git clean -f -d -X` |
| delete everything not tracked | `git clean -f -d -x` |
