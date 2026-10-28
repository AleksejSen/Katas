# Git Katas: Submodules

Submodules are a way to embed other git repositories into your own, retaining a pointer to its `origin`.
This allows you to grab source changes directly, as well as _pushing_ them back.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

> NOTE: If running setup.sh on windows, you can run into problems by sourcing the setup script. Instead, run `./setup.sh`, and the folders would be created correctly.

## The task

After running the setup script, you'll be left with three repositories inside the `exercise` folder.

* A `remote` repository. This is the "remote" repository that would normally exist on your preferred Git repository host, e.g. github.com.
* A `component` repository cloned from `remote`.
* A `product` repository.

Go to the `product` repository.

1. Add component as a submodule of product by running `git submodule add ../remote include`.
2. What does your working directory look like?
3. Does `git status` look like you expect?
4. What if you cd to `include`?
5. Run `git diff --staged` in `product`. Where can you find the commit id shown in the `+Subproject commit ...` line?
6. Commit the changes on the `product` repository.

   Go to the `component` repository.

7. Does it know that it is used as a submodule?
8. Make a change to the `component` repository and `git commit` and `git push` it.

   Go to the `product` repository.

9. Does `git status` or `git submodule foreach 'git status'` tell you anything about this new commit?
10. Go to the `include` directory and `git pull` the latest version.
11. Verify that the change from the `component` repository is available in `include`.
12. Go to the `product` directory. What is the status now in your product repository? Also examine with `git diff`.
13. Go to your `include` folder. Make a change and `push` it back to its origin.

    Go to the `exercise` directory. We will make a clone of product to illustrate how submodules in a clone must be initialized.

14. Run `git clone product product_alpha`.
15. Go to `product_alpha` directory, how does your working directory look, what does the log say and what is in the `include` directory?
16. Run `git submodule init`, what does your `include` dir look like?
17. Run `git submodule update`, what does your `include` dir look like now?
    (* Note: you can combine the previous two steps by doing `git submodule update --init`)
18. Is the latest change from `component` available in include?

    Go to the `product` repository.

19. Commit the changes on the `product` repository. Please forget to push the changes for now ;-)

    Go to the `product_alpha` repository. We'll ensure that we have the latest changes from product.

20. Run `git submodule update`.
21. Is the latest change from `component` available in `include`?
22. Examine the output of `git submodule status`. Compare the commit id with the `component` repository.
23. Run `git submodule update --remote`.
24. Is the latest change from `component` available in include?
25. Examine the output of `git submodule status`. Compare the commit id with the `component` repository.

As a bonus exercise, try to draw out this entire exercise on paper!

## Useful commands

