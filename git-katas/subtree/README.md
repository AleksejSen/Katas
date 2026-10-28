# Git Katas: Subtree

Subtree is a way to embed other git repository histories into your own by merging in the subtree history into yours. It also enables you to push patches to the subtree repository. This allows you to grab source change directly via merging histories, as well as _pushing_ them back.

This feature is useful if you decide that for instance a specific folder should be a repository on its own because other repositories/projects would need it.

## Setup

1. Run `./setup.sh`

> NOTE: If running setup.sh on windows, you can run into problems by sourcing the setup script. Instead, run `./setup.sh`, and the folders would be created correctly.

## Tasks

###  Add subtree

After running `. setup.sh` or `. ./setup.sh`, you'll have two repositories that we will use for this exercise.

INFO: You now have the following under the `excercise` directory:
* A `product` repository that contains the "product" history.
* A `component` repository that contains the "component" history.

Exercise
* Go to the `component` repository and run `git log` and notice the history.
* Go to the `product` repository and run `git log` and notice the history.
* Add the `component` repo as a remote reference: `git remote add component ../component/.git` ( optional, but good practice )
* Check the remotes using `git remote -v` and it should look like this:

```
$ git remote -v
component       ../component/.git (fetch)
component       ../component/.git (push)
```
* Add the `component` history to the this repository (`product`) under the directory `component`: `git subtree add --prefix component component master` . You should see something like this:
```
git fetch component master
warning: no common commits
remote: Enumerating objects: 3, done.
remote: Counting objects: 100% (3/3), done.
remote: Total 3 (delta 0), reused 0 (delta 0), pack-reused 0
Unpacking objects: 100% (3/3), 224 bytes | 18.00 KiB/s, done.
From ../component/
 * branch            master     -> FETCH_HEAD
 * [new branch]      master     -> component/master
Added dir 'component'
```
* Please explain what happend and what the result is. Consider running this command in both `product` and `component` repositories. `git log --graph --oneline --all
` and explain the common history and the newest commit in `product`.

### Pull in new commits from subtree
We have added the `component` subtree to the `component` directory also named a `prefix`in subtree terms. We now want add changes to the `component` and integrate them into the `product`

* Go to the `component` repository
* Make changes and commit them
* Go to the `product` repository and pull in the changes with this command: `git subtree pull --prefix component component master`
```
remote: Enumerating objects: 5, done.
remote: Counting objects: 100% (5/5), done.
remote: Total 3 (delta 0), reused 0 (delta 0), pack-reused 0
Unpacking objects: 100% (3/3), 276 bytes | 5.00 KiB/s, done.
From ../component/
 * branch            master     -> FETCH_HEAD
   99d28dd..a930ba9  master     -> component/master
Merge made by the 'recursive' strategy.
 component/component.h | 1 +
 1 file changed, 1 insertion(+)
```
* Please explain what happend and what the result is. Consider running this command in both `product` and `component` repositories.
  `git log --graph --oneline --all` and explain the common history and the newest commits in `product`.

### Modify component directory and push commits to component repository
We have updated `component` directory from the `component` repository. We now want to modify the `component` directory and deliver the changes to the `component` repository. NOTE: We push to a new branch.

* Go to the `product` repository.
* Go to the `component` directory and make changes and commit them.
* We want to deliver the changes just made to the `component` repository using this command: `git subtree push --prefix component component patch`.
```
git push using:  component patch
Enumerating objects: 5, done.
Counting objects: 100% (5/5), done.
Delta compression using up to 4 threads
Compressing objects: 100% (2/2), done.
Writing objects: 100% (3/3), 357 bytes | 357.00 KiB/s, done.
Total 3 (delta 0), reused 0 (delta 0), pack-reused 0
To ../component/.git
 * [new branch]      e6fb29fe9a6213a9806e86195c609ba0bfd94249 -> patch
```

* Please explain what happend and what the result is. Consider running this command in both `product` and `component` repositories.
  `git log --graph --oneline --all` and explain the common history and the newest commits in `product`.
* Why do we push to a new branch?
* How would you do it if you not owner nor collaborator on the `component` repository on for example GitHub?

## Useful commands

* `git log --graph --oneline --all`
* `git subtree add --prefix component component master`
* `git remote add component ../component/.git`
* `git subtree push --prefix <prefix/directory> <repo> <branch>`

## Run all the exercises as a script

Run all the above commands to see the commands and their results.
```
replay=true debug=true ./setup.sh
```

## Resources

We found some resources that may assist you in understanding this feature of Git better.

