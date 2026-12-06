# Learn: terminal shortcuts

Bash reads your typing through **readline**. Readline uses Emacs-style key
bindings by default. The same keys work in `python3`, `mysql`, `psql`, `gdb`,
and many other prompts, so you learn them once and use them everywhere.

Notation: `Ctrl+A` = hold Control, press A. `Alt+B` = hold Alt (or press
and release `Esc`, then B). On macOS terminals enable "Use Option as Meta".

The full table is in `reference/01_terminal_shortcuts.md` in the repo.

---

## 1. Moving the cursor

| Keys | Moves to |
|------|----------|
| `Ctrl+A` | start of the line |
| `Ctrl+E` | end of the line |
| `Ctrl+B` / `Ctrl+F` | one character back / forward (same as ← →) |
| `Alt+B` / `Alt+F` | one **word** back / forward |
| `Ctrl+XX` | toggle between the start of the line and the cursor |

Typical use: you typed a long command and forgot `sudo`. Press `Ctrl+A`,
type `sudo `, then Enter. You don't need to press End first: Enter runs
the whole line wherever the cursor is.

## 2. Deleting (killing) and pasting (yanking)

Readline calls deleting "killing" and pasting "yanking". Killed text goes
into the **kill ring** (a clipboard that is separate from the system one).

| Keys | Deletes |
|------|---------|
| `Ctrl+U` | from the cursor to the **start** of the line |
| `Ctrl+K` | from the cursor to the **end** of the line |
| `Ctrl+W` | the word before the cursor (up to the previous space) |
| `Alt+D` | the word after the cursor |
| `Alt+Backspace` | the word before the cursor (stops at `/` and `.`, handy in paths) |
| `Ctrl+D` | the character under the cursor (on an empty line: EOF, see below) |
| `Ctrl+Y` | **paste** the last killed text |
| `Alt+Y` | right after `Ctrl+Y`: cycle through older kills |
| `Ctrl+_` | undo |

Trick: you typed half a command and realise you need to run something else
first. Press `Ctrl+U`, run the other command, then `Ctrl+Y` brings your
half-typed command back.

## 3. Other editing keys

| Keys | Effect |
|------|--------|
| `Ctrl+T` | swap the two characters before the cursor (`sl` → `ls`) |
| `Alt+T` | swap the two words before the cursor |
| `Alt+U` / `Alt+L` / `Alt+C` | UPPERCASE / lowercase / Capitalise the next word |
| `Ctrl+X Ctrl+E` | open the line in `$EDITOR`. Save and quit to run it. Great for long one-liners |
| `Alt+.` | insert the last argument of the previous command (press again for older ones) |

## 4. History

Bash saves your commands to `~/.bash_history` when the shell exits.

| Keys / command | Effect |
|----------------|--------|
| `↑` / `Ctrl+P` | previous command |
| `↓` / `Ctrl+N` | next command |
| `Ctrl+R` | reverse **search**: type part of a command. `Ctrl+R` again finds an older match. Enter runs it. `→` or `Ctrl+E` lets you edit it first. `Ctrl+G` cancels |
| `Ctrl+S` | search forward (often disabled because it also pauses output, see below) |
| `history` | numbered list of past commands |
| `history 20` | the last 20 |
| `history \| grep ssh` | search the history with grep |
| `history -c` | clear this shell's history |
| `history -r` | re-read `~/.bash_history` into this shell |
| `history -a` | append this shell's new commands to the file now |
| `fc` | open the last command in `$EDITOR`. Save and quit to run the edited version. Handy for fixing a multi-line heredoc |
| `fc -2` / `fc 512` / `fc ssh` | same for the one before last (`-1` = last) / number 512 in `history` / the latest starting with `ssh` |
| `fc -l` | list the last 16 commands (like `history`) |
| `fc -s` | re-run the last command without editing. `fc -s foo=bar` swaps text first |

Useful settings for `~/.bashrc`:

```bash
HISTSIZE=10000            # commands kept in memory
HISTFILESIZE=20000        # lines kept in ~/.bash_history
HISTCONTROL=ignoreboth    # skip duplicates and commands starting with a space
HISTTIMEFORMAT='%F %T '   # show timestamps in `history`
shopt -s histappend       # append to the file instead of overwriting it
```

To change a setting, edit `~/.bashrc` in an editor (`nano ~/.bashrc`,
`vim ~/.bashrc`), or append a line from the shell. `>>` adds to the end of
a file, and when a variable is set twice, the **later** line wins:

```bash
echo 'HISTSIZE=10000' >> ~/.bashrc   # overrides an earlier HISTSIZE=1000
source ~/.bashrc                     # reload it in this shell
```

`ignoreboth` has a useful side effect: a command that starts with a space
is not saved. Use that for commands that contain a secret.

## 5. History expansion (`!`)

Bash expands these **before** it runs the command. Add `:p` at the end to
print the expansion without running it (`!ssh:p`).

| Syntax | Means |
|--------|-------|
| `!!` | the whole previous command. `sudo !!` is the classic one |
| `!$` | last argument of the previous command |
| `!^` | first argument of the previous command |
| `!*` | all arguments of the previous command |
| `!n` | command number *n* from `history` |
| `!-2` | the command before the previous one |
| `!ssh` | most recent command starting with `ssh` |
| `!?log?` | most recent command containing `log` |
| `^old^new` | rerun the previous command with the first `old` replaced by `new` |
| `!!:gs/old/new/` | same, but replace every occurrence |

