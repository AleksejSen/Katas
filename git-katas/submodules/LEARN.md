# Learn: Git Katas: Submodules

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Superproject and gitlink**: The superproject (`product`) does not store the submodule's files. It stores a pointer (mode `160000`, a "gitlink") to one commit of the submodule, plus the URL in `.gitmodules`.
- **Pinned versions**: A submodule never follows its upstream automatically. New commits in `component` are invisible to `product` until someone updates the submodule checkout **and** commits the new pointer in `product`.
- **Two independent repositories**: Inside `include` you have a full repository with its own history, branches and remote. Commits made there must be pushed to the submodule's remote; committing in the superproject only stores the pointer.
- **Detached HEAD in submodules**: `git submodule update` checks out a specific commit, not a branch. Before making changes inside a submodule, `git switch master` (or the right branch) so your commits are not lost.
- **`update` vs. `update --remote`**: `update` = "give me what the superproject recorded". `update --remote` = "give me the newest upstream commit" (which you then commit in the superproject).

## Commands

### `git submodule add`

Clones the repository into the folder `include`, creates/updates `.gitmodules` (path + URL) and stages both `.gitmodules` and a special *gitlink* entry for `include` that records one exact commit. A relative URL like `../remote` is resolved against the superproject's own remote URL, or against the superproject folder if it has no remote.

```bash
git submodule add ../remote include
```

### `git status` / `git diff`

In the superproject a submodule shows up as **one entry**. `git diff` shows `-Subproject commit <old>` / `+Subproject commit <new>`. `--submodule` (or `--submodule=log`) lists the submodule commits between the two ids instead.

```bash
git diff --staged
git diff --submodule
```

### `git commit` (in the superproject)

Records the submodule's current commit id in the superproject's history. Changing the submodule's checkout is not "saved" until you commit this in the superproject.

```bash
git commit -m "Add component submodule"
```

### `git pull` / `git push` (inside `include`)

Inside the submodule folder you are in a normal, independent Git repository with its own remote (`../remote`).

```bash
cd include && git pull
```

### `git submodule foreach`

Runs a shell command in every submodule.

```bash
git submodule foreach 'git status'
```

### `git clone`

A plain clone only creates an **empty** `include` folder. `--recurse-submodules` clones and checks out submodules in one step.

```bash
git clone product product_alpha
git clone --recurse-submodules ...
```

### `git submodule init`

Copies submodule URLs from `.gitmodules` into `.git/config`. Does not download anything yet.

```bash
git submodule init
```

### `git submodule update`

Without options: clones if needed and checks out the **commit recorded in the superproject** (detached `HEAD` in the submodule). `--init` does `init` first. `--remote` instead fetches and checks out the **latest commit of the submodule's remote branch**, which leaves the superproject with a modified submodule to commit.

```bash
git submodule update
git submodule update --init
git submodule update --remote
```

### `git submodule status`

Shows the checked-out commit of each submodule. Prefix `-` = not initialized, `+` = checked-out commit differs from the one recorded in the superproject, ` ` = matches.

```bash
git submodule status
```

### `git log -p --submodule`

History of the superproject, with submodule changes shown as lists of commits.

```bash
git log -p --submodule
```

### `git -c protocol.file.allow=always`

Since Git 2.38.1, cloning submodules from a local path is blocked for security reasons (`fatal: transport 'file' not allowed`). This one-off option allows it for one command. Needed for `add` and `update` in this kata.

```bash
git -c protocol.file.allow=always submodule add ../remote include
```

## Real-world use

- Use submodules to include a shared library or vendor dependency at an exact, reviewed version. Clone such projects with `git clone --recurse-submodules` and after pulling run `git submodule update --init --recursive` (or set `git config submodule.recurse true`).
- Always push the submodule commit **before** pushing the superproject commit that points to it, otherwise others get an error like `upload-pack: not our ref` or `did not contain <commit>` when they update. `git push --recurse-submodules=check` (or `on-demand`) helps.
- Only use `protocol.file.allow=always` for local exercises like this one. Normal submodules use `https://` or `ssh://` URLs and do not need it.
