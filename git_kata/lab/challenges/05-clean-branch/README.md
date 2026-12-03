# Clean up the branch before the pull request

**Scenario:** your branch `feature/report` works and was reviewed, but
its history is embarrassing: `wip`, a debug print and its removal, a
typo fix, "address review", and a merge of `main` in the middle. Before
the pull request is merged, the team wants a clean history on top of the
current `main`. The branch is pushed, but only you work on it.

Repository: `~/practice/05/app/` (you are on `feature/report`)

Look first: `git log --oneline --graph --all`.

## What must be true at the end

1. `main` is unchanged.
2. `feature/report` is exactly **two** commits on top of the newest
   `main`, no merge commits:
   - `Add report generator`: adds only `report.py`, in its final
     version;
   - `Add report tests`: adds only `test_report.py`, in its final
     version.
3. The server's `feature/report` has the new history (pushed safely).

Final version = the content the branch has now. No debug print, no
typo.

Check with `kata check 5`.
