# Learn: the shell environment

The shell is a program (bash) that reads commands, expands them and runs
them. Knowing *how* it finds and expands commands saves a lot of confusion.

---

## 1. What runs when you type a name?

Bash looks the name up in this order:

1. **alias** (`alias ll='ls -l'`)
2. **keyword** (`if`, `for`, `while`, `[[`, `function`)
3. **function** (defined in the shell)
4. **builtin** (part of bash itself: `cd`, `echo`, `export`, `read`, `type`)
5. **file**: a program found by searching the directories in `$PATH`

```bash
type ls          # ls is aliased to `ls --color=auto'
type -a ls       # ALL matches: the alias, then /usr/bin/ls, /bin/ls
type -t cd       # one word: alias | keyword | function | builtin | file
type -P useradd  # path of the file only, ignoring aliases/functions
command -v grep  # path, or alias text, or name for builtins (POSIX, use in scripts)
which python3    # searches $PATH only (an external program, knows nothing of aliases)
whereis ls       # binary, source and man page locations
hash             # programs bash has remembered paths for; hash -r forgets them
\ls              # a backslash skips the alias for one call
command ls       # skips aliases and functions
```

`cd` **must** be a builtin: a separate program cannot change the shell's
own current directory. The same goes for `export`, `source` and `exit`.

## 2. `compgen`: ask bash what it knows

`compgen` is the builtin behind Tab completion. It prints candidate words,
one per line, so it's perfect for pipes.

| Command | Lists |
|---------|-------|
| `compgen -c` | every **command** name: aliases, builtins, functions, programs in PATH |
| `compgen -c use` | ...starting with `use` (this is what `use<Tab><Tab>` shows) |
| `compgen -b` | **builtins** |
| `compgen -k` | shell **keywords** (`if`, `then`, `case`, ...) |
| `compgen -a` | **aliases** |
| `compgen -A function` | **functions** |
| `compgen -v` | **variable** names |
| `compgen -e` | **exported** variable names (the environment) |
| `compgen -u` | **user** names (from `getent passwd`) |
| `compgen -g` | **group** names |
| `compgen -f` / `-d` | files / directories in the current directory |
| `compgen -A service` | service names (from `/etc/init.d`) |
| `compgen -A hostname` | host names (from `/etc/hosts`) |
| `compgen -A signal` | signal names (`SIGHUP`, ...) |
| `compgen -W "start stop status" st` | words from a list matching `st` |

```bash
compgen -c | sort -u | wc -l        # how many commands can I run? (sort -u: sort, drop duplicates)
compgen -b | wc -l                  # how many builtins?
compgen -c | grep -i zip            # anything zip-related installed?
compgen -c systemd- | sort -u       # all systemd-* tools
compgen -A function                 # what functions did .bashrc define?
compgen -a                          # aliases, names only (alias shows the definitions)
```

## 3. Variables

```bash
name="Alice"            # set: NO spaces around =
echo "$name"            # use: $name or ${name}
echo "${name}_backup"   # braces when text follows directly
unset name              # remove
readonly PI=3.14        # cannot be changed
echo "${user:-guest}"   # default value if unset or empty
echo "${DIR:?not set}"  # error out if unset (protects rm -rf "$DIR/")
echo "${#name}"         # length: 5
n=$((3 * 4 + 1))        # arithmetic: 13
today=$(date +%F)       # command substitution: output of a command
files=$(ls | wc -l)
```

### Shell variables vs environment variables

A plain variable lives only in the current shell. `export` puts it into
the **environment**, which is copied into every program started from that
shell (child processes).

```bash
X=1; bash -c 'echo "X=$X"'          # X=       (child doesn't see it)
export X=1; bash -c 'echo "X=$X"'   # X=1
LANG=C sort file                    # set a variable only for one command
env                                  # print the environment
printenv HOME                        # one environment variable
env -i bash                          # start with an empty environment
```

Children get a **copy**. A child can never change its parent's variables.
That's why `export` inside a script you *run* (`./setenv.sh`) does nothing to
your shell, but `source setenv.sh` does.

### Important variables

| Variable | Meaning |
|----------|---------|
| `$HOME` | your home directory |
| `$USER` | your username |
| `$PATH` | directories searched for commands, separated by `:` |
| `$PWD` / `$OLDPWD` | current / previous directory |
| `$SHELL` | your login shell |
| `$EDITOR` / `$VISUAL` | your preferred editor (used by `crontab -e`, `git`...) |
| `$PS1` | the prompt |
| `$LANG` / `$LC_ALL` | language and locale (affects sorting, dates) |
| `$HOSTNAME` | machine name |
| `$RANDOM` | a random number 0-32767 |
| `$?` | exit code of the last command |
| `$$` / `$!` | PID of this shell / of the last background job |
| `$0`, `$1`.., `$#`, `$@` | script name, arguments, argument count, all arguments |

## 4. `PATH`

```bash
echo "$PATH"                       # /usr/local/bin:/usr/bin:/bin:...
echo "$PATH" | tr ':' '\n'         # one directory per line
export PATH="$PATH:$HOME/bin"      # add a directory at the END (lowest priority)
export PATH="$HOME/bin:$PATH"      # at the START (overrides system commands)
```

