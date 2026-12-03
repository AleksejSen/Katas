# Release day

**Scenario:** time for version 1.5.0 of the library. The team writes
commit messages in the *conventional commits* style (`feat: ...`,
`fix: ...`, `docs: ...`, `chore: ...`), so the changelog can be built
from the log. Make the release: changelog, version bump, release commit,
tag, push.

Repository: `~/practice/10/lib/` (remote `origin` = `~/practice/10/server.git`)

## What must be true at the end

1. `~/answers/10/q1` holds the number of commits since `v1.4.0` (before
   your release commit).
2. `CHANGELOG.md` has a new section right below `# Changelog`, above
   `## v1.4.0`, in the same format as the old one:
   ```
   ## v1.5.0

   ### Features
   - add CSV export
   - add --quiet flag

   ### Fixes
   - handle empty files
   - correct exit code on error
   ```
   (`feat:` commits under Features, `fix:` under Fixes, oldest first,
   without the prefix. `docs:` and `chore:` are not listed.)
3. `VERSION` says `1.5.0`.
4. Both changes are in one commit `chore: release v1.5.0` on top of
   `main`.
5. That commit has an **annotated** tag `v1.5.0` with the message
   `Version 1.5.0`.
6. `main` and `v1.5.0` are pushed.
7. `~/answers/10/q2` holds what `git describe` prints for `main` now.

Build the lists from `git log`, don't type them. Check with
`kata check 10`.
