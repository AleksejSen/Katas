# Learn: making a release

A release is a commit that everybody can find again, with notes that
say what changed.

## The steps

1. **What changed?** `git log --oneline v1.4.0..main` (e03, e14).
2. **Changelog**: write it, or generate it from commit messages.
3. **Version bump**: wherever the project keeps its version.
4. **Release commit**: changelog + version in one commit.
5. **Annotated tag** on that commit (signed, if the project signs, e22).
6. **Push** the branch and the tag; tags are not pushed by default.

## Conventional commits

A widespread convention for subjects:

```
feat: add CSV export          → new feature   (minor version: 1.4 → 1.5)
fix: handle empty files       → bug fix       (patch version: 1.4.0 → 1.4.1)
docs: / chore: / test: / refactor: ...   → not user-visible
feat!: drop Python 2          → breaking change (major version: 1 → 2)
```

Because the subjects are structured, the changelog can be built from
the log:

```bash
git log --reverse --format=%s v1.4.0..main | grep '^feat: ' | sed 's/^feat: /- /'
```

Tools such as git-cliff, release-please or semantic-release do this
(and the version bump) automatically. A commit-msg hook (e19) keeps the
messages in the right format.

## Useful commands

```bash
git describe                         # v1.4.0-6-g1a2b3c4: 6 commits after v1.4.0
git rev-list --count v1.4.0..main    # just the number
git shortlog v1.4.0..main            # who did what (release credits)
git log --format='- %s (%h)' v1.4.0..main   # a quick list with hashes
git tag -a v1.5.0 -m "Version 1.5.0"
git push origin main v1.5.0
git archive -o lib-1.5.0.tar.gz v1.5.0      # a source tarball of the release
```

## Semantic versioning

`MAJOR.MINOR.PATCH`: increase MAJOR for incompatible changes, MINOR for
new features, PATCH for fixes only. 1.4.0 with two `feat:` commits
becomes 1.5.0.