```shell
git diff [--cached] --submodule
git log -p --submodule
```

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git submodule add` | `git submodule add ../remote include` | Clones the repository into the folder `include`, creates/updates `.gitmodules` (path + URL) and stages both `.gitmodules` and a special *gitlink* entry for `include` that records one exact commit. A relative URL like `../remote` is resolved against the superproject's own remote URL, or against the superproject folder if it has no remote. |
| `git status` / `git diff` | `git diff --staged`, `git diff --submodule` | In the superproject a submodule shows up as **one entry**. `git diff` shows `-Subproject commit <old>` / `+Subproject commit <new>`. `--submodule` (or `--submodule=log`) lists the submodule commits between the two ids instead. |
| `git commit` (in the superproject) | `git commit -m "Add component submodule"` | Records the submodule's current commit id in the superproject's history. Changing the submodule's checkout is not "saved" until you commit this in the superproject. |
| `git pull` / `git push` (inside `include`) | `cd include && git pull` | Inside the submodule folder you are in a normal, independent Git repository with its own remote (`../remote`). |
| `git submodule foreach` | `git submodule foreach 'git status'` | Runs a shell command in every submodule. |
| `git clone` | `git clone product product_alpha`, `git clone --recurse-submodules ...` | A plain clone only creates an **empty** `include` folder. `--recurse-submodules` clones and checks out submodules in one step. |
| `git submodule init` | `git submodule init` | Copies submodule URLs from `.gitmodules` into `.git/config`. Does not download anything yet. |
| `git submodule update` | `git submodule update`, `git submodule update --init`, `git submodule update --remote` | Without options: clones if needed and checks out the **commit recorded in the superproject** (detached `HEAD` in the submodule). `--init` does `init` first. `--remote` instead fetches and checks out the **latest commit of the submodule's remote branch**, which leaves the superproject with a modified submodule to commit. |
| `git submodule status` | `git submodule status` | Shows the checked-out commit of each submodule. Prefix `-` = not initialized, `+` = checked-out commit differs from the one recorded in the superproject, ` ` = matches. |
| `git log -p --submodule` | `git log -p --submodule` | History of the superproject, with submodule changes shown as lists of commits. |
| `git -c protocol.file.allow=always` | `git -c protocol.file.allow=always submodule add ../remote include` | Since Git 2.38.1, cloning submodules from a local path is blocked for security reasons (`fatal: transport 'file' not allowed`). This one-off option allows it for one command. Needed for `add` and `update` in this kata. |

## Concepts

- **Superproject and gitlink**: The superproject (`product`) does not store the submodule's files. It stores a pointer (mode `160000`, a "gitlink") to one commit of the submodule, plus the URL in `.gitmodules`.
- **Pinned versions**: A submodule never follows its upstream automatically. New commits in `component` are invisible to `product` until someone updates the submodule checkout **and** commits the new pointer in `product`.
- **Two independent repositories**: Inside `include` you have a full repository with its own history, branches and remote. Commits made there must be pushed to the submodule's remote; committing in the superproject only stores the pointer.
- **Detached HEAD in submodules**: `git submodule update` checks out a specific commit, not a branch. Before making changes inside a submodule, `git switch master` (or the right branch) so your commits are not lost.
- **`update` vs. `update --remote`**: `update` = "give me what the superproject recorded". `update --remote` = "give me the newest upstream commit" (which you then commit in the superproject).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

After `source setup.sh` you are in `submodules/exercise`, which contains `remote` (bare), `component` (a clone of remote with one commit) and `product` (one commit, no remote).

1. Add the submodule (steps 1-6):

   ```bash
   cd product
   git -c protocol.file.allow=always submodule add ../remote include
   ls -a; ls include               # .gitmodules and include/component.h
   git status                      # new file: .gitmodules, new file: include
   cd include && git log --oneline && cd ..   # the component history
   git diff --staged               # +Subproject commit <id>
   git -C include rev-parse HEAD   # the same id
   git commit -m "Add component as submodule"
   ```

2. Change the component (steps 7-8):

   ```bash
   cd ../component
   git status                      # nothing here knows about product
   echo "int answer = 42;" >> component.h
   git commit -am "Add answer to component"
   git push
   ```

3. Update the submodule in product (steps 9-12):

   ```bash
   cd ../product
   git status                      # clean: product does not know about the new commit
   git submodule foreach 'git status'
   cd include
   git pull
   cat component.h                 # the new line is there
   cd ..
   git status                      # modified: include (new commits)
   git diff                        # -Subproject commit <old> / +Subproject commit <new>
   git diff --submodule            # lists "Add answer to component"
   ```

4. Change the component from inside product (step 13):

   ```bash
   cd include
   git switch master               # make sure you are on a branch
   echo "// edited from product" >> component.h
   git commit -am "Edit component from product"
   git push
   cd ..
   ```

5. Clone the superproject (steps 14-18):

   ```bash
   cd ..
   git clone product product_alpha
   cd product_alpha
   ls include                      # empty folder
   git submodule status            # -<id> include  (not initialized)
   git submodule init              # URL copied to .git/config, include still empty
   git -c protocol.file.allow=always submodule update
   ls include                      # files are there, at the commit product last committed
   ```

   The latest change is **not** there: `product` has not committed the new pointer yet.

6. Commit the pointer in product and update the clone (steps 19-25):

   ```bash
   cd ../product
   git add include
   git commit -m "Update component submodule"
   cd ../product_alpha
   git -c protocol.file.allow=always submodule update
   git submodule status            # still the old commit: product_alpha has not pulled product
   git -c protocol.file.allow=always submodule update --remote
   git submodule status            # +<newest id> include: now the latest component commit
   git status                      # modified: include, product_alpha now differs from what it recorded
   ```

   Compare with `git -C ../component log --oneline -1` (after a `git -C ../component pull`). To get the pointer the "normal" way you would run `git pull` in `product_alpha` and then `git submodule update`.

</details>

## Real-world use

- Use submodules to include a shared library or vendor dependency at an exact, reviewed version. Clone such projects with `git clone --recurse-submodules` and after pulling run `git submodule update --init --recursive` (or set `git config submodule.recurse true`).
- Always push the submodule commit **before** pushing the superproject commit that points to it, otherwise others get an error like `upload-pack: not our ref` or `did not contain <commit>` when they update. `git push --recurse-submodules=check` (or `on-demand`) helps.
- Only use `protocol.file.allow=always` for local exercises like this one. Normal submodules use `https://` or `ssh://` URLs and do not need it.
