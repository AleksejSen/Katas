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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

