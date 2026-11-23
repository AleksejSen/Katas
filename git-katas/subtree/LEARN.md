# Learn: Git Katas: Subtree

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Subtree = copied files + merged history**: Unlike a submodule, the component's files are stored directly in the product repository. Anyone who clones `product` gets everything, no extra commands needed.
- **Prefix**: The folder (`component/`) where the other repository's root is placed. Git uses it to map paths between the two repositories when pulling and pushing.
- **Unrelated histories joined by a merge**: `subtree add` creates a merge commit whose second parent is the component's tip. That is why `git log --graph` shows two separate roots (`1st product commit`, `1st component commit`).
- **Splitting**: To give changes back, `subtree push`/`split` builds **new commits** that contain only the changes inside the prefix, with the prefix removed from the paths. Their ids differ from the product commits.
- **`--squash`**: Keeps product's history small by storing each upstream update as one squashed commit. Use it consistently for `add` and `pull`, either always or never.

## Commands

### `git remote add`

Saves a short name (`component`) for another repository's URL/path so you can fetch from and push to it by name.

```bash
git remote add component ../component/.git
```

### `git remote -v`

Lists remotes with their fetch and push URLs.

### `git subtree add`

Fetches `master` from the `component` remote and creates a merge commit that puts its files under the folder `component/`. The component's full history becomes part of product's history (unless `--squash`, which adds it as one squashed commit). Needs a clean working tree.

Variants: add `--squash`

```bash
git subtree add --prefix component component master
```

### `git subtree pull`

Fetches new commits from the component and merges them into the `component/` folder with a merge commit (an editor may open for the message).

Variants: `-m "msg"`, `--squash`

```bash
git subtree pull --prefix component component master
```

### `git subtree push`

Splits out the commits of product that touched `component/`, rewrites them as if `component/` were the root folder, and pushes the result to branch `patch` of the component remote.

```bash
git subtree push --prefix component component patch
```

### `git subtree split`

Does the "extract" part of `push` without pushing: creates a branch containing only the history of that folder. Useful to turn a folder into its own repository.

```bash
git subtree split --prefix component -b component-only
```

### `git log`

Shows the graph; after `subtree add` you see two root commits joined by a merge commit.

```bash
git log --graph --oneline --all
```

### `git branch`

Lists branches. After `subtree push` the component repo has a new `patch` branch.

```bash
git branch -a   # in
```

### `git merge` (in `component`)

Integrates the pushed patch into the component's `master`.

```bash
git merge patch
```

## Real-world use

- Use subtree to vendor a library into a project when consumers should get a single, self-contained repository, or use `git subtree split` to extract a folder of a monorepo into its own repository with its history.
- Prefer `--squash` when you only care about the upstream's current state, not its full history.
- `subtree push` creates new commits but never rewrites the upstream branch. Push to a new branch and let the upstream merge it, rather than forcing anything onto shared branches.
