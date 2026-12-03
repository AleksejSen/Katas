# Hints: a secret in the history

- Copy `.env` somewhere safe first (`cp .env ..`): removing it from
  history also removes it from your working directory.
- Find everything first: `git log --all -S sk_live_ --oneline`,
  `git log --all --oneline -- .env`.
- `git filter-repo --replace-text FILE` replaces text in every file of
  every commit. FILE has lines like `literal==>replacement` or
  `regex:sk_live_[A-Za-z0-9]+==>***REMOVED***`.
- `--invert-paths --path .env` removes a file from every commit. Both
  options can go in one run.
- filter-repo refuses to work on a repository that is not a fresh clone;
  `--force` overrides that. It also **removes the `origin` remote** so you
  don't push by accident: add it again afterwards.
- Push everything, overwriting: `git push --force origin --all` and
  `git push --force origin --tags`.
