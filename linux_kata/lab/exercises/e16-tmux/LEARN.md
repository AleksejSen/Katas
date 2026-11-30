# Learn: tmux, the terminal multiplexer

On a server you usually have one SSH connection and one shell. tmux turns
that into many shells that **keep running when you disconnect**. It is the
first thing many admins start after logging in.

- Long jobs (backups, upgrades, migrations) survive a dropped connection.
- Several shells in one terminal: windows (like tabs) and panes (splits).
- Scrollback, search and copy without a mouse.
- Two people can attach to the same session and see the same screen.

`screen` is the older tool with the same idea. tmux is what you will find
(or install with `apt install tmux`) on most systems today.

---

## 1. The model: server, sessions, windows, panes

```
tmux server  (one per user, starts by itself, keeps running)
└── session "work"            ← you attach to / detach from a session
    ├── window 0 "editor"     ← like a browser tab, fills the screen
    │   └── pane              ← a shell
    └── window 1 "logs"
        ├── pane 0            ← a window split into panes
        └── pane 1
```

Your terminal is only a **client**. The shells belong to the server.
When the client goes away (you detach, close the terminal or lose SSH),
the server and every shell in it keep running.

The green **status bar** at the bottom shows the session name, the windows
(`*` marks the current one, `-` the previous one) and the time.

## 2. The prefix key

Inside tmux, every shortcut starts with the **prefix**: `Ctrl+B` by
default. Press it, **let go**, then press the command key.

```
Ctrl+B d      = press Ctrl+B, release, press d   → detach
Ctrl+B ?      = list every key binding (q to leave)
Ctrl+B Ctrl+B = send a literal Ctrl+B (to a tmux nested inside this one)
```

In the docs and in `~/.tmux.conf` the prefix is written `C-b`. `C-` means
Ctrl, `M-` means Alt.

## 3. Sessions from the command line

```bash
tmux                          # new session, named 0, 1, 2 ...
tmux new -s work              # new session named "work" (new = new-session)
tmux new -s work -n editor    # ... and name its first window
tmux new -d -s job 'cmd'      # detached (-d), running cmd instead of a shell
tmux new -A -s work           # attach to "work", create it if missing
tmux ls                       # list sessions (ls = list-sessions)
tmux attach                   # attach to the most recent session (a / at work too)
tmux attach -t work           # attach to "work" (-t = target)
tmux attach -d -t work        # ... and detach other clients from it
tmux kill-session -t work     # end a session and everything in it
tmux kill-server              # end ALL sessions
tmux rename-session -t 0 work
tmux has-session -t work      # exit status 0 if it exists (for scripts)
```

Inside tmux, `tmux new` refuses to nest. Use `Ctrl+B s` or `tmux switch -t
name` to move to another session instead.

| Key (after prefix) | Sessions |
|-----|--------|
| `d` | **detach** |
| `s` | choose a session from a list (tree view) |
| `$` | rename the session |
| `(` `)` | previous / next session |

## 4. Windows

| Key (after prefix) | Windows |
|-----|--------|
| `c` | **create** a window |
| `,` | rename the current window |
| `n` / `p` | **next** / **previous** window |
| `0` ... `9` | go to window by number |
| `l` | last (previously used) window |
| `w` | choose from a list of all windows |
| `&` | kill the window (asks first) |

A window closes when its last shell exits (`exit` or `Ctrl+D`).

## 5. Panes

| Key (after prefix) | Panes |
|-----|--------|
| `%` | split **left \| right** (side by side) |
| `"` | split **top / bottom** |
| arrows | move to the pane in that direction |
| `o` | next pane |
| `z` | **zoom**: pane fills the window; again to unzoom |
| `x` | kill the pane (asks first) |
| `!` | turn the pane into its own window |
| `Space` | cycle through layouts |
| `Ctrl+arrow` | resize (hold Ctrl, tap the arrow repeatedly) |
| `q` | show pane numbers |

Watching a log in one pane while you work in the other is the most common
use: `tail -f /var/log/syslog` left, a shell right.

