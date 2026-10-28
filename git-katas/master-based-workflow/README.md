# Master based workflow

In this kata we will practice the workflow commonly known as "master based workflow". It is sometimes called Centralized workflow or simplified workflow. Collaboration works by pushing to and pulling from the master branch. This workflow is good for simple projects, or solo projects.

We will work with a fake remote repository, that serves as a standin for one hosted by a service like GitHub or Bitbucket.

## Setup

Run `source setup.sh` (or `.\setup.ps1` in PowerShell) to setup the exercise.

## Task

1. Get a local instance of the remote by running the command `git clone fake-remote-repository local-repo`
2. Change to the local repository with the command `cd local-repo`
3. Add a line of text to `README.md`
4. Commit the change 
5. Run `git status` and notice how your local master branch relates to the remote master branch
6. Push the change to the remote using the command `git push`
7. Run `git status` to see that you are up-to-date
8. Add another line of text to `README.md`
9. Commit the change
10. Run the command `../fitzgerald-pushes-before-we-do.sh` (or `..\fitzgerald-pushes-before-we-do.ps1` in PowerShell) to simulate a collaborator delivering changes to the fake remote
11. Push your change. Notice that they are rejected by the remote
12. Run the command `git fetch` to retrieve the changes from the fake remote
13. Run `git status` to see how your `master` branch and the remote `master` branch have diverged
14. Run `git merge origin/master` to apply the changes from the fake remote to your master branch
15. Run `git status` to see the how the local and remote master branches relate
16. Run `git log --all --oneline --graph` to see the merge commit on the master branch
17. Run `git push` to deliver your changes to the fake-remote
18. Run `git status` to see that your `master` branch is up-to-date and has no undelivered changes

## Relevant commands

- `git push`
- `git fetch`
- `git merge`
- `git log --oneline --graph --all`
- `git clone`

## Commands explained

| Command | Important flags / variants | What it does |
| --- | --- | --- |
| `git clone <url-or-path> [<dir>]` | – | Copies a whole repository (all commits and branches) into a new directory, checks out the default branch and saves the source as the remote called `origin`. Example: `git clone fake-remote-repository local-repo`. |
| `git add <file>` / `git commit` | `git commit -m "<msg>"`, `git commit -am "<msg>"` | `git add` stages a change; `git commit` saves the staged changes as a new commit on the current branch. `-a` stages all modified tracked files for you. |
| `git status` | – | Besides showing changed files, it compares your branch with its upstream (`origin/master`) as last known locally: "ahead by N", "behind by N", "diverged" or "up to date". It does **not** contact the remote. |
| `git push` | `git push origin master`, `-u` sets upstream | Uploads your new commits to the remote and moves the remote branch. It is **rejected** if the remote branch has commits you don't have, because that would not be a fast-forward. |
| `git fetch` | `git fetch origin` | Downloads new commits from the remote and updates the remote-tracking branches (`origin/master`). It does **not** touch your local branches or working directory. |
| `git merge origin/master` | `--no-edit` | Merges the fetched remote branch into your current branch. Here both sides have new commits, so git creates a merge commit. |
| `git pull` | `git pull --rebase` | Shortcut for `git fetch` followed by `git merge` (or `git rebase` with `--rebase`). |
| `git log --oneline --graph --all` | – | Shows local and remote-tracking branches together, so you can see how `master` and `origin/master` relate. |
| `git remote -v` | – | Lists the remotes and their URLs. After cloning you see `origin` pointing at `fake-remote-repository`. |

## Concepts

- **Remote and `origin`.** A remote is another copy of the repository that you push to and fetch from. `git clone` names it `origin` by default. Here the "remote" is just a folder (`fake-remote-repository`) next to your clone.
- **Remote-tracking branches.** `origin/master` is your local, read-only snapshot of where `master` was on the remote the last time you talked to it (clone, fetch, pull or push). `git status` compares against this snapshot, so run `git fetch` to update it.
- **Ahead, behind, diverged.** Ahead = you have commits the remote doesn't have. Behind = the remote has commits you don't have. Diverged = both, which is what happens when Fitzgerald pushes before you.
- **Push only fast-forwards.** By default, a push is accepted only if the remote branch is an ancestor of what you push (a fast-forward). If someone else pushed first, you must integrate their work (merge or rebase) before you push.
- **Master based (centralized) workflow.** Everyone commits on `master` and pushes to the same `master` on the shared remote. Simple, but you integrate other people's work often, usually with fetch + merge (or pull).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

After `source setup.sh` you are in the `exercise` folder. It contains `fake-remote-repository` (a repo with one commit, `Add README.md`) and the script `fitzgerald-pushes-before-we-do.sh`.

1. Clone the remote and go into the clone.

    ```bash
    source setup.sh
    git clone fake-remote-repository local-repo
    cd local-repo
    git remote -v
    git log --oneline --all
    ```

    You see `master` and `origin/master` both on `Add README.md`.

2. Make a change and commit it.

    ```bash
    echo "My first line" >> README.md
    git add README.md
    git commit -m "Add a line to README"
    git status
    ```

    `git status` says `Your branch is ahead of 'origin/master' by 1 commit.`

3. Push and check again.

    ```bash
    git push
    git status
    ```

    Now it says `Your branch is up to date with 'origin/master'.`

4. Make another commit.

    ```bash
    echo "My second line" >> README.md
    git commit -am "Add another line to README"
    ```

5. Simulate a colleague pushing first.

    ```bash
    ../fitzgerald-pushes-before-we-do.sh
    # if you get "Permission denied": bash ../fitzgerald-pushes-before-we-do.sh
    ```

    This adds a commit `Fitz made this` (file `fitz-was-here.md`) directly to `master` in `fake-remote-repository`.

6. Try to push.

    ```bash
    git push
    ```

    It is rejected: `! [rejected] master -> master (fetch first)`. The remote has a commit you don't have.

7. Fetch and look at the situation.

    ```bash
    git fetch
    git status
    git log --oneline --graph --all
    ```

    `git status` says `Your branch and 'origin/master' have diverged, and have 1 and 1 different commits each`. The graph shows your commit and `Fitz made this` both on top of your first commit.

8. Merge the remote changes.

    ```bash
    git merge origin/master
    ```

    An editor opens with the message `Merge remote-tracking branch 'origin/master'`; save and close it. There is no conflict, because Fitzgerald changed a different file.

9. Check the state and the graph.

    ```bash
    git status                          # ahead of 'origin/master' by 2 commits
    git log --all --oneline --graph
    ```

    You see the merge commit with two parents: your commit and `Fitz made this`.

10. Push and confirm.

    ```bash
    git push
    git status
    ```

    The push works now (it is a fast-forward for the remote), and `git status` says `up to date with 'origin/master'`.

</details>

## Real-world use

- This is how many small teams and solo projects work: commit on `main`/`master`, `git pull` (fetch + merge) before you push, and push often to keep conflicts small.
- `git pull --rebase` (or `git config --global pull.rebase true`) replays your local commits on top of the remote ones instead of making a merge commit, which keeps history linear.
- Safety: when a push is rejected, never "fix" it with `git push --force`, it would delete your colleague's commits from the remote. Fetch and integrate their work instead. If you really must overwrite, use `git push --force-with-lease`, which refuses when the remote has commits you haven't seen.
