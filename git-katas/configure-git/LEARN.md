# Learn: Configuring Git

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Config levels**: Git reads `system` -> `global` -> `local` config files in that order; a later (more specific) level overrides an earlier one. So a repository can use a different email than your global default.
- **Identity is not authentication**: `user.name`/`user.email` are just text stamped into every commit you create. They do not log you in anywhere; authentication is done separately with SSH keys or HTTPS credentials/tokens.
- **Commits are immutable**: the author name/email is part of the commit, so set it correctly *before* committing; fixing it later means rewriting history.
- **Editor**: Git launches `core.editor` whenever it needs text from you (e.g. `git commit` without `-m`, `git rebase -i`, merge messages).
- **SSH key pair**: the private key (`id_ed25519` / `id_rsa`) stays on your machine and must never be shared; only the `.pub` file is uploaded to the server.

## Commands

### `git config`

Reads or writes a configuration value. `--global` writes to your user file (`~/.gitconfig`), `--local` (the default inside a repo) writes to `.git/config` of the current repository, `--system` writes to the machine-wide file.

Variants: `--global`, `--local`, `--system`

```bash
git config --global user.name "John Doe"
```

### `git config --get <key>`

Prints the effective value of a single setting.

```bash
git config --get user.email
```

### `git config --list`

Lists all settings Git sees; `--show-origin` also shows which file each value comes from.

Variants: `--show-origin`, `--global`

```bash
git config --list --show-origin
```

### `git config --unset <key>`

Removes a setting.

Variants: `--global`

```bash
git config --global --unset core.editor
```

### `git config --global --edit`

Opens your global config file in your configured editor so you can edit it by hand.

### `git config --global core.editor <cmd>`

Sets the editor Git opens for commit messages, interactive rebase etc. GUI editors need a "wait" flag so Git pauses until you close the file.

Variants: `"code --wait"`

### `git config --global alias.<name> '<command>'`

Creates a shortcut, e.g. `git config --global alias.lol 'log --oneline --graph --all'` lets you type `git lol`.

### `git log --oneline --graph --all`

Shows the history of all branches as a compact graph; one line per commit.

### `ssh-keygen`

Not a Git command, but creates the key pair used to authenticate to Git servers over SSH.

Variants: `-t ed25519` (modern), `-t rsa -b 4096`, `-C <comment>`

```bash
ssh-keygen -t ed25519 -C "johndoe@example.com"
```

### `ssh -T git@github.com`

Tests your SSH authentication against GitHub.

## Real-world use

- Set up `user.name`/`user.email` once on every new machine; override per repository with `git config --local user.email work@example.com` when you use a work address for work projects.
- Keep your `~/.gitconfig` (aliases, editor) in a dotfiles repository so every machine behaves the same.
- Safety tip: never share or commit your private SSH key; protect it with a passphrase.
