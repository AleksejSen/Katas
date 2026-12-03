# Setting up git: identity, editor, config levels, aliases

**Scenario:** a fresh machine. Before your first commit, tell git who you
are and which editor to open, learn where settings live, and make a few
shortcuts you will use in every later exercise.

Practice repository: `~/practice/e00/work/`
Answers: write each answer into `~/answers/e00/qN`, for example
`git config --show-origin user.email > ~/answers/e00/q8`.

---

## Tasks

1. Set your **global** `user.name` and `user.email`. Any name is fine;
   the email must contain an `@`. Every later commit is stamped with them.
2. Set your global `core.editor` to an editor that is installed here
   (`nano` or `vim`). Git opens it for commit messages and rebases.
3. Make a global alias `st` so that `git st` runs `git status` (with or
   without extra options, e.g. `status -sb`).
4. Make a global alias `lg` for `log --oneline --graph --all`.
5. Make a global alias `last` so that `git last` prints exactly what
   `git log -1 HEAD` prints.
6. Make a global alias `root` that prints the **top folder** of the
   repository you are in, also when you are in a subfolder:
   `cd ~/practice/e00/work/src && git root` prints
   `/home/student/practice/e00/work`.
7. In `~/practice/e00/work` only, use the email `work@example.com`. Your
   global email must stay as it is.
8. Inside `work/`, ask git **where** the value of `user.email` comes from
   (which file). Save the output in `q8`.
9. Someone set a **machine-wide** (system) setting called `kata.secret`.
   Save its value in `q9`.
10. Your global config has a setting `kata.remove-me` that should not be
    there. Remove it.
11. Git reads three levels of config files. Write their names into `q11`,
    one per line, from the one that is read first (weakest) to the one
    that wins.

Check your work with `kata check e0`.
