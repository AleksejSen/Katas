# Git Kata: Basic Cherry Pick

In this task we want have two branches, master and feature. We have worked and progressed on both branches seperately. However, there are a few changes on the feature branch that we want to take and add onto the master branch. Without getting the entire changeset from the feature branch.

Git has functionality for this "take-just-these-changes" and it is called `cherry-pick`.
You tell Git which commits you would like to cherry pick and Git will add those commits onto your branch's commit history.

Git can cherry pick either a single commit or a range of commits from a branch.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task


We currently have this git history in our exercise repository :

    A - B - C - D         master
          \
            E - F - G - H feature

As you can see the `feature` branch and the `master` branch have progressed with different commits. We want to cherry pick the commits F and G and add them onto the master branch, so that our Git history looks like this:

    A - B - C - D - F - G master
          \
            E - F - G - H feature

1. Use `git log --oneline --graph --all` to look at the history
2. Use `cat` to view the content of `names.txt`. This file is changed in commit F
3. Use `cat` to view the content of `sentence.txt`. This file is changed in commit G
4. Use `git cherry-pick <commit_hash_F>` to cherry pick just the F commit onto your branch
5. Use `git log --oneline` to see the change to the history and that commit F should now be the newest commit on the master branch
6. Use `cat` to view the content of `names.txt` look how it has now changed!
7. Use `git reset --hard HEAD^` to delete that cherry picking from the history so that we can now try again and cherry pick a range of commits
8. Use `git log --oneline --graph` to check the the cherry picked commit is now removed from the branch
9. We are now essentially back to where we began, now use `git cherry-pick <commit_hash_F>^..<commit_hash_G>` to cherry pick the range of commits from F to G (the two commits). Pay close attention and do not forget the caret `^` symbol after the first commit hash (see the section *Useful Note* below to understand why this is needed)
10. Use `git log --oneline --graph` to view the history
11. Use `cat` to view the contents of `names.txt` and `sentence.txt` look how they have changed!
12. How many commits were added due to the cherry pick?

## Useful Note

When using range of commits with the cherry pick command, the first commit hash specified for the oldest (left side of the range) is not actually included in the cherry pick, as in that commit is excluded but all others between and including the newest commit are.

So to bypass this issue it is useful to use the caret `^` after the first commit hash to tell Git that you want the commit BEFORE this commit, therefore including it in the cherry pick process.

For example

    git cherry-pick ABCD..EFGH

would not include the commit ABCD, instead you should add a caret symbol to the end of the ABCD to tell git to include it, like this:

    git cherry-pick ABCD^..EFGH

Reference: https://www.tollmanz.com/git-cherry-pick-range/
Reference: https://git-scm.com/docs/git-cherry-pick

## Useful commands
- `git cherry-pick <ref>`
- `git reset --hard <ref>`
- `git log --oneline --graph --all`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log` | `--oneline`, `--graph`, `--all` | Shows commit history. `--oneline` prints one short line per commit, `--graph` draws the branch lines, `--all` includes every branch, not just the one you are on. Example: `git log --oneline --graph --all` |
| `git cherry-pick <commit>` | `git cherry-pick <hash>` | Takes the changes introduced by one commit and replays them as a **new** commit on top of your current branch (`HEAD`). The new commit has the same message and content change but a new hash, because it has a different parent. Example: `git cherry-pick 1a2b3c4` |
| `git cherry-pick <from>^..<to>` | `A..B`, `A^..B` | Cherry-picks a range of commits, oldest first. `A..B` means "commits reachable from B but not from A", so A itself is excluded. Writing `A^..B` starts from A's parent so A is included. Example: `git cherry-pick 1a2b3c4^..5d6e7f8` |
| `git cherry-pick --continue` / `--abort` | | If a cherry-pick hits a conflict, fix the files, `git add` them and run `--continue`, or run `--abort` to go back to how things were before. |
| `git reset --hard <ref>` | `HEAD^`, `HEAD~1`, `<hash>` | Moves the current branch to `<ref>` and makes the staging area and working directory match it exactly. Commits after `<ref>` are no longer on the branch, and uncommitted changes are thrown away. Example: `git reset --hard HEAD^` |
| `cat <file>` | | Not a git command. It prints a file's contents so you can see what a commit changed. Example: `cat names.txt` |

## Concepts

- **Cherry-picking copies a change, not a commit.** Git works out the diff that a commit introduced compared with its parent and applies that diff to your current branch, making a brand-new commit with a new hash. The original commit on `feature` stays where it is.
- **Commit hashes depend on their parent.** The cherry-picked F on `master` has a different hash from F on `feature`, even though the change and message are the same, because its parent is different (D instead of E).
- **Range notation `A..B`** means "everything reachable from B that is not reachable from A". The left side is therefore *excluded*, which is why `F^..G` (F's parent up to G) is needed to include F.
- **`HEAD^` / `HEAD~1`** means "the parent of the commit HEAD points to". It is a handy relative reference that saves you copying hashes.
- **`reset --hard` moves the branch pointer.** It is a quick way to undo local commits that you have not shared yet, but it also throws away uncommitted work, so use it carefully.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the starting history. You are on `master`.

   ```bash
   git log --oneline --graph --all
   ```

   You should see two lines of development that split after `Commit B`: `master` has C and D, and `feature` has E, F, G and H. Note the short hashes of `Commit F` and `Commit G`.

2. Look at the files before picking anything.

   ```bash
   cat names.txt      # Ben, Tom, Sally
   cat sentence.txt   # This is a lovely sentence
   ```

3. Cherry-pick only commit F (use your own hash).

   ```bash
   git cherry-pick <hash-of-F>
   git log --oneline
   cat names.txt
   ```

   `Commit F` is now the newest commit on `master`, with a new hash. `names.txt` now also contains Craig, Jodie and Nathan.

4. Undo that cherry-pick so you can try a range instead.

   ```bash
   git reset --hard HEAD^
   git log --oneline --graph
   ```

   `master` ends at `Commit D` again.

5. Cherry-pick the range F to G. The `^` makes sure F is included.

   ```bash
   git cherry-pick <hash-of-F>^..<hash-of-G>
   git log --oneline --graph
   cat names.txt sentence.txt
   ```

   `master` now reads A, B, C, D, F, G. **Two** commits were added. `sentence.txt` has gained the line "Finally I think this is probably the last sentence to add".

   Tip: instead of copying hashes you can let git find them, for example `git log --oneline feature` or `git cherry-pick feature~2^..feature~1` (`feature~1` is G and `feature~2` is F).

</details>

## Real-world use

- Backporting a bug fix: a fix was committed on a development branch and you need just that commit on a release or `main` branch, without merging everything else.
- Rescuing a single good commit from an abandoned or experimental branch.
- Safety tip: cherry-picking creates duplicate changes with different hashes. If the source branch is merged later, git usually handles this fine, but conflicts can appear. Prefer merging when you need *all* of a branch's changes. Only `reset --hard` away commits you have not pushed yet.
