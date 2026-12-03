# Hints: release day

- `git describe` prints `v1.4.0-N-g...`; N is the answer. Or
  `git rev-list --count v1.4.0..main`.
- The commits since the last release, oldest first, subjects only:
  `git log --reverse --format=%s v1.4.0..main`.
- Filter and strip the prefix: `grep '^feat: ' | sed 's/^feat: /- /'`.
- Build the new section into a file, then put it together:
  `{ head -n2 CHANGELOG.md; cat section.md; tail -n +3 CHANGELOG.md; } > new.md`.
- `echo 1.5.0 > VERSION`, commit both.
- `git tag -a v1.5.0 -m "Version 1.5.0"`, then
  `git push origin main v1.5.0` (e14).
