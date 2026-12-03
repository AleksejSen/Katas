# Solution: attributes

```bash
cd ~/practice/e20/proj
export GIT_EDITOR=true

# 1-3, 5-7: all rules in one file
cat > .gitattributes <<'END'
# normalise text files; fixed endings where the tools need them
*       text=auto
*.sh    text eol=lf
*.bat   text eol=crlf
*.png   binary
# readable diffs for compressed files (driver defined in .git/config)
*.gz    diff=gzip
# not part of release archives
tests/  export-ignore
# merge drivers
CHANGELOG.md      merge=union
config/local.ini  merge=keepmine
END

# drivers live in the config, not in the repository
git config diff.gzip.textconv zcat
git config merge.keepmine.driver true

# 2. re-add everything with the new rules
git add .gitattributes
git add --renormalize .
git status                       # script.sh modified (CRLF -> LF)
git commit -m "Normalize line endings"

# 4
h=$(git log --format=%h --grep='^Add a line to the data$')
git show "$h" -- data.txt.gz
git show "$h" -- data.txt.gz > ~/answers/e20/q4

# 5
git archive main | tar -t        # no tests/

# 8
git merge --no-edit feature
cat CHANGELOG.md config/local.ini

# 9
git check-attr -a script.sh
echo "git check-attr -a FILE" > ~/answers/e20/q9
```
