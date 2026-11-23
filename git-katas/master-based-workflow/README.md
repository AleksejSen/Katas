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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

