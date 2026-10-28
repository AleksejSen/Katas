# Git Kata: Merge Conflict

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

In this kata git cannot figure out how to merge the content added on `merge-conflict-branch1` with the content on `master`.

Both changes need to be in master when you're done.

1. Use `git merge` to bring the changes from `merge-conflict-branch1` on to `master`.
2. What does `git status` now report.
3. Fix the conflict with your favorite editor.
4. Follow the instructions in `git status` to complete the merge.
5. What does `git log --oneline --graph` show?

## Relevant commands
- `git merge`
- `git status`
- `git add`
- `git commit`
- `git log --oneline --graph`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git merge <branch>` | `git merge --abort`, `git merge --continue` | Brings the commits from `<branch>` into the current branch. If the same part of a file changed on both sides, git stops with a conflict and leaves the merge in progress. Example: `git merge merge-conflict-branch1` |
| `git status` | `git status -s` | Shows which files are conflicted ("both added" / "both modified") and tells you how to continue or abort the merge. |
| `git diff` | | During a conflict, shows the conflicting parts with both versions. |
| `git add <file>` | `git add file.txt` | Marks a conflicted file as resolved by staging your edited version. |
| `git commit` | `git commit --no-edit` | Concludes the merge by creating a merge commit (two parents). Git suggests the message `Merge branch 'merge-conflict-branch1'`; `--no-edit` accepts it without opening an editor. |
| `git log --oneline --graph` | `--all` | Shows the history as a compact graph. After the merge you see two lines of history joined by the merge commit. |

## Concepts

- **Add/add conflict:** in this kata `file.txt` did not exist in the common ancestor; it was *created* on both `master` and `merge-conflict-branch1` with different content. `git status` reports this as "both added".
- **Conflict markers:** git writes both versions into `file.txt`:

  ```text
  <<<<<<< HEAD
  This is an indispensable truth!
  =======
  This is a relevant fact
  >>>>>>> merge-conflict-branch1
  ```

  `HEAD` is the branch you are on (`master`), the bottom part is the branch you are merging in.
- **Resolving:** edit the file to the content you actually want (here: both lines), remove the markers, then `git add` it. Staging is how you tell git "this conflict is resolved".
- **Merge commit:** because `master` and the branch have diverged, the merge creates a new commit with two parents; neither branch's commits are rewritten.
- Files that changed on only one side (like `greeting.txt`, which is the same on both) are merged automatically; git only stops for the parts it cannot decide on.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the starting point:

   ```bash
   git log --oneline --graph --all
   ```

   Both `master` ("add indispensable truth!") and `merge-conflict-branch1` ("add relevant fact") branch off from "Add content to greeting.txt".

2. Merge the branch into `master`:

   ```bash
   git merge merge-conflict-branch1
   ```

   Git reports `CONFLICT (add/add): Merge conflict in file.txt`.

3. See what git reports:

   ```bash
   git status
   cat file.txt
   ```

   `file.txt` is listed under "Unmerged paths" as "both added", and the file contains the conflict markers shown above.

4. Fix the conflict in your editor so both changes are kept, e.g. make `file.txt` contain:

   ```text
   This is an indispensable truth!
   This is a relevant fact
   ```

5. Mark it as resolved and complete the merge, as `git status` suggests:

   ```bash
   git add file.txt
   git status          # "All conflicts fixed but you are still merging."
   git commit --no-edit
   ```

6. Look at the history:

   ```bash
   git log --oneline --graph
   ```

   You should see a graph where two lines of history join in the commit `Merge branch 'merge-conflict-branch1'`.

</details>

## Real-world use

- This is exactly what happens when two people create or edit the same file on separate branches; you will resolve conflicts like this when merging pull requests or updating your branch with the latest `main`.
- Stuck or made a mess? `git merge --abort` returns to the state before you started the merge.
- Before committing a resolution, search for leftover markers (`git diff --check` warns about them) so you never commit `<<<<<<<` lines.
