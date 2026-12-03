# First commits: init, add, commit, log

**Scenario:** you keep notes in `~/practice/e01/notes/`: a README, a
to-do list and some ideas. Put the folder under version control and build
its history one commit at a time.

Practice folder: `~/practice/e01/notes/` (not a repository yet)
Answers: `~/answers/e01/qN`

Run `git status` after **every** step. Reading it is half of this
exercise.

---

## Tasks

1. Make `notes/` a git repository.
2. Run `git status`. What does git call files it has never seen? Write
   that one word into `q2`.
3. Commit **only** `README.md`, with the message `Add README`.
4. Commit `todo.txt` and `ideas.txt` together in one commit:
   `Add notes`.
5. Add the line `buy milk` at the end of `todo.txt` and commit it with
   the message `Add milk to todo`. Do it without a separate `git add`.
6. Add a second line to `README.md` (anything) and commit it with a
   message that has a **subject** `Describe the project` and a **body**:
   a blank line, then a sentence that explains why. Try it the normal way
   once: `git commit` without `-m` opens your editor.
7. Save the hash of your **first** commit (`Add README`) in `q7`. The
   short form from `git log --oneline` is enough.
8. How many commits does the repository have now? Write the number into
   `q8`.
9. Git does not store empty folders. Create a folder `drafts/` and make
   git keep it by putting an empty file `drafts/.gitkeep` in it. Commit:
   `Keep drafts folder`.
10. In **one** commit called `Tidy up`: delete `ideas.txt` and rename
    `todo.txt` to `TODO.md`. Use git's own commands for both, so you do
    not need a separate `git add`.
11. Save the subjects of all commits, newest first, one per line, in
    `q11`. There is a `git log` format that prints only the subject.

At the end, `git status` must say `nothing to commit, working tree clean`.

Check your work with `kata check e1`.
