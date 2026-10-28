# Git kata: Restoring files

We all make mistakes. Sometimes we make changes we'd rather not have made, or accidentally stage changes we didn't intend to stage.
This is where `git restore` comes into play.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Call `git status`\
 What changes were made to this repository?
2. Restore the `foo.txt` file using `git restore foo.txt`
3. Call `git status` again\
 What happened to `foo.txt`?
4. Unstage the changes to `bar.txt` using `git restore --staged bar.txt`
5. Call `git status` once more\
 What happened to `bar.txt`?
6. Restore the `bar.txt` file using `git restore bar.txt`
7. Call `git status` once more\
 What happened to `bar.txt`?
8. Call `git log --oneline`\
 Do you spot the tag?
9. Restore `foo.txt`'s contents to their previous version using `git restore -s v1.0.0 foo.txt`
10. Call `git status` one last time\
 What happened to `foo.txt`?

## Useful commands

- `git status`
- `git log --oneline`
- `git restore`
- `git restore --staged`

## Commands explained

| Command | Important flags / variants | What it does |
|---|---|---|
| `git status` | `-s` | Shows staged changes ("Changes to be committed"), unstaged changes ("Changes not staged for commit") and untracked files. It also suggests the right `git restore` command. |
| `git log --oneline` | `--decorate` | Compact history, one commit per line, with tags and branches shown next to commits. |
| `git restore <file>` | | Overwrites the file in the **working directory** with the version from the **staging area** (index). Your unstaged changes to that file are thrown away. Example: `git restore foo.txt` |
| `git restore --staged <file>` | | Resets the file in the **staging area** to the version in `HEAD` ("unstage"). The working directory is not touched, so your edit is still there. Example: `git restore --staged bar.txt` |
| `git restore --staged --worktree <file>` | `-SW` | Does both at once: the file goes back to the `HEAD` version in index and working directory. |
| `git restore -s <commit> <file>` | `--source=<commit>` | Takes the file content from any commit/tag/branch and puts it in the working directory (index unchanged unless you add `--staged`). Example: `git restore -s v1.0.0 foo.txt` |
| Older equivalents | | `git checkout -- <file>` = `git restore <file>`; `git reset HEAD <file>` = `git restore --staged <file>`; `git checkout v1.0.0 -- <file>` = `git restore -s v1.0.0 --staged --worktree <file>` (checkout updates index too). |

## Concepts

- **Three trees**: `HEAD` (last commit), the **index/staging area** (what the next commit will contain), and the **working directory** (your files on disk). `git restore` copies file content between them.
- **Default source**: plain `git restore` restores the working directory from the index; `--staged` restores the index from `HEAD`; `-s` lets you pick any commit as the source.
- **Restore never changes history**: no commits are created, moved or removed, and `HEAD`/branches stay where they are.
- **Discarding is permanent**: uncommitted working-directory changes you overwrite with `git restore` are not in any commit, so Git cannot bring them back.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. History: "Add foo.txt" (tag `v1.0.0`, content `the original foo`) -> "Add bar.txt" -> "Update foo.txt" (content `foo`). Then setup staged `bar.txt` with `FIXME: DONT COMMIT` and deleted `foo.txt` without staging.

1. Inspect the changes:

   ```bash
   git status
   ```

   `bar.txt` is "modified" under "Changes to be committed"; `foo.txt` is "deleted" under "Changes not staged for commit".

2. Bring back the deleted file:

   ```bash
   git restore foo.txt
   git status
   cat foo.txt   # foo
   ```

   `foo.txt` no longer appears in the status.

3. Unstage `bar.txt`:

   ```bash
   git restore --staged bar.txt
   git status
   cat bar.txt   # still FIXME: DONT COMMIT
   ```

   `bar.txt` moved to "Changes not staged for commit": the index is clean but your edit is kept.

4. Discard the edit:

   ```bash
   git restore bar.txt
   git status
   cat bar.txt   # bar
   ```

   The working tree is clean.

5. Find the tag and restore an old version of `foo.txt`:

   ```bash
   git log --oneline --decorate
   git restore -s v1.0.0 foo.txt
   git status
   cat foo.txt   # the original foo
   ```

   `foo.txt` is shown as modified but not staged: only the working directory was changed. Run `git restore foo.txt` to go back to the current version, or `git add` + `git commit` to keep the old one.

</details>

## Real-world use

- `git restore --staged <file>` when you staged something by accident (e.g. with `git add .`).
- `git restore <file>` to throw away experimental edits; `git restore -s main -- path/` to grab a file or folder from another branch.
- Safety tip: run `git diff <file>` before `git restore <file>`, or `git stash` if you might want the changes later; discarded working-directory changes cannot be recovered.
