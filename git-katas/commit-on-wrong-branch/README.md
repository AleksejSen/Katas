# gitkatas

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Kata 5: Commit on wrong branch

This kata was shameless ripped off from [Git Katas](http://blog.schauderhaft.de/gitkata/)

You are working really hard on the master branch.
Part of your work is already committed. This is when your boss comes in with an urgent request.

Since your current HEAD is not ready for prime time you backup one commit, and start a new branch named 'quickfix'. You do whatever your boss wants and commit the changes to that new branch.

That's when you realize you created a minor mess with your branches.

Currently your commits look like this

```text
         master
           |
           v
   A <---- B
   ^ \
   |  \--- C
remote     ^
           |
        quickfix
```

But you want it to look like this:

```text
         remote
           |
           v
   A <---- C <---- B
                   ^
                   |
                  HEAD
```

Git ahead!

Note: since the `B` in the current and in the target structure don't have the same parent they can't be literally the same commit.

## The task

1. Use `git log --oneline --graph --all` to view all the branches and their commits.
2. Copy `C` onto `master` before `B` by rebasing `quickfix` on `master`.
3. Make a new branch (`changes-including-B`) off of our `master` so we can keep working on `B`.
4. Reset `master` back to `C`.
5. Delete the `quickfix` branch.
6. Push `master`. You can't do this in the training exercise.
7. You can merge the `changes-including-B` branch to `master` and delete `changes-including-B` or just switch to `changes-including-B` and work there.

## Useful commands

- `git log --oneline --graph --all`
- `git switch <branch-name>`
- `git rebase <branch-name>`
- `git branch <branch-name>`
- `git reset --soft HEAD~`
- `git branch -d <branch-name>`
- `git merge <branch-name>`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log --oneline --graph --all` | | Draws every branch as a compact graph so you can see where `master`, `quickfix` and `HEAD` point. |
| `git switch <branch>` | `git checkout <branch>` (older) | Moves `HEAD` to another branch and updates the working directory to match. Example: `git switch master` |
| `git rebase <branch>` | `git rebase <upstream>` | Replays the commits on your current branch that are not in `<branch>` on top of `<branch>`, creating new copies with new hashes, then moves your branch to the last copy. Example: while on `master`, `git rebase quickfix` puts B on top of C. |
| `git branch <name>` | `git branch <name> <ref>` | Creates a new branch pointing at the current commit (or `<ref>`) **without** switching to it. Example: `git branch changes-including-B` |
| `git reset <ref>` | `--soft`, `--mixed` (default), `--hard` | Moves the current branch to `<ref>`. `--soft` keeps the undone changes staged, `--mixed` keeps them in the working directory but unstaged, and `--hard` throws them away. Example: `git reset --soft HEAD~` |
| `git branch -d <name>` | `-D` (force) | Deletes a branch label (not the commits). `-d` refuses if the branch's commits are not merged into the current branch. `-D` deletes it anyway. |
| `git merge <branch>` | | Joins `<branch>` into the current branch. If the current branch is an ancestor of `<branch>`, this is a **fast-forward**: the label just moves forward and no merge commit is made. |
| `git push` | | Uploads `master` to the remote. There is no remote in this exercise, so you cannot actually run it here. |

## Concepts

- **Branches are just movable labels.** `master` and `quickfix` are pointers to commits. Creating, moving (`reset`) or deleting a branch only changes the label, never the commits themselves.
- **Rebase rewrites commits.** Rebasing `master` onto `quickfix` creates a *new* B (often written B') whose parent is C. That is why the note says B before and after cannot be the same commit.
- **Three kinds of reset.** `reset` always moves the branch. `--soft`, `--mixed` and `--hard` only decide what happens to the staging area and the working directory.
- **Fast-forward.** When one branch is directly ahead of another, merging just moves the label forward. No merge commit is needed.
- **Keep shared history stable.** The aim is to push only C, which is finished, while you keep working on B locally on its own branch.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the starting point. Setup leaves you on `quickfix`.

   ```bash
   git log --oneline --graph --all
   ```

   You will see `Initial commit` (A), with `add relevant fact` (B, `master`) and `Make quick fix - should be moved to master` (C, `quickfix`) both branching from it.

2. Put C underneath B by rebasing `master` onto `quickfix`.

   ```bash
   git switch master
   git rebase quickfix
   git log --oneline --graph --all
   ```

   The history is now a straight line A, C, B', with `master` on B' and `quickfix` on C.

3. Keep B' safe on its own branch.

   ```bash
   git branch changes-including-B
   ```

4. Move `master` back to C.

   ```bash
   git reset --soft HEAD~     # B's change stays staged
   # or: git reset --hard HEAD~   (clean working tree; B is safe on changes-including-B anyway)
   ```

5. `quickfix` is now fully contained in `master`, so it can be deleted safely.

   ```bash
   git branch -d quickfix
   git log --oneline --graph --all
   ```

   `master` points at C and `changes-including-B` points at B', one commit ahead.

6. In a real project you would now run `git push` (with `master` checked out) to publish C. You cannot push in this exercise.

7. Carry on with B, using either option.

   ```bash
   git switch changes-including-B       # keep working here
   # or bring it into master and tidy up:
   git switch master
   git merge changes-including-B        # fast-forward
   git branch -d changes-including-B
   ```

</details>

## Real-world use

- You started an urgent fix on a branch based on the wrong commit, or committed things in the wrong order, and want to publish only the finished part.
- Splitting work in progress into "ready to push" and "still working" by putting a temporary branch label on the unfinished commits.
- Safety tip: rebasing and resetting are safe for commits you have not pushed. Never rewrite commits that others have already pulled. Before risky operations, create a backup branch (`git branch backup`). If something goes wrong, `git reflog` shows where your branches used to point.
