# Git Kata: Tagging of the commits
## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Motivation

[Tags](https://git-scm.com/book/en/v2/Git-Basics-Tagging) are convenient for
keeping track of commits that bump a version number. One way of using them is
together with branches, where we can tag commits in a branch if they bump the
version number, e.g., a branch called `version/1.1` can have the tags `1.1.1`,
`1.1.2` etc. Tags can also be used without branches.

There are two types of tags, annotated tags and unannotated tags. Annotated tags
can contain additional information, i.e., you could add some log output, in
addition to the name. Apart from annotated tags, you can create unannotated tags
that just have the name. In some cases, tags with no annotations work well,
because the tag name and the changes of the commit contain the necessary information.

## The task

For simplicity, we will just work with the master branch in this kata. A couple
of tags are already created.

1. See which tags that were created.
2. Make a new commit, and introduce a new annotated tag.
3. We made a couple of commits. Can you add a tag to an arbitrary commit?
4. The exercise repository contains an annotated tag. What's the message?
5. Maybe not all of the tags are needed. Delete some of them.

## Useful commands
- `git tag`
- `git tag -d <tag>`
- `git tag --list <pattern>`
- `git push --tags <branch>`
- `git rev-parse <tag>`
- `git show`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. `master` has two commits: "dummy commit" (lightweight tag `dummy`) and "adding more content to dummy.txt" (annotated tag `dummy2`).

1. See which tags exist:

   ```bash
   git tag
   git log --oneline --decorate
   ```

   You should see `dummy` and `dummy2`, each next to its commit.

2. Make a new commit and tag it with an annotated tag:

   ```bash
   echo "dummy3" > dummy.txt
   git commit -am "Third version of dummy.txt"
   git tag -a v1.0 -m "First release"
   git show v1.0
   ```

   `git show` prints `tag v1.0`, the tagger, the message, then the commit.

3. Tag an arbitrary (older) commit:

   ```bash
   git log --oneline
   git tag old-one HEAD~2          # or use a hash from the log
   git log --oneline --decorate
   ```

   `old-one` now sits on "dummy commit" next to `dummy`.

4. Read the message of the existing annotated tag:

   ```bash
   git show dummy2
   git tag -n
   git cat-file -t dummy2   # tag
   git cat-file -t dummy    # commit
   ```

   The message is "don't worry, be happy".

5. Delete tags you do not need:

   ```bash
   git tag -d dummy old-one
   git tag
   ```

   The commits are still in `git log`; only the names are gone.

</details>

