# Detached head state

When a user ends up in a "detached head" state, this is a scary situation, but as we know, Git is not scary.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Run `git status` and `git log --oneline --graph --all` to see what is going on.
2. Restore normalcy in this repository by moving to `master`

Note that this task might seem more confusing if you did not run `setup.sh` in your terminal.

We want to have a branch called `the-beginning` that is made from the first commit with message `A`. 

3. Can you do this by first causing a detached head?

## Useful commands

- `git status`
- `git log --oneline --graph --all`
- `git checkout <ref>` or `git switch --detach <ref>`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git status` | | Tells you where `HEAD` is. In this kata it says `HEAD detached at <hash>` instead of `On branch master`. |
| `git log --oneline --graph --all` | | Shows all commits and where every branch and `HEAD` point. `--all` matters here, because plain `git log` only shows history up to the detached commit. |
| `git switch <branch>` | `git checkout <branch>` (older) | Attaches `HEAD` to a branch again and updates the working directory. Example: `git switch master` |
| `git switch --detach <ref>` | `git checkout <ref>` (older) | Checks out a specific commit, not a branch, which puts you in detached HEAD on purpose. Example: `git switch --detach HEAD~3` |
| `git switch -c <name>` | `git checkout -b <name>`, `git switch -c <name> <ref>` | Creates a new branch at the current commit (or at `<ref>`) and switches to it, which turns a detached HEAD back into a normal branch. Example: `git switch -c the-beginning` |
| `git branch <name> <ref>` | | Creates a branch at `<ref>` without switching to it. Example: `git branch the-beginning <hash-of-A>` |
| `HEAD~n` | `HEAD~3`, `master~3`, `HEAD^` | Relative references: `~3` means "go back three parents". Setup used `git checkout HEAD~3` to detach at commit A. |

## Concepts

- **HEAD is "where you are now".** Normally `HEAD` points at a branch (for example `HEAD -> master`), and the branch points at a commit. When you commit, the branch moves forward.
- **Detached HEAD** means `HEAD` points straight at a commit, not at a branch. It is not an error. You can look around, build and even commit, but no branch will move to include those new commits.
- **Commits made while detached can get lost.** Once you switch away, nothing refers to them (except the reflog for a while), and git may eventually garbage-collect them. Create a branch with `git switch -c <name>` if you want to keep them.
- **Branches are cheap.** Creating `the-beginning` just writes a new label pointing at commit A. No files are copied.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. See what is going on.

   ```bash
   git status                       # HEAD detached at <hash>
   git log --oneline --graph --all
   ```

   There are four commits, A, B, C and D. `master` points at D, while `HEAD` points at A (setup ran `git checkout HEAD~3`).

2. Restore normalcy by going back to `master`.

   ```bash
   git switch master                # or: git checkout master
   git status                       # On branch master
   ```

3. Create `the-beginning` from commit A by first detaching on purpose.

   ```bash
   git switch --detach master~3     # or: git checkout <hash-of-A>
   git status                       # HEAD detached at <hash-of-A>
   git switch -c the-beginning      # or: git checkout -b the-beginning
   git log --oneline --graph --all
   ```

   `the-beginning` now points at `A`, and `HEAD` is attached to it.

   Alternative without detaching: `git branch the-beginning master~3`.

4. Go back to `master` when you are done.

   ```bash
   git switch master
   ```

</details>

## Real-world use

- Inspecting an old version or a tag (`git switch --detach v1.0`), for example to reproduce a bug. `git bisect` also works in detached HEAD.
- If you made commits while detached and switched away, `git reflog` shows their hashes so you can rescue them with `git branch rescue <hash>`.
- Tip: read the message git prints when you detach. It tells you how to create a branch if you want to keep your work.