### Moving panes between windows

A pane is not stuck in the window it was born in. Moving it keeps the
program inside running: an editor, a `tail -f`, a long job all come along.

| Key (after prefix) | Moving panes |
|-----|--------|
| `{` / `}` | swap the pane with the previous / next one |
| `!` | **break** the pane out into a new window of its own |
| `m` | **mark** the pane (again to unmark); the marked pane has a highlighted border |
| `.` | move the whole window to another number (asks) |

Pulling a pane *into* a window has no default key. Use the command:

```bash
tmux break-pane -s work:logs.1 -n tail     # pane → its own window, named "tail"
tmux join-pane  -s work:tail -t work:editor # pane of window "tail" → into "editor"
tmux join-pane  -h -s 3 -t 1                # same, side by side (-h) instead of stacked
tmux move-pane  -s work:2.0 -t other:1      # same as join-pane, works across sessions
tmux swap-pane  -s work:1.0 -t work:2.0     # exchange two panes, even in different windows
tmux move-window -s work:3 -t other:        # a whole window to another session
```

`-s` is the **source** (the pane that moves), `-t` the **target** (where it
goes). Leave `-s` out and tmux uses the marked pane (`Ctrl+B m`), so the
key-only way is: mark the pane, go to the target window, `Ctrl+B :` and
`join-pane`. When the last pane leaves a window, the window closes.

## 6. Copy mode: scroll, search, copy

Your terminal's own scrollbar does not work inside tmux. tmux keeps its
own history (2000 lines per pane by default).

`Ctrl+B [` enters **copy mode**. A yellow position counter appears top
right. The keys depend on `mode-keys`: **emacs** is the default, **vi** if
your `$EDITOR` contains "vi" or you set `setw -g mode-keys vi`.

| Action | emacs keys | vi keys |
|--------|-----------|---------|
| scroll | arrows, `PgUp`/`PgDn` | arrows, `k`/`j`, `Ctrl+U`/`Ctrl+D` |
| top / bottom of history | `Alt+<` / `Alt+>` | `g` / `G` |
| search backwards (up) | `Ctrl+R` | `?` |
| search forwards (down) | `Ctrl+S` | `/` |
| next / previous match | `n` / `N` | `n` / `N` |
| start selection | `Ctrl+Space` | `Space` (or `v`) |
| copy selection | `Alt+W` | `Enter` |
| leave copy mode | `q` / `Esc` | `q` |

`Ctrl+B ]` pastes what you copied. With the mouse on, the scroll wheel
enters copy mode too.

The scrollback is also available **from outside** the session:

```bash
tmux capture-pane -p -t incident            # visible screen, to stdout (-p)
tmux capture-pane -p -S - -t incident       # whole history (-S - = from the start)
tmux capture-pane -p -S -500 -t work:logs   # the last 500 lines + the screen
```

## 7. Command mode and scripting

`Ctrl+B :` opens a prompt for tmux commands, the same ones you can run as
`tmux <command>` from a shell:

```
:rename-window logs
:split-window -h
:kill-session -t old
:setw synchronize-panes on      (type in all panes at once, again "off")
```

From a shell, `-t` picks the **target**: `session`, `session:window` or
`session:window.pane`. Windows can be given by name or number.

```bash
tmux new-window   -t work -n logs                    # add a window to "work"
tmux split-window -h -t work:logs                    # split it left | right
tmux send-keys    -t work:logs.0 'tail -f app.log' Enter   # type into a pane
tmux select-window -t work:editor
tmux list-windows -t work                            # or: lsw
tmux list-panes -t work:logs -F '#{pane_index} #{pane_current_command}'
tmux display-message -p '#S'                         # current session name
```

This is how people script a whole workspace: one shell script that builds
a session with all windows and panes, then `tmux attach`.

Inside tmux, `$TMUX` is set. Scripts check it to tell whether they run in
tmux: `[[ -n $TMUX ]] && echo "inside tmux"`.

## 8. Configuration: ~/.tmux.conf

