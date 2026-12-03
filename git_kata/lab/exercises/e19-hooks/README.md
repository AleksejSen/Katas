# Hooks: scripts that run at commit and push time

**Scenario:** the team keeps making the same mistakes: debug prints get
committed, commit messages are random, half-done WIP commits get pushed.
Git **hooks** are scripts that git runs at certain moments; if a hook
exits non-zero, git stops. Write three of them and share them with the
team through the repository.

Practice repository: `~/practice/e19/app/` (remote: `~/practice/e19/server.git`)
Answers: `~/answers/e19/qN`

Hooks are shell scripts. Each must start with `#!/bin/sh` and be
executable (`chmod +x`). Error messages go to stderr (`>&2`).

---

## Tasks

1. Hooks in `.git/hooks/` are not committed, so nobody else gets them.
   Create a folder `.githooks/` in the repository and tell git (for this
   repository) to take hooks from there. Put all hooks below in it.
2. **pre-commit**: refuse the commit when a **staged** `.py` file
   contains the word `DEBUG`. Other files may contain it.
3. **commit-msg**: refuse the commit unless the first line of the message
   starts with `feat: `, `fix: `, `docs: ` or `chore: ` followed by some
   text.
4. **pre-push**: refuse the push when any commit being pushed has `WIP`
   in its subject.
5. Commit the three hooks as `chore: add git hooks` (your commit-msg
   hook will check that message). The checker then tries good and bad
   commits and pushes in a copy of your repository.
6. Which `git commit` option skips the pre-commit and commit-msg hooks?
   Write it into `q6`.
7. Which hook runs **on the server** before it accepts a push? Write its
   name into `q7`.

Check your work with `kata check e19`.
