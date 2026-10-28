# Git kata: Git hooks

Git hooks allows us to add functionality to Git by injected scripts in the control flow of Git.

In this case, we want to stop users from pushing to the `master` branch.

You can look in the `.git/hooks/` folder to see what hooks are available.

They are all named `*.sample` to prevent them from being executed.
## Setup

- run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

1. Put the `pre-push` hook into the hooks folder with the command `cp pre-push ./.git/hooks/pre-push`
2. What happens when you try to push to `master`?
3. What happens if you try to push to a different branch on the remote?
4. What happens if you switch the if / else blocks in `./.git/hooks/pre-push`?

## Commands explained

| Command | Important flags / variants | What it does |
| --- | --- | --- |
| `ls .git/hooks/` | – | Shows the sample hooks git creates in every new repository (`pre-commit.sample`, `pre-push.sample`, ...). A hook only runs when a file with the exact hook name (no `.sample`) exists and is executable. |
| `cp pre-push .git/hooks/pre-push` | `chmod +x .git/hooks/pre-push` | Installs the hook. Hooks are not part of the commits, they live only in your local `.git` folder. If git says the hook was ignored because it is not executable, run `chmod +x`. |
| `git push` | `git push origin <branch>`, `git push origin <local>:<remote>`, `-u` | Uploads commits to the remote. Before sending anything, git runs the `pre-push` hook; if the hook exits with a non-zero code, nothing is pushed. |
| `git push --no-verify` | – | Pushes **without** running the `pre-push` hook. That is why client-side hooks are a help, not a security control. |
| `git switch -c <branch>` | older: `git checkout -b <branch>` | Creates a new branch at `HEAD` and switches to it. |
| `git symbolic-ref HEAD` | `--short` | Prints the branch that `HEAD` points to, e.g. `refs/heads/master`. The hook script uses this. |
| `git branch -a` / `git ls-remote origin` | – | Lists local and remote-tracking branches / asks the remote which branches it really has. Useful to check whether a push reached the remote. |
| `git commit --allow-empty -m "<msg>"` | – | Creates a commit without changes. Handy to have something to push. |

## Concepts

- **Hooks are scripts git runs at certain moments**, such as `pre-commit`, `commit-msg`, `pre-push` (client side) or `pre-receive` (server side). They live in `.git/hooks/` (or a folder set with `core.hooksPath`).
- **Exit code decides.** For "pre" hooks, exit code `0` lets git continue; any other exit code stops the operation. The `echo` text is shown to the user.
- **What `pre-push` receives.** Git calls it with the remote name and URL as arguments, and writes one line per ref being pushed to its standard input: `<local ref> <local sha> <remote ref> <remote sha>`. The hook in this kata ignores that and only checks which branch you have **checked out**.
- **Consequence of this hook's logic:** while on `master`, every push is blocked, even `git push origin master:other`. On another branch, every push is allowed, even `git push origin feature:master`. A robust hook reads the `<remote ref>` from standard input instead.
- **Hooks are local and not shared.** Cloning a repository does not copy hooks, and anyone can skip them with `--no-verify`. To really protect `master`, use server-side protection (protected branches on GitHub/GitLab/Bitbucket, or a `pre-receive` hook).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

After `source setup.sh` you are in `exercise`, a clone of the bare repository `../remote`. It has one commit `Initial Commit` that is already pushed to `master`, and a copy of the `pre-push` script.

1. Look around.

    ```bash
    source setup.sh
    ls .git/hooks/
    cat pre-push
    git log --oneline --all
    ```

    Only `*.sample` files are in `.git/hooks/`. `master` and `origin/master` are on `Initial Commit`.

2. Install the hook.

    ```bash
    cp pre-push ./.git/hooks/pre-push
    chmod +x .git/hooks/pre-push     # only needed if it is not executable already
    ```

3. Try to push to `master`.

    ```bash
    git commit --allow-empty -m "Something to push"
    git push
    ```

    The hook prints `you can't push to master!` and git reports `error: failed to push some refs`. Nothing was sent.

4. Push to a different branch on the remote.

    ```bash
    git push origin master:other-branch
    ```

    Still blocked: the hook checks your **current** branch (`master`), not where you push to. Now try from another branch:

    ```bash
    git switch -c feature
    git push -u origin feature
    git ls-remote origin
    ```

    This works, and the remote now has `refs/heads/feature`. Note that `git push origin feature:master` from this branch would **also** be allowed and update `master` on the remote, which shows a weakness in this hook.

5. Switch the `if` / `else` blocks. Edit `.git/hooks/pre-push` so that the `exit 1` part runs when you are **not** on `master` and `exit 0` when you are, then try again:

    ```bash
    git push                    # on feature: now rejected
    git switch master
    git push                    # on master: now allowed
    ```

    The hook now only allows pushes while `master` is checked out.

6. Bonus: skip the hook.

    ```bash
    git push --no-verify
    ```

    The hook is not run at all.

</details>

## Real-world use

- Use client-side hooks to catch mistakes early: run tests or a linter in `pre-push`, check formatting in `pre-commit`, or check the message format in `commit-msg`. Tools like `pre-commit` or `husky` help to share hooks in a team via `core.hooksPath`.
- To really prevent pushes to `main`/`master`, enable branch protection on your git server. Client-side hooks can always be skipped.
- Safety: keep hooks fast and make the error message clear, otherwise people get used to running `--no-verify`.
