# Git Kata: Git Diff Advance

## Setup

Run `source setup.sh` or `bash setup.sh` or `./setup.sh` (or `.\setup.ps1` in PowerShell)

## Tasks

### Objectives: We will explore how git diff looks from different directions, `word-diff`, `name-only`, and a practical use case other than just to see diff.

1. Current branch is `pipeline-improvement`. Use `git diff` to see how it is different from master.
2. Compare `git diff master` and `git diff master pipeline-improvement`.
3. Compare `git diff master pipeline-improvement` and `git diff pipeline-improvement master`. Notice what is being removed and added.
4. Include `--word-diff` with `git diff`. In addition to the default, word diff can also be used in different modes, i.e. `--word-diff=color`. See how it is different from normal diff.
5. Include `--name-only` option with `git diff` and see the result.
6. With `--name-only`, we get a list of changed files. This can be useful for example when we want to do selective compile/test of changed files instead of a full re-build, given that steps can be compiled/tested independently. In our exercise, there are 3 steps in a pipeline and an utilities file. Let's say we only want to test the pipelines because we're confident enough with the utils to not test them (naughty-list programmer). We can do something like this:

    `git diff --name-only master | grep '.pipeline' | xargs cat`

    This will:
    1. Get a list of the changed files
    2. Filter for only `.pipeline` files
    3. `cat`/test these files

## Relevant commands and options

- `git diff`
- `--word-diff`
- `--name-only`
- `grep`
- `xargs`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. `master` has "Initial commit" with `step1.pipeline`, `step2.pipeline`, `step3.pipeline`, `stepx.utils`. You are on `pipeline-improvement`, which has one extra commit changing `step1.pipeline`, `step3.pipeline` and `stepx.utils`.

1. Plain `git diff` versus diffing against `master`:

   ```bash
   git diff          # prints nothing: the working tree is clean
   git diff master   # shows the three changed files
   ```

2. Compare one-argument and two-argument forms:

   ```bash
   git diff master
   git diff master pipeline-improvement
   ```

   Same output here, because your working tree equals the tip of `pipeline-improvement`. If you had uncommitted edits, only the first would include them.

3. Reverse the direction:

   ```bash
   git diff master pipeline-improvement   # e.g. -Step 1 before changes / +Step 1 after improvement
   git diff pipeline-improvement master   # + and - are swapped
   ```

4. Word diff:

   ```bash
   git diff --word-diff master
   git diff --word-diff=color master
   ```

   For `step1.pipeline` you see `Step 1 [-before changes-]{+after improvement+}`: only the changed words are marked.

5. Only file names:

   ```bash
   git diff --name-only master
   ```

   Output: `step1.pipeline`, `step3.pipeline`, `stepx.utils` (`step2.pipeline` is unchanged).

6. Act only on changed pipeline files:

   ```bash
   git diff --name-only master | grep '.pipeline' | xargs cat
   ```

   Prints `Step 1 after improvement` and `Step 3 after changes`.

</details>

