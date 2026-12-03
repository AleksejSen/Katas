# Learn: setting up git

Git reads its settings from plain text files. You set a few of them once
per machine (who you are, which editor to use) and then forget about them.
This guide explains where settings live, how to read and change them, and
how to make your own git commands with aliases.

---

## 1. Who you are

Every commit stores an **author** (name + email) and a date. Git takes the
name and email from your settings:

```bash
git config --global user.name  "Ada Lovelace"
git config --global user.email "ada@example.com"
```

- This is **not** a login. It is text written into each commit. Anyone can
  put any name there; logging in to GitHub or GitLab works with SSH keys
  or tokens (and proving who made a commit is what signed commits are for,
  exercise e22).
- Set it **before** you commit. The author is part of the commit, and a
  commit never changes: fixing the name later means rewriting history
  (exercise e06).
- Without a name and email, `git commit` stops with
  `Author identity unknown *** Please tell me who you are.`

## 2. The editor

Git opens an editor when it needs text from you: `git commit` without
`-m`, `git rebase -i`, the message of a merge commit.

```bash
git config --global core.editor nano      # simple
git config --global core.editor vim
git config --global core.editor "code --wait"   # VS Code: wait until the file is closed
```

Without `core.editor`, git uses `$GIT_EDITOR`, `$VISUAL`, `$EDITOR` and
finally `vi`. If you ever find yourself stuck in vi: press `Esc`, type
`:wq` and Enter to save and quit, or `:q!` to quit without saving.

In nano: write the message, `Ctrl+O` Enter to save, `Ctrl+X` to quit.
Saving an **empty** commit message cancels the commit.

## 3. Three levels of settings

| Level | File | Option | Applies to |
|-------|------|--------|-----------|
| system | `/etc/gitconfig` | `--system` | every user on the machine |
| global | `~/.gitconfig` | `--global` | all your repositories |
| local | `.git/config` | `--local` (the default) | one repository |

Git reads them in that order: system, global, local. When the same setting
appears in several files, **the last one read wins**, so a repository can
override your global setting. That is how you use a work email in work
repositories:

```bash
cd ~/work/project
git config user.email ada@company.example      # no --global: only this repository
```

Writing needs a level: without an option, `git config` writes to the
**local** file of the repository you are in. Outside a repository that
fails with `fatal: not in a git directory`.

## 4. Reading settings

```bash
git config user.email                 # the value git will use (after all levels)
git config --get user.email           # the same
git config --global user.email        # only what the global file says
git config --list                     # every setting git sees, all levels
git config --list --show-origin       # ... with the file each one comes from
git config --show-origin user.email   # where does this one value come from?
```

`--show-origin` answers "why does git use this value?":

```
$ git config --list --show-origin
file:/etc/gitconfig     init.defaultbranch=main
file:/home/student/.gitconfig   user.name=Ada Lovelace
file:/home/student/.gitconfig   user.email=ada@example.com
file:.git/config        core.repositoryformatversion=0
file:.git/config        user.email=ada@company.example
```

`user.email` appears twice. Git reads top to bottom, so the local
`ada@company.example` wins.

Setting names are `section.key`. Section and key are not case-sensitive:
`init.defaultBranch` and `init.defaultbranch` are the same setting.

## 5. Changing and removing settings

```bash
git config --global core.editor vim       # set (or overwrite)
git config --global --unset core.editor   # remove
git config --global --edit                # open ~/.gitconfig in your editor
```

The files are plain text in INI format, and you can edit them by hand:

```ini
[user]
	name = Ada Lovelace
	email = ada@example.com
[core]
	editor = nano
[alias]
	st = status
	lg = log --oneline --graph --all
```

`git config --global alias.st status` writes exactly the `st = status`
line above.

## 6. Aliases: your own git commands

An alias is a setting in the `alias` section. `git NAME` is replaced by
the alias value before git runs it:

```bash
git config --global alias.st status
git config --global alias.lg 'log --oneline --graph --all'
git config --global alias.last 'log -1 HEAD'
git config --global alias.unstage 'restore --staged'
```

```
$ git st              # = git status
$ git lg              # = git log --oneline --graph --all
$ git unstage foo.txt # = git restore --staged foo.txt
```

Arguments after the alias are appended, as in `git unstage foo.txt`.
Quote the value when it contains spaces.

**Shell aliases** start with `!`. Everything after it runs as a shell
command, from the **top folder** of the repository:

```bash
git config --global alias.root '!pwd'                         # top folder
git config --global alias.visible '!git status --short | wc -l'  # pipes are allowed
```

A local alias (without `--global`) works only in that one repository.
Elsewhere git says `'name' is not a git command`.

Don't alias away commands you are still learning. Type the full command
until you know it, then shorten it.

## 7. Settings worth knowing

```bash
git config --global init.defaultBranch main   # name of the first branch in git init
git config --global pull.rebase false         # how git pull combines work (e15)
git config --global color.ui auto             # colours (the default)
git config --global core.autocrlf input       # line endings on Windows/WSL (e20)
git config --global help.autocorrect prompt   # "did you mean ...?" offers to run it
```

`git help config` lists all of them; `git help <command>` opens the manual
page of any command.

---

## Cheat sheet

| Task | Command |
|------|---------|
| set identity | `git config --global user.name "N"` / `user.email "e"` |
| set editor | `git config --global core.editor nano` |
| value git uses | `git config KEY` |
| all settings + files | `git config --list --show-origin` |
| where one value comes from | `git config --show-origin KEY` |
| repository-only setting | `git config KEY VALUE` (inside the repo) |
| remove | `git config --global --unset KEY` |
| edit by hand | `git config --global --edit` |
| alias | `git config --global alias.NAME 'command args'` |
| shell alias | `git config --global alias.NAME '!shell command'` |
| top folder of the repo | `git rev-parse --show-toplevel` |
