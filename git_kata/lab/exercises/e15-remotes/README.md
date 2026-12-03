# Remotes: clone, fetch, pull, push, tracking branches

**Scenario:** you join a team. The team's repository lives on a server;
here the "server" is a bare repository on the same machine,
`~/practice/e15/server.git`, which works exactly like one on GitHub
(just with a path instead of a URL). Your teammate Grace pushes to it
too: whenever a task says so, run `~/practice/e15/teammate.sh` and she
pushes her next piece of work.

Practice folder: `~/practice/e15/`
Answers: `~/answers/e15/qN`

---

## Tasks

**Getting the code**

1. Clone `~/practice/e15/server.git` into `~/practice/e15/mine` and work
   there from now on.
2. Save the output of `git remote -v` in `q2`.
3. Save the list of **remote-tracking branches** in `q3`.
4. Create a local branch `develop` that **tracks** `origin/develop`.

**Pushing and pulling on main**

5. On `main`, commit a new file `mine.txt` (any content) as
   `Add my feature`, and push it.
6. Run `../teammate.sh`. Then commit a new file `second.txt` as
   `Add second feature` and push. The push is **rejected**. Save the
   line of git's output that says so in `q6`.
7. Get Grace's commit **without** creating a merge commit (your commit
   goes on top of hers), then push. The server's `main` must stay one
   straight line.

**Fetch versus pull**

8. Run `../teammate.sh` again. Then **fetch** (don't pull) and save the
   subjects of the commits on `origin/main` that your `main` doesn't have
   yet in `q8`. Then bring your `main` up to date.
9. Grace also pushed a new branch, `feature/grace`. Create a local
   `feature/grace` that tracks it.

**Housekeeping**

10. `old-branch` is no longer needed. Delete it **on the server**, and
    make sure `origin/old-branch` is gone from your clone too.
11. The team's repository was forked from an original project at
    `~/practice/e15/upstream.git`. Add it as a second remote called
    `upstream` and fetch from it.

**Your own branch**

12. Create a branch `feature/mine` from `main`, commit anything as `Mine`,
    and push it so that it tracks `origin/feature/mine`.
13. Change that commit's message to `Mine, improved` (amend) and update
    the server's branch. Use the **safe** form of force-pushing.

Check your work with `kata check e15`.