* https://github.com/git/git/blob/master/contrib/subtree/git-subtree.txt
* https://blog.developer.atlassian.com/the-power-of-git-subtree/

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git remote add` | `git remote add component ../component/.git` | Saves a short name (`component`) for another repository's URL/path so you can fetch from and push to it by name. |
| `git remote -v` | | Lists remotes with their fetch and push URLs. |
| `git subtree add` | `git subtree add --prefix component component master`, add `--squash` | Fetches `master` from the `component` remote and creates a merge commit that puts its files under the folder `component/`. The component's full history becomes part of product's history (unless `--squash`, which adds it as one squashed commit). Needs a clean working tree. |
| `git subtree pull` | `git subtree pull --prefix component component master`, `-m "msg"`, `--squash` | Fetches new commits from the component and merges them into the `component/` folder with a merge commit (an editor may open for the message). |
| `git subtree push` | `git subtree push --prefix component component patch` | Splits out the commits of product that touched `component/`, rewrites them as if `component/` were the root folder, and pushes the result to branch `patch` of the component remote. |
| `git subtree split` | `git subtree split --prefix component -b component-only` | Does the "extract" part of `push` without pushing: creates a branch containing only the history of that folder. Useful to turn a folder into its own repository. |
| `git log` | `git log --graph --oneline --all` | Shows the graph; after `subtree add` you see two root commits joined by a merge commit. |
| `git branch` | `git branch -a` (in `component`) | Lists branches. After `subtree push` the component repo has a new `patch` branch. |
| `git merge` (in `component`) | `git merge patch` | Integrates the pushed patch into the component's `master`. |

## Concepts

- **Subtree = copied files + merged history**: Unlike a submodule, the component's files are stored directly in the product repository. Anyone who clones `product` gets everything, no extra commands needed.
- **Prefix**: The folder (`component/`) where the other repository's root is placed. Git uses it to map paths between the two repositories when pulling and pushing.
- **Unrelated histories joined by a merge**: `subtree add` creates a merge commit whose second parent is the component's tip. That is why `git log --graph` shows two separate roots (`1st product commit`, `1st component commit`).
- **Splitting**: To give changes back, `subtree push`/`split` builds **new commits** that contain only the changes inside the prefix, with the prefix removed from the paths. Their ids differ from the product commits.
- **`--squash`**: Keeps product's history small by storing each upstream update as one squashed commit. Use it consistently for `add` and `pull`, either always or never.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

This kata's `setup.sh` calls `exit`, so run it with `./setup.sh` (sourcing it can close your terminal). Then go to the product repository:

```bash
./setup.sh
cd exercise/product
```

1. Look at both histories:

   ```bash
   git -C ../component log --oneline   # 1st component commit
   git log --oneline                   # 1st product commit
   ```

2. Add the component as a remote and as a subtree:

   ```bash
   git remote add component ../component/.git
   git remote -v
   git subtree add --prefix component component master
   ls component                        # component.h
   git log --graph --oneline --all
   ```

   You should see a merge commit `Add 'component/' from commit '<id>'` with two parents: `1st product commit` and `1st component commit`. `component/master` is the remote-tracking branch from the fetch.

3. Pull new upstream commits:

   ```bash
   cd ../component
   echo "2nd component commit" >> component.h
   git commit -am "2nd component commit"
   cd ../product
   git subtree pull --prefix component component master -m "Merge component changes"
   cat component/component.h           # contains the new line
   git log --graph --oneline --all
   ```

   A second merge commit now brings `2nd component commit` into product.

4. Change the component inside product and push it back:

   ```bash
   echo "change made in product" >> component/component.h
   git commit -am "Change component from product"
   git subtree push --prefix component component patch
   ```

   The output ends with `* [new branch] <id> -> patch`.

5. Look at the result in the component repository:

   ```bash
   cd ../component
   git branch                          # master and patch
   git log --graph --oneline --all     # patch = master + "Change component from product"
   git show patch --stat               # path is component.h, not component/component.h
   git merge patch                     # fast-forward master if you accept the change
   ```

   We push to a new branch because `master` is checked out in the non-bare `component` repository (Git refuses pushes to the checked-out branch), and because a separate branch lets the maintainer review the change first. Without write access on e.g. GitHub you would `git subtree push` to your **fork** and open a pull request.

</details>

## Real-world use

- Use subtree to vendor a library into a project when consumers should get a single, self-contained repository, or use `git subtree split` to extract a folder of a monorepo into its own repository with its history.
- Prefer `--squash` when you only care about the upstream's current state, not its full history.
- `subtree push` creates new commits but never rewrites the upstream branch. Push to a new branch and let the upstream merge it, rather than forcing anything onto shared branches.
