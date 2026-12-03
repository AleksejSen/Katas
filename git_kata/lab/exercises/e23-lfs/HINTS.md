# Hints: Git LFS

1. `git lfs install` (adds the LFS filter to `~/.gitconfig`).
2. `git lfs migrate import --include="*.bin" --everything`. It rewrites
   the commits and adds `*.bin` to `.gitattributes`. Compare
   `git log --oneline` before and after: new hashes.
3. `git lfs track "*.psd"` writes the rule into `.gitattributes`. Then
   add and commit `.gitattributes`.
4. `cp ../incoming/design.psd .`, then `git add design.psd && git commit -m "Add design"`. `git show
   HEAD:design.psd` prints the pointer, not the image.
5. `git lfs ls-files > ~/answers/e23/q5`
6. `git push -u origin main`: LFS uploads its files first.
7. `git clone ~/practice/e23/server.git ~/practice/e23/clone2`, then
   `ls -l clone2`.
8. Look at `git cat-file -p HEAD:design.psd`.
