# The reflog: getting lost work back

**Scenario:** four repositories, four "I just lost my work!" moments: a
`reset --hard` too far, a deleted branch, an amend that dropped a file,
a rebase you regret. Commits are almost never really lost: git keeps a
diary of where `HEAD` and every branch have been, the **reflog**.

Practice repositories: `~/practice/e16/{lost,deleted,amended,rebased}/`
Answers: `~/answers/e16/qN`

---

## Tasks

**lost/**: someone ran `git reset --hard HEAD~2`. `Commit 3` and
`Commit 4` are gone from `git log`.

1. Find the reset in the reflog and save its line in `q1`.
2. Bring `main` back to `Commit 4`, with all files.

**deleted/**

3. The branch `feature` was deleted with `git branch -D`. Recreate it,
   pointing to its last commit, `Finish feature`.

**amended/**: `Add config` was amended, and the amend removed
`defaults.ini` by mistake.

4. Get `defaults.ini` back exactly as it was in the commit **before** the
   amend, and commit it as `Restore defaults.ini` on top (don't rewrite
   `Add config` again).

**rebased/**: `feature` was rebased onto `main`, but main's last commit
was an experiment that must not be in `feature`.

5. Undo the rebase: `feature` must point to exactly the commit it
   pointed to before.

**Questions**

6. By default, how many days does git keep reflog entries for commits
   that are still reachable from a branch? Write the number into `q6`.
7. Does `git push` send your reflog to the server? `yes` or `no`.

Check your work with `kata check e16`.
