# Git Kata: Basic Staging

This kata will examine the staging area of git.

In git we are working with three different areas:

* The working directory where you are making your changes
* The staging area where all changes you have added through `git add` will stay
* The repository where every commit ends up, making your history. To put your staged changes in here you issue the `git commit` command.

A file can have changes both in the working directory and staging area at the same time.
These changes do not have to be the same.

We will also work with `git restore` to restore the staged changes of a file, and `git checkout` to return a file to a previous state.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You live in your own repository. There is a file called `file.txt`.

1. What's the content of `file.txt`?
2. Overwrite the content in `file.txt`: `echo 2 > file.txt` to change the state of your file in the working directory (or `sc file.txt '2'` in PowerShell)
3. What does `git diff` tell you?
4. What does `git diff --staged` tell you? why is this blank?
5. Run `git add file.txt` to stage your changes from the working directory.
6. What does `git diff` tell you?
7. What does `git diff --staged` tell you?
8. Overwrite the content in `file.txt`: `echo 3 > file.txt` to change the state of your file in the working directory (or `sc file.txt '3'` in PowerShell).
9. What does `git diff` tell you?
10. What does `git diff --staged` tell you?
11. Explain what is happening
12. Run `git status` and observe that `file.txt` are present twice in the output.
13. Run `git restore --staged file.txt` to unstage the change
14. What does `git status` tell you now?
15. Stage the change and make a commit
16. What does the log look like?
17. Overwrite the content in `file.txt`: `echo 4 > file.txt` (or `sc file.txt '4'` in PowerShell)
18. What is the content of `file.txt`?
19. What does `git status` tell us?
20. Run `git restore file.txt`
21. What is the content of `file.txt`?
22. What does `git status` tell us?

## Useful commands

- `git add`
- `git commit`
- `git commit -m "My lazy short commit message"`
- `git log`
- `git log -n 5`
- `git log --oneline`
- `git log --oneline --graph`
- `git restore --staged`

## Aliases

You can set up aliases as such:
`git config --global alias.lol 'log --oneline --graph --all'`
This might be useful to you.

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git diff` | `git diff`, `git diff file.txt` | Shows the changes in the **working directory** that are **not yet staged** (working directory compared to the staging area). Empty output means everything you changed is already staged (or nothing changed). |
| `git diff --staged` | also spelled `git diff --cached` | Shows the changes that are **staged** and will go into the next commit (staging area compared to the last commit, `HEAD`). |
| `git add <file>` | `git add file.txt` | Copies the current working-directory version of the file into the staging area. |
| `git status` | `git status`, `git status -s` | Summarises both diffs above: *Changes to be committed* (staged) and *Changes not staged for commit* (working directory). A file listed in both sections has different content in all three areas. |
| `git restore --staged <file>` | `git restore --staged file.txt`. Older equivalent: `git reset HEAD file.txt` | **Unstages** the file: the staging area copy is reset to the version in `HEAD`. Your working directory is **not** touched, so no work is lost. |
| `git restore <file>` | `git restore file.txt`. Older equivalent: `git checkout -- file.txt` | **Discards** unstaged changes: overwrites the working-directory file with the version from the staging area. This permanently throws away your uncommitted edits. |
| `git commit -m "msg"` | `git commit -m "3"` | Records the staging area as a new commit and moves the branch forward. |
| `git log` | `git log --oneline`, `git log -n 5`, `git log --oneline --graph` | Shows the commit history of the current branch. |
| `git config --global alias.<name>` | `git config --global alias.lol 'log --oneline --graph --all'` | Creates a shortcut, so `git lol` runs `git log --oneline --graph --all`. |

## Concepts

- **Three trees:** every file can exist in three versions at once: in `HEAD` (last commit), in the staging area (index), and in the working directory. `git diff` compares working directory vs index, `git diff --staged` compares index vs `HEAD`.
- **Why `git diff --staged` is empty at first:** right after `echo 2 > file.txt`, nothing has been staged, so the index still equals `HEAD`. Only the working directory differs.
- **Staging stores content, not a reference to the file:** after `git add` (content `2`) followed by `echo 3 > file.txt`, the index holds `2` and the working directory holds `3`. A commit at this point would record `2`.
- **Unstage vs discard:** `git restore --staged` is safe (it only changes the index), while `git restore` without `--staged` overwrites your working file and cannot be undone.
- **`git restore` restores from the index by default:** if nothing is staged, the index equals `HEAD`, so the file goes back to its last committed content.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `basic-staging/exercise` after `source setup.sh`. The setup created `file.txt` containing `1` and committed it with message `1`.

1. Inspect the file:

   ```bash
   cat file.txt          # 1
   ```

2. Change it in the working directory and compare the areas:

   ```bash
   echo 2 > file.txt
   git diff              # shows -1 +2
   git diff --staged     # empty: nothing staged yet
   ```

3. Stage the change and compare again:

   ```bash
   git add file.txt
   git diff              # empty: working dir == index
   git diff --staged     # shows -1 +2
   ```

4. Change the file once more:

   ```bash
   echo 3 > file.txt
   git diff              # shows -2 +3 (index vs working dir)
   git diff --staged     # still shows -1 +2 (HEAD vs index)
   git status
   ```

   `file.txt` appears twice in `git status`: once under *Changes to be committed* (the `2`) and once under *Changes not staged for commit* (the `3`).

5. Unstage:

   ```bash
   git restore --staged file.txt
   git status
   ```

   `file.txt` is now only listed as *not staged*, and it still contains `3`. The staged `2` is gone from the index, but your file is untouched.

6. Stage and commit, then look at the log:

   ```bash
   git add file.txt
   git commit -m "3"
   git log --oneline     # two commits: "3" on top of "1"
   ```

7. Make a change you want to throw away, then throw it away:

   ```bash
   echo 4 > file.txt
   cat file.txt          # 4
   git status            # modified, not staged
   git restore file.txt
   cat file.txt          # 3
   git status            # nothing to commit, working tree clean
   ```

</details>

## Real-world use

- Before committing, run `git diff --staged` to review exactly what will go into the commit, and `git diff` to see what you are leaving out.
- Accidentally staged a file (for example a config file with secrets)? `git restore --staged <file>` takes it out of the next commit without losing your edits.
- Be careful with `git restore <file>` (and `git checkout -- <file>`): uncommitted changes it discards cannot be recovered. If unsure, use `git stash` instead so you can get them back.
