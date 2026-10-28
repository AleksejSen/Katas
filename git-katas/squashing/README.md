# Squash commits

In this kata I would like to clean up my history a bit.

The five newest commits all tinker with file.txt which obviously contains my feature.

I would like these commits to be squashed into a single commit!

While you are at it I would really like the ugly `\n` characters inside `file.txt` to be removed from the history.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. _Squash_ the five relevant commits into one and make a good commit message (see Further information).
2. How does `git log` look now?
3. Clean up the `\n` characters inside `file.txt` without adding to the commit history.

## Useful commands

- `git rebase -i <ref>`
- `git add`
- `git commit --amend`

## Further information

### The seven rules of a great Git commit message

From [How to Write a Git Commit Message](https://chris.beams.io/posts/git-commit/)

1. Separate subject from body with a blank line
2. Limit the subject line to 50 characters
3. Capitalize the subject line
4. Do not end the subject line with a period
5. Use the imperative mood in the subject line
6. Wrap the body at 72 characters
7. Use the body to explain what and why vs. how

Example
```
Summarize changes in around 50 characters or less

More detailed explanatory text, if necessary. Wrap it to about 72
characters or so. In some contexts, the first line is treated as the
subject of the commit and the rest of the text as the body. The
blank line separating the summary from the body is critical (unless
you omit the body entirely); various tools like `log`, `shortlog`
and `rebase` can get confused if you run the two together.

Explain the problem that this commit is solving. Focus on why you
are making this change as opposed to how (the code explains that).
Are there side effects or other unintuitive consequences of this
change? Here's the place to explain them.

Further paragraphs come after blank lines.

 - Bullet points are okay, too

 - Typically a hyphen or asterisk is used for the bullet, preceded
   by a single space, with blank lines in between, but conventions
   vary here

If you use an issue tracker, put references to them at the bottom,
like this:

Resolves: #123
See also: #456, #789
```

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log` | `--oneline`, `-p`, `--stat` | Shows the history, newest first. `-p` shows the diffs, so you can see the literal `\n` text being added in each commit. |
| `git rebase -i <ref>` | `git rebase -i HEAD~5`, `git rebase -i <hash-of-initial-file>` | Opens a todo list of every commit after `<ref>`, oldest first. Keep the first line as `pick` and change the others to `squash` (`s`) or `fixup` (`f`), and git combines them into one commit. `HEAD~5` means "five commits before HEAD", which here is the `initial file` commit. |
| todo command `squash` / `fixup` | | `squash` melts a commit into the one above it and opens the editor with all the messages so you can write one good message. `fixup` does the same but discards that commit's message. |
| `git add <file>` | | Stages your cleaned-up `file.txt`. |
| `git commit --amend` | `--no-edit`, `-m "msg"` | Replaces the latest commit with one built from the current staging area. This lets you fold the `\n` cleanup into the squashed commit **without adding a new commit**. |
| `git rebase --continue` / `--abort` | | Resume or cancel a rebase that stopped. |
| `git reset --hard ORIG_HEAD` / `git reflog` | | Get back to the history from before the rebase if you want to start over. |

## Concepts

- **Squashing** turns several commits into one. The resulting commit contains the combined changes of all of them. Its parent is the parent of the first squashed commit (`initial file`).
- **Todo order is oldest first.** The commit you squash *into* must be the first `pick` line, and every `squash` or `fixup` line is melted into the commit above it.
- **Amending the tip.** After squashing, the feature commit is the latest commit, so you can change its contents with `git add` followed by `git commit --amend`, and the history stays at two commits.
- **Literal `\n`.** The setup used `echo "text\n"`. Bash's `echo` does not interpret escape sequences without `-e`, so the file contains the two characters backslash and `n`. That is why they show up as visible "ugly" text in `file.txt`.
- **New history, new hashes.** The squashed commit is new. The old five commits are only reachable through `git reflog` (or `ORIG_HEAD`) until they are garbage-collected.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and look around.

   ```bash
   source setup.sh          # you are now inside exercise/
   git log --oneline
   cat file.txt
   ```

   The history, newest first, is `add the word!`, then `add prime directive`, `most relevant!`, `Add more relevancy`, `Add relevant fact` and `initial file`. Four lines of `file.txt` end with a literal `\n`.

2. Squash the five `file.txt` commits.

   ```bash
   git rebase -i HEAD~5
   ```

   Change the todo list to:

   ```text
   pick   <hash> Add relevant fact
   squash <hash> Add more relevancy
   squash <hash> most relevant!
   squash <hash> add prime directive
   squash <hash> add the word!
   ```

   Save and close the editor. A second editor opens with all five messages. Replace them with a good message that follows the seven rules above, for example:

   ```text
   Add the relevant facts and prime directive

   Collect the relevant facts about the feature in file.txt,
   ending with the prime directive.
   ```

3. Check the history.

   ```bash
   git log --oneline
   git log -p -1
   ```

   There are now two commits: `initial file` and your new commit, which adds all five lines of `file.txt`.

4. Remove the `\n` characters without adding a commit.

   ```bash
   sed -i 's/\\n$//' file.txt   # or edit file.txt by hand
   cat file.txt
   git add file.txt
   git commit --amend --no-edit
   ```

5. Verify.

   ```bash
   git log --oneline            # still exactly two commits
   git log -p -1                # file.txt is added without any \n text
   ```

</details>

## Real-world use

- Before merging a feature branch, squash your "wip", "more" and "fix" commits into one or a few meaningful commits. Many teams also use "Squash and merge" on GitHub or GitLab.
- Use `git commit --amend` to make last-minute fixes to the commit you just squashed.
- **Safety:** squashing rewrites history, so never squash commits that others have already pulled. As the file itself says, *NEVER change public history*. On your own pushed feature branch, update it with `git push --force-with-lease`.
