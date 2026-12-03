# Solution: Git LFS

```bash
cd ~/practice/e23/assets

# 1
git lfs install

# 2. rewrite history: *.bin becomes LFS in every commit
git lfs migrate import --include="*.bin" --everything
cat .gitattributes                     # *.bin filter=lfs diff=lfs merge=lfs -text
git show HEAD:video.bin                # a pointer now

# 3
git lfs track "*.psd"
git add .gitattributes
git commit -m "Track design files with LFS"

# 4
cp ../incoming/design.psd .
git add design.psd
git commit -m "Add design"
git cat-file -p HEAD:design.psd        # version https://git-lfs.github.com/spec/v1 ...

# 5
git lfs ls-files > ~/answers/e23/q5

# 6
git push -u origin main

# 7
git clone ~/practice/e23/server.git ~/practice/e23/clone2
ls -l ~/practice/e23/clone2

# 8
echo pointer > ~/answers/e23/q8
```