```bash
mkdir -p /srv/app/releases/v2
cd !$                       # cd /srv/app/releases/v2
cat /etc/nginx/nginx.conf
vim !$                      # same file
apt install htop            # Permission denied
sudo !!                     # sudo apt install htop
```

## 6. Job control: controlling running programs

| Keys / command | Effect |
|----------------|--------|
| `Ctrl+C` | send **SIGINT**: ask the foreground program to stop |
| `Ctrl+Z` | send **SIGTSTP**: suspend (pause) it. You get the prompt back |
| `Ctrl+\` | send **SIGQUIT**: stronger than Ctrl+C, may dump core |
| `Ctrl+D` | end of input (EOF). On an empty prompt it logs you out |
| `jobs` | list this shell's jobs: `[1]+ Stopped sleep 100` |
| `bg` / `bg %2` | continue a stopped job **in the background** |
| `fg` / `fg %2` | bring a job back to the **foreground** |
| `cmd &` | start a command in the background right away |
| `kill %1` | kill job 1 (the `%` means job number, not PID) |
| `kill -STOP %1` | pause a **background** job (Ctrl+Z only reaches the foreground). `-TSTP` is the catchable Ctrl+Z version |
| `kill -STOP <pid>` / `kill -CONT <pid>` | pause / resume any process by PID, e.g. from another terminal |
| `disown %1` | detach the job from the shell so it survives logout |
| `nohup cmd &` | run cmd immune to hang-up; output goes to `nohup.out` |
| `wait` | wait until all background jobs have finished |

Typical case: you started a long `tar` in the foreground and need your
prompt back. Press `Ctrl+Z`, then `bg`. Now it keeps running and you can
keep working.

The other way round: a job runs in the background and you want to pause
it. Ctrl+Z does nothing here, so send the signal yourself with
`kill -STOP %1`, or use `fg %1` and then press `Ctrl+Z`. `jobs` now shows it
as `Stopped`, and `bg` or `fg` resumes it. `kill -CONT` resumes it too, but
leaves it in the background.

Jobs belong to **your shell**. Other terminals see them only as processes
(`ps`, `pgrep`). When you close the terminal, the jobs get SIGHUP and
usually die, unless you used `nohup`, `disown`, `tmux` or `screen`.

## 7. Completion

| Keys | Effect |
|------|--------|
| `Tab` | complete a command, path, variable (`$HO`→`$HOME`), user (`~al`→`~alice`) |
| `Tab Tab` | show all candidates when there is more than one |
| `Alt+?` | same as Tab Tab |
| `Alt+*` | insert **all** candidates |

The `bash-completion` package also completes options and arguments
(`systemctl rest<Tab>`, `git checkout <Tab>`, `kill -<Tab>`).

## 8. Screen and output

| Keys | Effect |
|------|--------|
| `Ctrl+L` | clear the screen (the line you are typing stays). Same as `clear` |
| `Ctrl+S` | **freeze** the output (flow control) |
| `Ctrl+Q` | unfreeze it. If your terminal seems dead, try Ctrl+Q first |
| `reset` | fix a terminal garbled by binary output (e.g. after `cat` of a binary) |

`stty -ixon` in `~/.bashrc` turns off Ctrl+S freezing, so `Ctrl+S` works
as forward history search instead.

## 9. Cheat sheet

**Move**

| Keys | Does |
|---|---|
| `Ctrl+A` / `Ctrl+E` | start / end of line |
| `Alt+B` / `Alt+F` | word back / forward |
| `Ctrl+XX` | toggle between start and cursor |

**Delete and paste**

| Keys | Does |
|---|---|
| `Ctrl+U` | delete to start |
| `Ctrl+K` | delete to end |
| `Ctrl+W` | delete word back |
| `Alt+D` | delete word forward |
| `Ctrl+Y` | paste (`Alt+Y` cycles older) |
| `Ctrl+_` | undo |

**History**

| Keys | Does |
|---|---|
| `Ctrl+R` | search history |
| `!!` | last command |
| `!$` | last argument |
| `!*` | all arguments |
| `^a^b` | rerun last, replacing a with b |
| `Alt+.` | insert last arg (repeat for older) |
| `fc` | edit last command |
| `fc -2` / `fc 512` | edit earlier / by number |
| `fc -l` | list history |

**Jobs**

| Keys | Does |
|---|---|
| `Ctrl+C` | stop the program |
| `Ctrl+Z` | pause it |
| `bg` / `fg` | resume in background / foreground |
| `cmd &` | start in background |
| `jobs` | list jobs |
| `kill %1` | kill job 1 |
| `kill -STOP %1` / `kill -CONT PID` | pause / resume a background job |
| `disown` | detach job from the shell |

**Screen and editing**

| Keys | Does |
|---|---|
| `Ctrl+L` | clear screen |
| `Ctrl+S` / `Ctrl+Q` | freeze / unfreeze output |
| `Ctrl+D` | end of input, logout |
| `Ctrl+X Ctrl+E` | edit command in `$EDITOR` |
