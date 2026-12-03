# Tags: naming releases

**Scenario:** the project is ready for its releases. Mark the release
commits with tags, clean up a wrong one, find out what changed between
two versions, and share the tags with the server.

Practice repository: `~/practice/e14/proj/` (its remote `origin` is
`~/practice/e14/origin.git`)
Answers: `~/answers/e14/qN`

---

## Tasks

1. Save the list of tags that already exist in `q1`.
2. Create an **annotated** tag `v1.0` on the commit `Release prep 1.0`,
   with the message `Version 1.0`.
3. Create a **lightweight** tag `latest` on the last commit of `main`.
4. Create an annotated tag `v1.1` on `Release prep 1.1`, message
   `Version 1.1`.
5. The release candidate tag `v1.0-rc1` is obsolete. Delete it.
6. Save what `git describe` prints for `main` in `q6`. (It uses only
   annotated tags.)
7. Save the subjects of the commits that are in `v1.1` but not in
   `v1.0`, newest first, in `q7`.
8. What type of object does `v1.0` point to? (`commit`, `tag`, `tree`
   or `blob`.) Write it into `q8`.
9. Push `v1.0` and `v1.1` to `origin`, but **not** `latest` or `v0.9`.
10. `v0.9` (lightweight, never pushed) is on the wrong commit. Move it to
    `Add feature A`.
11. Save the list of tags that match `v1.*` in `q11`.

Check your work with `kata check e14`.
