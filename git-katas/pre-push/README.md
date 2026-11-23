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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

