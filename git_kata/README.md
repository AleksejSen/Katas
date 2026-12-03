# Git Kata

Git exercises, from the first `git config` to rewriting history and
fixing broken repositories.

## 🐳 Hands-on Lab (Docker)

Everything happens in `lab/`, a disposable Ubuntu machine in Docker. Your
own git settings and repositories are never touched.

```bash
cd lab && ./lab.sh     # then: kata list / kata start e0 / kata learn e0
```

**Exercises** (`e00`-`e23`) are drills, one part of git each, simplest
first. Every exercise has:

- `LEARN.md`: a thorough guide with real git output and a cheat sheet
- `README.md`: the tasks, on a repository that `kata start` builds for you
- `HINTS.md`, `SOLUTION.md`, and an automatic checker (`kata check eN`)
  that inspects your repository and your answers

**Challenges** (`01`-`10`) are broken repositories from real life to fix.

See [lab/README.md](lab/README.md) for the full list and how it works.

This lab replaces `../git-katas/` (the Praqma git katas). Its exercises
and guides were reworked into the lab, ordered from simple to hard.
