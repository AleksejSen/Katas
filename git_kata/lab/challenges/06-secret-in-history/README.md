# A secret in the history

**Scenario:** a security scanner found a live API key (`sk_live_...`)
in the repository. It was committed in `config.py` a while ago and
removed later, but it is still in the old commits, on two branches and
under a release tag. Someone also committed `.env` with a database
password. Everything is pushed.

Repository: `~/practice/06/api/` (remote `origin` = `~/practice/06/server.git`)

`git filter-repo` is installed. It rewrites the whole history in one go.

## What must be true at the end

1. No commit on any branch or tag contains the string `sk_live_`
   (replace the key, e.g. with `***REMOVED***`).
2. `.env` is in no commit at all. It is listed in a committed
   `.gitignore` on `main`, and the file itself is **still on your disk**
   (you need it locally).
3. `main`, `develop` and the tag `v1.0` still exist, with all their
   other files.
4. The server has the rewritten `main`, `develop` and `v1.0`, and none of
   its branches or tags reach a commit with the key or `.env`.
5. Removing the key from git is not enough. What must you do with the key
   itself? One word into `~/answers/06/q1`.

Check with `kata check 6`.
