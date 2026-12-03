# Fixing commits: amend, author, .mailmap

**Scenario:** small mistakes in commits that are not pushed yet: a typo
in a message, a forgotten file, the wrong author. Fix them by rewriting
the commits. In the last repository the history is already shared, so
you fix how names are **shown** instead of rewriting.

Practice repositories: `~/practice/e06/{amend,root,team,mailmap}/`
Answers: `~/answers/e06/qN`

---

## Tasks

**amend/**: the last commit is `Add sarch` (a typo), and `test_search.py`
should have been part of it.

1. First save the hash of `Add sarch` in `q1`. You will see why.
2. Change the message of the last commit to `Add search`.
3. Add `test_search.py` to the same commit, without making a new commit.

Now compare `git log --oneline` with your `q1`.

**root/**: the last commit `Add a note` was made as `root` by mistake.

4. Make **you** (your configured name and email) the author of the last
   commit. Keep the message.

**team/**: Grace's laptop was misconfigured. Her last three commits say
`grace <grace@laptop.local>`.

5. Change the author of those three commits to
   `Grace Hopper <grace@example.com>`. Messages and files stay the same,
   and the first commit (Ada's) must not change.

**mailmap/**: this history is published, so you may not rewrite it. Ada
committed under three different names and emails, and
`git shortlog -sne` lists her three times.

6. Add a `.mailmap` file so that `git shortlog -sne` shows
   `Ada Lovelace <ada@example.com>` once with 3 commits, and Linus with
   1. Then commit it as `Add .mailmap` (after that, you appear in the
   list too).
7. Does `git commit --amend` keep the hash of the commit? Write `yes` or
   `no` into `q7`.

Check your work with `kata check e6`.
