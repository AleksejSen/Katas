# Git kata: Aliases

While working, we tend to write a lot of commands. This can get tedious, especially when the commands are rather long. Git allows you to create an alias for commands, dramatically shortening the time spent typing them and reducing the risk of doing typos.

Aliases are stored in your git config and can thus be system, global or local. System is valid for every user on the machine, global config is tied to your user, while local config lives inside a specific repository.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. View your config by running `git config --list`
2. Add a new global alias\
 `git config --global alias.lol 'log --oneline --graph --all'`\
 This allows you to call `git lol` as an alternative to `git log --oneline --graph --all`
3. Run your alias `git lol`
4. Run the full command `git log --oneline --graph --all`\
Are there any difference in the output?
5. Create another alias, this time local, that lists commits where you are the author\
`git config --local alias.lome "log --author=\"$(git config --get user.name)\""`
6. Run your alias `git lome`\
 What does it show?
7. View your git config and its sources by running `git config --list --show-origin`\
 Can you find your alias configurations?
8. Try running `git lome` in a different git repository\
 Does it work?
9. Remove your `git lol` alias by running `git config --global --unset alias.lol`

## Useful commands

- `git config --list`
- `git config --list --show-origin`
- `git config --get <configuration>`
- `git config --unset <configuration>`

## Commands explained

| Command | Important flags / variants | What it does |
|---|---|---|
| `git config --list` | `--global`, `--local`, `--show-origin` | Lists every config value Git currently sees. With `--show-origin` each line is prefixed with the file it comes from, e.g. `file:/home/you/.gitconfig` or `file:.git/config`. |
| `git config --global alias.<name> '<cmd>'` | | Stores an alias in your user config, so it works in every repository. Example: `git config --global alias.lol 'log --oneline --graph --all'` |
| `git config --local alias.<name> '<cmd>'` | | Stores an alias in `.git/config` of the current repository only. |
| `git config --get <key>` | | Prints one value, e.g. `git config --get user.name`. Used inside `$(...)` to build the `lome` alias. |
| `git config --unset <key>` | `--global` / `--local` | Removes a value from the given config file. Example: `git config --global --unset alias.lol` |
| `git log --oneline --graph --all` | | Compact one-line-per-commit history of all branches drawn as a graph. |
| `git log --author=<pattern>` | | Shows only commits whose author matches the pattern (a substring/regex of name or email). Example: `git log --author="John"` |

Extra: an alias starting with `!` runs a shell command, e.g. `git config --global alias.root '!pwd'`.

## Concepts

- **Aliases are just config entries** under the `alias.` section; `git lol` is expanded to `git log --oneline --graph --all` before running, so the output is identical.
- **Config scope matters**: a `--global` alias works in every repository for your user; a `--local` alias lives in `.git/config` and only works in that repository (that is why `git lome` fails elsewhere with "is not a git command").
- **Shell expansion happens at creation time**: in `"log --author=\"$(git config --get user.name)\""` the `$(...)` is expanded by your shell when you create the alias, so your *current* name is written literally into the config.
- **Precedence**: if the same key exists at several levels, local overrides global, which overrides system.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. The repo has two commits on `master` that touch `dummy.txt`.

1. Inspect your config:

   ```bash
   git config --list
   ```

2. Add and use a global alias, then compare with the full command:

   ```bash
   git config --global alias.lol 'log --oneline --graph --all'
   git lol
   git log --oneline --graph --all
   ```

   Both show the same two commits ("adding more content to dummy.txt" on top of "dummy commit").

3. Create a local alias that filters by your author name and run it:

   ```bash
   git config --local alias.lome "log --author=\"$(git config --get user.name)\""
   git lome
   ```

   It lists both commits, because you authored them during setup.

4. Find where the aliases are stored:

   ```bash
   git config --list --show-origin | grep alias
   ```

   `alias.lol` comes from your global file (e.g. `~/.gitconfig`), `alias.lome` from `.git/config`.

5. Try the local alias in another repository:

   ```bash
   cd /some/other/repo
   git lome   # fails: 'lome' is not a git command
   cd -
   ```

6. Clean up the global alias (it would otherwise stay on your machine):

   ```bash
   git config --global --unset alias.lol
   git config --get alias.lol   # prints nothing now
   ```

</details>

## Real-world use

- Create short aliases for commands you type many times a day, e.g. `git config --global alias.st status` or `alias.sw switch`.
- Use local aliases for repository-specific helpers that make no sense elsewhere.
- Tip: don't alias away commands you are still learning; knowing the full command helps when you are on a machine without your config.
