# Git objects: what is inside .git

**Scenario:** under the friendly commands, git is a small database of
**objects**: blobs (file contents), trees (folders), commits and tags,
each named by the hash of its content. Look inside with the "plumbing"
commands, then build a commit by hand without `git add` or
`git commit`.

Practice repository: `~/practice/e18/obj/`
Answers: `~/answers/e18/qN`

---

## Tasks

**Reading objects**

1. Save the hash of the **blob** that holds `README.md` in the last
   commit of `main` in `q1`.
2. Print the raw **commit object** of `main` and save its first line in
   `q2`.
3. The last commit is a merge. How many `parent` lines does its object
   have?
4. Save the list of entries of the commit's top-level **tree** in `q4`.
5. Another file in the repository has exactly the same content as
   `README.md`, so it is stored as the **same blob**. Which file (path)?
6. Save the hash of the tree for the folder `src/` in `q6`.

**Writing objects by hand** (plumbing commands only: no `git add`,
`git commit`, `git switch`)

7. Store the content `hello kata` (one line, with a newline at the end)
   as a blob in the repository. Save its hash in `q7`.
8. Make a commit by hand: its tree has all files of `main` **plus**
   `hello.txt` with that blob; its parent is `main`; its message is
   `Made by hand`. Point a new branch `handmade` at it. You stay on
   `main`, and your working directory doesn't change.

**Around .git**

9. Save the content of the file `.git/HEAD` in `q9`.
10. Pack the loose objects into a pack file (the housekeeping command).
11. Does a commit store the **changes** to a file, or a **snapshot** of
    the whole file? Write `changes` or `snapshot` into `q11`.

Check your work with `kata check e18`.
