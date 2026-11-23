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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

