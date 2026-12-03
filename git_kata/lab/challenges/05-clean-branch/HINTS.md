# Hints: clean up the branch

- First catch up with main: `git rebase main`. Rebase drops the merge
  commit (its changes are in main already) and replays the rest on top.
- Then either:
  - `git rebase -i main` and use `fixup`/reorder (e11): the report
    commits together into `Add report generator`, the test commits into
    `Add report tests`. `address review` touches both files; mark it
    `edit` and split it, or fold it into one and move the test part with
    a separate commit;
  - or, simpler: `git reset main` (mixed, e05) keeps all changes in your
    files but unstaged; then commit `report.py` and `test_report.py`
    separately.
- `git diff main --stat` before and after: the total change must stay
  the same.
- Push the rewritten branch with `git push --force-with-lease`.
