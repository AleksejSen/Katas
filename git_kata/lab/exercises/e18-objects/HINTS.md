# Hints: git objects

1. `git rev-parse main:README.md` (the `REV:PATH` syntax names a blob or
   tree in a commit). Or find it in `git ls-tree main`.
2. `git cat-file -p main | head -n1`. `-p` pretty-prints, `-t` gives the
   type.
3. Count the `parent` lines in `git cat-file -p main`.
4. `git ls-tree main` (or `git cat-file -p main^{tree}`).
5. `git ls-tree -r main` lists every file with its blob hash. Look for the
   same hash twice.
6. `git rev-parse main:src`
7. `echo 'hello kata' | git hash-object -w --stdin`. Without `-w` it only
   computes the hash.
8. Use a temporary index so the real one stays untouched:
   `export GIT_INDEX_FILE=/tmp/idx`, `git read-tree main` (load main's
   tree), `git update-index --add --cacheinfo 100644,BLOB,hello.txt`,
   `git write-tree` (prints the new tree), `git commit-tree TREE -p main
   -m "Made by hand"` (prints the new commit), `git update-ref
   refs/heads/handmade COMMIT`. Then `unset GIT_INDEX_FILE`.
9. `cat .git/HEAD`
10. `git gc`
11. Compare the blob hashes of a file in two commits where it changed:
    `git cat-file -p HASH` shows the whole content each time.
