# Solution: a secret in the history

```bash
cd ~/practice/06/api
git log --all -S sk_live_ --oneline         # where the key is
git log --all --oneline -- .env

# keep the local file
cp .env ../env.backup

# rewrite every branch and tag: replace the key, drop .env
echo 'regex:sk_live_[A-Za-z0-9]+==>***REMOVED***' > ../replacements.txt
git filter-repo --force --replace-text ../replacements.txt --invert-paths --path .env

git log --all -S sk_live_ --oneline         # nothing
git show v1.0:config.py                     # API_KEY = "***REMOVED***"

# never again
cp ../env.backup .env
echo .env > .gitignore
git add .gitignore
git commit -m "Ignore .env"

# filter-repo removed origin; add it back and overwrite the server
git remote add origin ~/practice/06/server.git
git push --force origin --all
git push --force origin --tags

echo rotate > ~/answers/06/q1
```

Everybody else must now re-clone (or hard-reset to the new history):
their old clones still contain the key and would push it back.
