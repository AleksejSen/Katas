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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

