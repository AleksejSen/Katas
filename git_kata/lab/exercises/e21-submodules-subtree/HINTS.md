# Hints: submodules and subtree

1. `git submodule add ~/practice/e21/lib.git vendor/lib`. It clones the
   library and stages `.gitmodules` plus `vendor/lib`. Then commit.
2. `cd vendor/lib && git checkout v1.0 && cd ../..`. Now `git status` in
   app shows `vendor/lib (new commits)`. `git add vendor/lib` and commit.
3. `git submodule status > ~/answers/e21/q3`: the commit, the path and
   (in brackets) what `git describe` says.
4. Same as 2 with `v1.1`.
5. `git clone --recurse-submodules SERVER DIR`. (After a plain clone:
   `git submodule update --init`.)
6. `git subtree add --prefix=docs ~/practice/e21/docs.git main --squash`.
   It needs a clean working tree.
7. `git subtree pull --prefix=docs ~/practice/e21/docs.git next --squash`
8. Look at task 5.
