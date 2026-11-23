# Learn: Git hooks

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Hooks are scripts git runs at certain moments**, such as `pre-commit`, `commit-msg`, `pre-push` (client side) or `pre-receive` (server side). They live in `.git/hooks/` (or a folder set with `core.hooksPath`).
- **Exit code decides.** For "pre" hooks, exit code `0` lets git continue; any other exit code stops the operation. The `echo` text is shown to the user.
- **What `pre-push` receives.** Git calls it with the remote name and URL as arguments, and writes one line per ref being pushed to its standard input: `<local ref> <local sha> <remote ref> <remote sha>`. The hook in this kata ignores that and only checks which branch you have **checked out**.
- **Consequence of this hook's logic:** while on `master`, every push is blocked, even `git push origin master:other`. On another branch, every push is allowed, even `git push origin feature:master`. A robust hook reads the `<remote ref>` from standard input instead.
- **Hooks are local and not shared.** Cloning a repository does not copy hooks, and anyone can skip them with `--no-verify`. To really protect `master`, use server-side protection (protected branches on GitHub/GitLab/Bitbucket, or a `pre-receive` hook).

## Commands

### `ls .git/hooks/`

Shows the sample hooks git creates in every new repository (`pre-commit.sample`, `pre-push.sample`, ...). A hook only runs when a file with the exact hook name (no `.sample`) exists and is executable.

Variants: –

### `cp pre-push .git/hooks/pre-push`

Installs the hook. Hooks are not part of the commits, they live only in your local `.git` folder. If git says the hook was ignored because it is not executable, run `chmod +x`.

Variants: `chmod +x .git/hooks/pre-push`

### `git push`

Uploads commits to the remote. Before sending anything, git runs the `pre-push` hook; if the hook exits with a non-zero code, nothing is pushed.

Variants: `-u`

```bash
git push origin <branch>
git push origin <local>:<remote>
```

### `git push --no-verify`

Pushes **without** running the `pre-push` hook. That is why client-side hooks are a help, not a security control.

Variants: –

### `git switch -c <branch>`

Creates a new branch at `HEAD` and switches to it.

```bash
git checkout -b <branch>   # older
```

### `git symbolic-ref HEAD`

Prints the branch that `HEAD` points to, e.g. `refs/heads/master`. The hook script uses this.

Variants: `--short`

### `git branch -a` / `git ls-remote origin`

Lists local and remote-tracking branches / asks the remote which branches it really has. Useful to check whether a push reached the remote.

Variants: –

### `git commit --allow-empty -m "<msg>"`

Creates a commit without changes. Handy to have something to push.

Variants: –

## Real-world use

- Use client-side hooks to catch mistakes early: run tests or a linter in `pre-push`, check formatting in `pre-commit`, or check the message format in `commit-msg`. Tools like `pre-commit` or `husky` help to share hooks in a team via `core.hooksPath`.
- To really prevent pushes to `main`/`master`, enable branch protection on your git server. Client-side hooks can always be skipped.
- Safety: keep hooks fast and make the error message clear, otherwise people get used to running `--no-verify`.