The first match wins. The current directory is **not** in `PATH` (for
security), so you run local scripts as `./script.sh`. A script must be
executable (`chmod +x`) to run by name.

## 5. Exit codes, `&&` and `||`

Every command returns a number. **0 means success**, anything else means
failure. `grep` returns 1 when nothing matched. `ls` returns 2 when a file is
missing. 127 means "command not found" and 126 "not executable". 130 means
"killed with Ctrl+C" (128 + signal 2).

```bash
ls /nope; echo $?           # 2
mkdir -p d && cd d          # cd only if mkdir succeeded
grep -q root /etc/passwd || echo "no root?!"
cmd1 ; cmd2                 # cmd2 always runs
false; echo $?              # 1
true;  echo $?              # 0
set -e                      # (scripts) stop at the first failing command
```

`$?` is overwritten by **every** command, even `echo`. Save it right away:
`rc=$?`.

## 6. Quoting

| Quote | Effect |
|-------|--------|
| `'single'` | everything literal: `'$HOME'` prints `$HOME` |
| `"double"` | variables and `$(...)` expand, spaces are kept: `"$HOME"` |
| `\` | escape one character: `\$`, `\ ` |
| none | words split on spaces, globs expand. Risky with variables |

Rule of thumb: **always** write `"$var"` with double quotes. Without them,
a file name like `my file.txt` becomes two arguments.

## 7. Aliases and functions

```bash
alias ll='ls -lah'          # define
alias                        # list all
unalias ll                   # remove
alias rm='rm -i'             # safety net for interactive use

mkcd() {                     # a function: like a mini-script, runs in this shell
    mkdir -p -- "$1" && cd -- "$1"
}
type mkcd                    # shows the body
unset -f mkcd                # remove it
```

Aliases only replace the **first word** and can't take arguments in the
middle. Anything with logic or arguments should be a function.

## 8. Startup files: making it permanent

What you type at the prompt is lost when the shell exits. To keep it, put
it in a startup file:

| File | Read by |
|------|---------|
| `/etc/profile`, `/etc/profile.d/*.sh` | **login** shells, all users |
| `~/.profile` (or `~/.bash_profile`) | **login** shells (ssh, console login, `bash -l`) |
| `~/.bashrc` | **interactive non-login** shells (new terminal tab, `bash`) |
| `/etc/bash.bashrc` | interactive shells, all users |

On Debian/Ubuntu, `~/.profile` sources `~/.bashrc`, so in practice:
**put aliases, functions, PATH and exports in `~/.bashrc`.**

```bash
echo "alias ll='ls -lah'" >> ~/.bashrc     # append a line
source ~/.bashrc                            # reload it in this shell (same as: . ~/.bashrc)
```

Several lines at once: a **here-doc** feeds the lines up to `EOF` into
`cat`, and `>>` appends them (here-docs in detail: e06):

```bash
cat >> ~/.bashrc <<'EOF'
alias ll='ls -lah'
export EDITOR=vim
EOF
```

`source` (or `.`) runs a file **in the current shell**. Normal execution
(`bash file`, `./file`) runs it in a child, and its variables vanish with it.

## 9. Help for builtins

`man cd` usually fails because `cd` is part of bash. Use `help`:

```bash
help             # list of builtins
help cd          # help for one builtin
help -d compgen  # one-line description
man bash         # everything (search with /)
```

## Cheat sheet

**What is this command?**

| Command | Does |
|---|---|
| `type -t cmd` | alias, builtin, file, function, keyword |
| `type -a cmd` | all definitions |
| `type -P cmd` | path of the file |
| `command -v cmd` | path or name, for scripts |
| `which cmd` / `whereis cmd` | path / path + man pages |
| `hash -r` | forget cached paths |
| `\cmd` | run without alias |
| `help BUILTIN` | help for a builtin |

**Listing names: `compgen`**

| Command | Does |
|---|---|
| `compgen -c` | commands |
| `compgen -c PREFIX` | commands starting with PREFIX |
| `compgen -b` / `-k` / `-a` | builtins / keywords / aliases |
| `compgen -v` / `-e` | variables / exported variables |
| `compgen -u` / `-g` | users / groups |
| `compgen -A function` | functions |

**Variables**

| Command | Does |
|---|---|
| `VAR=x` | set (no spaces around `=`) |
| `export VAR` | pass to child processes |
| `env` / `printenv` | show environment |
| `unset VAR` | remove |
| `${v:-def}` | value or default |
| `$((1+2))` | arithmetic |
| `$(cmd)` | command output |
| `PATH="$HOME/bin:$PATH"` | add to PATH |

**Exit codes and quoting**

| Command | Does |
|---|---|
| `echo $?` | exit code of last command |
| `a && b` | b only if a succeeded |
| `a \|\| b` | b only if a failed |
| `a ; b` | always both |
| `'literal'` | no expansion |
| `"expand $x"` | variables expanded |

**Aliases and functions**

| Command | Does |
|---|---|
| `alias x='...'` / `unalias x` | define / remove alias |
| `f() { ...; }` | define function |
| `source ~/.bashrc` | reload config |
