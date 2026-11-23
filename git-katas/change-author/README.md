# Git Kata: change author

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You finally convinced yourself that you should start with the open source project idea you've cherished for so long.
But alas, you realized after the first few commits that you forgot to setup your username and email.

Your workplace is kind enough to let you use your work computer to contribute to open source projects, but this also means that your new git repo used the global config on your machine, i.e. your work name and email.
On top of all that you've already pushed the first few commits to your remote repository.

No worries, you remember something about [setting up configs](https://git-scm.com/book/en/v2/Customizing-Git-Git-Configuration), [rebasing](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History).

You also remember that changing the config will only change the `committer` of a commit but not its `author`, so you'll also need to [set](https://git-scm.com/docs/git-commit#Documentation/git-commit.txt---authorltauthorgt) or [reset](https://git-scm.com/docs/git-commit#Documentation/git-commit.txt---reset-author) the author.
You know that you need to rebase all the way from the the [root commit](https://git-scm.com/docs/git-rebase#Documentation/git-rebase.txt---root).

Thankfully you just started the project so you can still [force push](https://git-scm.com/docs/git-push#Documentation/git-push.txt--f) without fear of messing up ([The Perils of Rebasing](https://git-scm.com/book/en/v2/Git-Branching-Rebasing)) someone elses local repo.

## Useful commands
- `git config --local user.name "my name"`
- `git config --local user.email "myemail@home.com"`
- `git rebase -i --root`
- `git commit --amend --author="my name <myemail@home.com>" --no-edit`
- `git commit --amend --reset-author --no-edit`
- `git rebase --continue`
- `git push --force`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Inspect the current authors and committers.

   ```bash
   git log --format='%h %an <%ae> | %cn <%ce> %s'
   ```

   All three commits are by `git-katas working bot <git-katas@workplace.com>`.

2. Set your own identity for this repository only.

   ```bash
   git config --local user.name "my name"
   git config --local user.email "myemail@home.com"
   ```

3. Rewrite every commit from the root, stopping at each one.

   ```bash
   git rebase -i --root
   ```

   In the editor, change `pick` to `edit` on all three lines, then save and close. Git stops at the first commit.

4. At each stop, reset the author and continue (repeat 3 times).

   ```bash
   git commit --amend --reset-author --no-edit
   git rebase --continue
   ```

   Or use an explicit author: `git commit --amend --author="my name <myemail@home.com>" --no-edit`. After the third `--continue` you will see `Successfully rebased and updated refs/heads/master`.

   Shortcut that does steps 3 and 4 in one command without the editor:

   ```bash
   git rebase --root --exec "git commit --amend --reset-author --no-edit"
   ```

5. Verify, then publish the rewritten history.

   ```bash
   git log --format='%h %an <%ae> | %cn <%ce> %s'   # your name everywhere, new hashes
   git status                                        # branch and origin/master have diverged
   git push --force-with-lease                       # or: git push --force
   git log --oneline --all                           # origin/master now matches master
   ```

</details>

