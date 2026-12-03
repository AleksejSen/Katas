# Hints: merging

1. `git switch main && git merge feature/a`
2. Look at the second line of the output.
3. `git merge feature/b`. The editor opens with `Merge branch 'feature/b'`.
   (`--no-edit` skips the editor.)
4. `git log -1 --format=%P` prints the parent hashes; or `git cat-file -p HEAD`.
5. `git log --first-parent --format=%s > ~/answers/e08/q5`
6. `git merge --no-ff feature/c`
7. `git merge --ff-only feature/d 2> ~/answers/e08/q7`. The error goes
   to stderr, hence `2>`.
8. `git merge --squash feature/e` stages the combined changes but does
   not commit. Then `git commit -m ...`. `git branch -d` refuses because
   feature/e's commits are not in main's history (only their changes
   are), so use `-D`.
9. `git branch -d NAME` in each repository.
10. `git merge feature/x | grep CONFLICT > ~/answers/e08/q10`, then
    `git merge --abort`.
11. `git reset --hard HEAD~1`: the first parent of a merge is the branch
    you were on.
