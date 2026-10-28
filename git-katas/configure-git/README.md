# Git Kata: Configuring Git

This kata has no `setup.sh` script. Just read and follow along.

## Downloading and Installing on Windows

* Download at [https://git-scm.com/download/win](https://git-scm.com/download/win) (or use [Chocolatey](https://chocolatey.org/))
* Install using the pre-selected defaults
* After installation, open Git Bash for following configuration steps

## Git Initial Configuration

Git wants to know who it should write as the committer of changes etc.
In order to do that, configure user name and user email towards Git with the following commands:

1. `git config --global user.name "John Doe"`
2. `git config --global user.email "johndoe@example.com`

### Editor setup

Sometimes Git needs you to edit a file it creates e.g. the message of a commit you create.
As default, Git is configured with VIM, but that has a steep learning curve, so you might be better off with another tool of yor liking:

If you want to use the cli based editor nano:
- `git config --global core.editor nano`

For the Windows peeps:
- `git config --global core.editor notepad`

Or alternatively other tools you already are familiar with:

- `git config --global core.editor "'C:/Program Files/Notepad++/notepad++.exe' -multiInst -notabbar -nosession -noPlugin"`
- `git config --global core.editor "atom --wait"`
- `git config --global core.editor "code --wait"`

### Aliases

You can set up aliases as such:
* `git config --global alias.lol 'log --oneline --graph --all'`

This might be useful to you when you look at the Git graph.
Paste that into your terminal, and try it out with `git lol`.

More on aliases can be found in the alias kata.

### SSH authentication

- See https://help.github.com/articles/generating-an-ssh-key for details about authenticating against SSH-enabled repositories
- Or run `ssh-keygen` to generate a SSH key pair in `%USERPROFILE%/.ssh/`:

  `ssh-keygen -t rsa -b 4096 -C "johndoe@example.com"`

  This generates public/private keys named `id_rsa.pub`/`id_rsa`, respectively)
- The public key `id_rsa.pub` needs to be uploaded to your repo server:
  - For GitHub, this is in _Settings_ -> _SSH and GPG keys_
  - For BitBucket server, this is in _Manage Account_ -> _SSH Keys_

## Commands explained

| Command | Important flags / variants | What it does |
|---|---|---|
| `git config` | `--global`, `--local`, `--system` | Reads or writes a configuration value. `--global` writes to your user file (`~/.gitconfig`), `--local` (the default inside a repo) writes to `.git/config` of the current repository, `--system` writes to the machine-wide file. Example: `git config --global user.name "John Doe"` |
| `git config --get <key>` | | Prints the effective value of a single setting. Example: `git config --get user.email` |
| `git config --list` | `--show-origin`, `--global` | Lists all settings Git sees; `--show-origin` also shows which file each value comes from. Example: `git config --list --show-origin` |
| `git config --unset <key>` | `--global` | Removes a setting. Example: `git config --global --unset core.editor` |
| `git config --global --edit` | | Opens your global config file in your configured editor so you can edit it by hand. |
| `git config --global core.editor <cmd>` | `"code --wait"` | Sets the editor Git opens for commit messages, interactive rebase etc. GUI editors need a "wait" flag so Git pauses until you close the file. |
| `git config --global alias.<name> '<command>'` | | Creates a shortcut, e.g. `git config --global alias.lol 'log --oneline --graph --all'` lets you type `git lol`. |
| `git log --oneline --graph --all` | | Shows the history of all branches as a compact graph; one line per commit. |
| `ssh-keygen` | `-t ed25519` (modern), `-t rsa -b 4096`, `-C <comment>` | Not a Git command, but creates the key pair used to authenticate to Git servers over SSH. Example: `ssh-keygen -t ed25519 -C "johndoe@example.com"` |
| `ssh -T git@github.com` | | Tests your SSH authentication against GitHub. |

## Concepts

- **Config levels**: Git reads `system` -> `global` -> `local` config files in that order; a later (more specific) level overrides an earlier one. So a repository can use a different email than your global default.
- **Identity is not authentication**: `user.name`/`user.email` are just text stamped into every commit you create. They do not log you in anywhere; authentication is done separately with SSH keys or HTTPS credentials/tokens.
- **Commits are immutable**: the author name/email is part of the commit, so set it correctly *before* committing; fixing it later means rewriting history.
- **Editor**: Git launches `core.editor` whenever it needs text from you (e.g. `git commit` without `-m`, `git rebase -i`, merge messages).
- **SSH key pair**: the private key (`id_ed25519` / `id_rsa`) stays on your machine and must never be shared; only the `.pub` file is uploaded to the server.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

This kata has no setup; you configure your own machine.

1. Set your identity:

   ```bash
   git config --global user.name "John Doe"
   git config --global user.email "johndoe@example.com"
   ```

2. Pick an editor you are comfortable with (example: nano or VS Code):

   ```bash
   git config --global core.editor nano
   # or
   git config --global core.editor "code --wait"
   ```

3. Add a handy alias and try it in any repository:

   ```bash
   git config --global alias.lol 'log --oneline --graph --all'
   git lol
   ```

4. Check the result and where each value lives:

   ```bash
   git config --list --show-origin
   git config --get user.name
   ```

   You should see your name, email, editor and alias coming from your global config file (e.g. `~/.gitconfig`).

5. (Optional) Create an SSH key and test it after uploading the `.pub` file to your Git host:

   ```bash
   ssh-keygen -t ed25519 -C "johndoe@example.com"
   cat ~/.ssh/id_ed25519.pub   # copy this into the server's SSH key settings
   ssh -T git@github.com
   ```

</details>

## Real-world use

- Set up `user.name`/`user.email` once on every new machine; override per repository with `git config --local user.email work@example.com` when you use a work address for work projects.
- Keep your `~/.gitconfig` (aliases, editor) in a dotfiles repository so every machine behaves the same.
- Safety tip: never share or commit your private SSH key; protect it with a passphrase.
