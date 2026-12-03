# Hints: tags

1. `git tag` (or `git tag -l`).
2. `git tag -a v1.0 -m "Version 1.0" HASH`. Without HASH, the tag goes
   on HEAD.
3. `git tag latest` (no `-a`, no `-m`).
4. Like task 2.
5. `git tag -d v1.0-rc1`
6. `git describe main > ~/answers/e14/q6`. It prints the newest annotated
   tag, the number of commits since, and `g` + the short hash.
7. `git log --format=%s v1.0..v1.1`
8. `git cat-file -t v1.0`. Compare with `git cat-file -t v0.9`.
9. `git push origin v1.0 v1.1`. (`git push --tags` would push all of
   them; `--follow-tags` pushes only annotated ones reachable from what
   you push.)
10. `git tag -f v0.9 HASH` replaces it.
11. `git tag -l 'v1.*'` (quote the pattern).
