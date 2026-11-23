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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

