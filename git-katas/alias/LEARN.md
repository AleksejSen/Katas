# Learn: Aliases

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Aliases are just config entries** under the `alias.` section; `git lol` is expanded to `git log --oneline --graph --all` before running, so the output is identical.
- **Config scope matters**: a `--global` alias works in every repository for your user; a `--local` alias lives in `.git/config` and only works in that repository (that is why `git lome` fails elsewhere with "is not a git command").
- **Shell expansion happens at creation time**: in `"log --author=\"$(git config --get user.name)\""` the `$(...)` is expanded by your shell when you create the alias, so your *current* name is written literally into the config.
- **Precedence**: if the same key exists at several levels, local overrides global, which overrides system.

## Commands

### `git config --list`

Lists every config value Git currently sees. With `--show-origin` each line is prefixed with the file it comes from, e.g. `file:/home/you/.gitconfig` or `file:.git/config`.

Variants: `--global`, `--local`, `--show-origin`

### `git config --global alias.<name> '<cmd>'`

Stores an alias in your user config, so it works in every repository.

```bash
git config --global alias.lol 'log --oneline --graph --all'
```

### `git config --local alias.<name> '<cmd>'`

Stores an alias in `.git/config` of the current repository only.

### `git config --get <key>`

Prints one value, e.g. `git config --get user.name`. Used inside `$(...)` to build the `lome` alias.

### `git config --unset <key>`

Removes a value from the given config file.

Variants: `--global` / `--local`

```bash
git config --global --unset alias.lol
```

### `git log --oneline --graph --all`

Compact one-line-per-commit history of all branches drawn as a graph.

### `git log --author=<pattern>`

Shows only commits whose author matches the pattern (a substring/regex of name or email).

```bash
git log --author="John"
```

Extra: an alias starting with `!` runs a shell command, e.g. `git config --global alias.root '!pwd'`.

## Real-world use

- Create short aliases for commands you type many times a day, e.g. `git config --global alias.st status` or `alias.sw switch`.
- Use local aliases for repository-specific helpers that make no sense elsewhere.
- Tip: don't alias away commands you are still learning; knowing the full command helps when you are on a machine without your config.
