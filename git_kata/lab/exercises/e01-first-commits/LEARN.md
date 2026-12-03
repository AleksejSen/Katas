# Learn: first commits

A **repository** is a folder whose history git records. The history is a
chain of **commits**: snapshots of all your files, each with an author, a
date and a message. This guide covers creating a repository, making
commits and looking at them.

---

## 1. The three areas

Every file you work with lives in up to three places at once:

```
 working directory          staging area (index)          repository
 the files on disk   ──add──▶   the next commit,    ──commit──▶   the commits
 that you edit                  being prepared                   you have made
```

- **Working directory**: plain files. Your editor changes these.
- **Staging area** (also called the *index*): the snapshot that the
  **next** commit will contain. `git add` copies a file into it.
- **Repository**: the commits, stored in the hidden `.git/` folder.

Why the middle step? It lets you choose what goes into a commit. You may
have changed five files but want two separate commits. Exercise e02 is
all about the staging area.

## 2. Creating a repository

```bash
cd notes
git init
```

```
Initialized empty Git repository in /home/student/notes/.git/
```

`git init` only creates `.git/`. Your files are not touched and not yet
tracked. Delete `.git/` and the folder is an ordinary folder again, with
all history gone.

The other way to get a repository is to copy an existing one with
`git clone URL` (exercise e15).

## 3. Reading `git status`

`git status` tells you what is in which area. Run it all the time.

```
$ git status
On branch main

No commits yet

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	README.md
	todo.txt

nothing added to commit but untracked files present (use "git add" to track)
```

**Untracked** means git has never seen the file: it is not in the last
commit and not staged. After `git add README.md`:

```
$ git status
On branch main

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
	new file:   README.md

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	todo.txt
```

| Heading | Means |
|---------|-------|
| `Changes to be committed:` | staged: goes into the next commit |
| `Changes not staged for commit:` | changed on disk, not staged |
| `Untracked files:` | new, git does not track them yet |
| `nothing to commit, working tree clean` | all three areas are the same |

The lines in brackets tell you how to move a file between areas. Read
them; they are usually right. `git status -s` is the short form, covered
in e02.

## 4. Making a commit

```bash
git add README.md             # stage one file
git add todo.txt ideas.txt    # or several
git add .                     # or everything in this folder (careful)
git commit -m "Add README"    # record the staged snapshot
```

```
[main (root-commit) a769812] Add README
 1 file changed, 1 insertion(+)
 create mode 100644 README.md
```

- `main` is the branch, `a769812` the start of the new commit's hash,
  `(root-commit)` means it is the first commit, with no parent.
- Only **staged** changes go in. A file you changed but did not add stays
  out.

**`git commit -a`** stages every change to files git already tracks and
commits them in one step. It does **not** add untracked files.

```bash
echo "buy milk" >> todo.txt
git commit -a -m "Add milk to todo"
```

## 5. Commit messages

Without `-m`, git opens your editor (`core.editor`, exercise e00):

```text
Describe the project

So I can see how my plans change over time. The README says
what each file is for.
# Please enter the commit message for your changes. Lines starting
# with '#' will be ignored, and an empty message aborts the commit.
```

- Line 1 is the **subject**: short (about 50 characters), says what the
  commit does: `Add login form`, `Fix crash on empty input`.
- Line 2 is empty.
- Then the **body**: why, not how. The diff already shows how.
- Save and quit to commit. An empty message aborts.

On the command line, every `-m` is one paragraph:
`git commit -m "Subject" -m "Body text."`

## 6. Looking at history

```
$ git log
commit 645f89e25fd88a645d83da3ca37550a103b0eaae
Author: Ada Lovelace <ada@example.com>
Date:   Fri Mar 1 09:00:00 2024 +0000

    Add todo

commit a76981277266e005c0f87195208d1b1a2e90d78a
Author: Ada Lovelace <ada@example.com>
Date:   Fri Mar 1 09:00:00 2024 +0000

    Add README
```

Newest first. The long hex string is the commit's **hash**: its ID,
computed from its content. Any unique prefix works as a name, usually
the first 7 characters.

```
$ git log --oneline
645f89e Add todo
a769812 Add README
```

```bash
git log --oneline             # one line per commit
git log -3                    # only the last 3
git log --format='%h %an %s'  # your own format: short hash, author, subject
git log --format=%s           # subjects only
git log --stat                # which files each commit changed
git show                      # the last commit with its diff
git show a769812              # any commit
git rev-list --count HEAD     # number of commits
```

| Placeholder | Means |
|-------------|-------|
| `%H` / `%h` | full / short hash |
| `%s` | subject |
| `%b` | body |
| `%an` / `%ae` | author name / email |
| `%ad` / `%ar` | author date / relative ("2 hours ago") |

`git log` uses a pager (`less`): space for the next page, `q` to quit.

## 7. Deleting and renaming

Deleting or renaming a file with `rm` and `mv` changes the working
directory only. Git then reports a deleted file and a new untracked one,
and you have to stage both. The git versions do both steps:

```bash
git rm ideas.txt              # delete the file and stage the deletion
git mv todo.txt TODO.md       # rename and stage
git rm --cached secret.txt    # stop tracking, but keep the file on disk
```

```
$ git status
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	deleted:    README.md
	renamed:    todo.txt -> TODO.md
```

Git does not store renames. It stores snapshots and **detects** a rename
when a deleted file and a new file have (nearly) the same content.
`git log --follow TODO.md` follows a file's history across renames.

## 8. Empty folders

Git tracks files, not folders. A folder is stored only because files
are in it, so an empty folder never shows up in `git status`. To keep
one, put a file in it. The usual name is `.gitkeep`, which is only a
convention:

```bash
mkdir drafts && touch drafts/.gitkeep
git add drafts/.gitkeep
```

---

## Cheat sheet

| Task | Command |
|------|---------|
| new repository | `git init` |
| what changed? | `git status` |
| stage | `git add FILE...` |
| commit staged | `git commit -m "msg"` |
| stage tracked + commit | `git commit -a -m "msg"` |
| subject + body | `git commit -m "Subject" -m "Body"` |
| history | `git log`, `git log --oneline` |
| subjects only | `git log --format=%s` |
| one commit | `git show HASH` |
| count commits | `git rev-list --count HEAD` |
| delete / rename | `git rm FILE`, `git mv OLD NEW` |
| untrack, keep file | `git rm --cached FILE` |
