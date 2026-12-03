# Submodules and subtree: a repository inside a repository

**Scenario:** your app uses a library that lives in its own repository,
and the documentation lives in yet another one. There are two ways to
include another repository: a **submodule** (a pointer to a commit of
the other repository) and a **subtree** (a copy of its files, merged
into your history). Try both.

Practice folder: `~/practice/e21/`: your project `app/`, and the
"servers" `lib.git`, `docs.git` and `team-app.git`
Answers: `~/answers/e21/qN`

---

## Tasks

**Submodule** (in `app/`)

1. Add `~/practice/e21/lib.git` as a submodule at `vendor/lib`. Commit
   it as `Add lib as submodule`.
2. The library's `main` is a development version. Pin the submodule to
   the release tag `v1.0` and commit that in `app` as `Pin lib to v1.0`.
3. Save the output of `git submodule status` in `q3`.
4. Update the submodule to `v1.1` and commit `Update lib to v1.1`.
5. Clone `~/practice/e21/team-app.git` into `~/practice/e21/team-app`
   so that its submodule is filled in right away (not an empty folder).

**Subtree** (in `app/` again)

6. Add the `main` branch of `~/practice/e21/docs.git` as plain files
   under `docs/`, as **one squashed** commit, with `git subtree`.
7. The docs repository has a newer branch `next`. Pull it into `docs/`
   with `git subtree`, squashed again.

8. With which of the two do people who clone your project have to do
   extra steps to get all files? `submodule` or `subtree`?

Check your work with `kata check e21`.