The server reads `~/.tmux.conf` **only when it starts**. After editing it,
load it into the running server:

```bash
tmux source-file ~/.tmux.conf     # from a shell
Ctrl+B :source-file ~/.tmux.conf  # from inside tmux
```

A typical config:

```
# Ctrl+A as prefix (easier to reach, the GNU screen habit)
set -g prefix C-a
unbind C-b
bind C-a send-prefix          # Ctrl+A Ctrl+A sends Ctrl+A (start of line in bash)

set -g mouse on               # click panes/windows, drag borders, wheel scrolls
set -g base-index 1           # windows start at 1 (the 0 key is far away)
setw -g pane-base-index 1     # panes too
set -g history-limit 50000    # more scrollback (new panes only)
setw -g mode-keys vi          # vi keys in copy mode

# friendlier splits that keep the current directory
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"

# prefix r: reload this file
bind r source-file ~/.tmux.conf \; display-message "config reloaded"
```

`set` sets a session option, `setw` a window option, `-g` makes it global
(the default for everything). `bind KEY command` adds a key after the
prefix, `bind -n KEY` one **without** the prefix. Check what is active:

```bash
tmux show -g prefix               # show-options
tmux show -gv mouse               # just the value: on
tmux list-keys -T prefix r        # what does prefix r do?
```

With the mouse on, selecting text with the mouse goes to tmux's buffer.
Hold **Shift** while selecting to use your terminal's own selection.

## 9. Pitfalls

- **Nested tmux** (tmux on your laptop, SSH into a server, tmux there):
  the outer tmux takes the prefix. Press it twice to reach the inner one,
  or use a different prefix on each machine.
- **Colours or keys look wrong:** tmux sets `TERM=tmux-256color` (or
  `screen`). Old servers may not know it; `export TERM=xterm-256color`.
- **Window sizes:** when two clients of different size share a session,
  the smaller one wins and the rest shows dots. `tmux attach -d` detaches
  the other client.
- **A reboot ends everything.** tmux survives a disconnect, not a restart.
- A command passed to `tmux new 'cmd'` closes its window when it ends.
  Add `; bash` (`tmux new 'cmd; bash'`) to keep it open and see the output.

## Cheat sheet

**From the shell**

| Command | Does |
|---|---|
| `tmux new -s NAME` | new session |
| `tmux new -s NAME -n WIN -d 'cmd'` | detached, window name, command |
| `tmux new -A -s NAME` | attach, or create if missing |
| `tmux ls` | list sessions |
| `tmux attach -t NAME` | attach |
| `tmux kill-session -t NAME` | kill |
| `tmux source-file ~/.tmux.conf` | reload config |
| `tmux capture-pane -p -S - -t NAME` | print pane history |
| `tmux new-window -t S -n W` | new window |
| `tmux split-window -h\|-v -t S:W` | split |
| `tmux send-keys -t S:W.P 'cmd' Enter` | type into a pane |

**Sessions and windows (after `Ctrl+B`)**

| Key | Does |
|---|---|
| `d` | detach |
| `s` | pick session |
| `$` | rename session |
| `c` | new window |
| `,` | rename window |
| `n` / `p` | next / previous window |
| `0`–`9` | go to window |
| `w` | list windows |
| `&` | kill window |
| `.` | move window |
| `?` | all keys |
| `:` | command prompt |

**Panes (after `Ctrl+B`)**

| Key | Does |
|---|---|
| `%` | split left/right |
| `"` | split top/bottom |
| arrows | move between panes |
| `z` | zoom pane |
| `x` | kill pane |
| `!` | pane to its own window |
| `{` / `}` | swap pane |
| `m` | mark pane |
| `:join-pane [-h] -s SRC -t DST` | move pane into a window |

**Copy mode (after `Ctrl+B`)**

| Key | Does |
|---|---|
| `[` | enter copy mode |
| `Ctrl+R` / `?` | search |
| `Ctrl+Space` / `Space` | start selection |
| `Alt+W` / `Enter` | copy |
| `q` | quit copy mode |
| `]` | paste |
