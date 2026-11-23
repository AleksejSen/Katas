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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

