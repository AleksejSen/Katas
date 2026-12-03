# Solution: ignoring and cleaning

```bash
cd ~/practice/e04/site
a=~/answers/e04

# 1
cat > .gitignore <<'END'
# build output and dependencies
build/
node_modules/
# logs and temp files, in any folder
*.log
*.tmp
# secrets
.env
END
git status --short          # much shorter now
git add .gitignore
git commit -m "Add .gitignore"

# 2. the exception must come after *.log
echo '!important.log' >> .gitignore
git add .gitignore important.log
git commit -m "Track important.log"

# 3. untrack, keep the file
git rm --cached debug.log
git commit -m "Stop tracking debug.log"

# 4. a leading / anchors the pattern to the top folder
echo '/TODO' >> .gitignore
git add .gitignore src/TODO
git commit -m "Ignore TODO at the top only"

# 5. ignored only in this clone
echo 'docs/draft.md' >> .git/info/exclude

# 6. ignored in all your repositories
echo '*.swp' >> ~/.gitignore_global
git config --global core.excludesFile ~/.gitignore_global

# 7
git check-ignore -v logs/error.log > $a/q7     # .gitignore:5:*.log	logs/error.log

# 8. dry run first, always
git clean -n -d > $a/q8

# 9
git clean -f -d

# 10. only ignored files, only under these two paths
git clean -n -d -X build/ node_modules/
git clean -f -d -X build/ node_modules/

# 11
echo "-X" > $a/q11

git status                  # nothing to commit, working tree clean
```

`git clean -x` would delete untracked **and** ignored files: the
cleanest possible checkout, but also your `.env` and your draft. Always
run `-n` first.
