# tmux: sessions that survive a dropped connection

**Scenario:** you are on a server over SSH. A backup takes an hour, the
Wi-Fi drops, and the backup dies with your shell. With **tmux** the shell
lives on the server: you detach, reconnect later and pick up where you
left off. It also gives you windows and split panes in one terminal.

Practice files: `~/practice/e16/` · Answers: `~/answers/e16/`

Read `kata learn e16` first. The setup started two tmux sessions for you:
`incident` and `old-debug` (`tmux ls`).

**Nesting:** if your own terminal already runs tmux, the lab's tmux is
nested inside it. Press the prefix **twice** (`Ctrl+B Ctrl+B`) to reach the
inner one, or detach from your outer tmux before `./lab.sh`.

---

## Part A: hands-on (nothing is checked, just do it)

1. Run `tmux`. Type `echo hello`. Detach with `Ctrl+B d`. Run `tmux ls`,
   then `tmux attach`. Your shell is still there.
2. Inside tmux: new window `Ctrl+B c`, next/previous `Ctrl+B n` / `p`,
   jump with `Ctrl+B 0`, list them with `Ctrl+B w`.
3. Split: `Ctrl+B %` (left | right) and `Ctrl+B "` (top / bottom). Move
   between panes with `Ctrl+B` + arrow keys. Zoom one with `Ctrl+B z`,
   press it again to unzoom. Close a pane with `exit`.
4. Run `seq 1 500`. Enter copy mode with `Ctrl+B [` and scroll up with
   `PgUp` or the arrows. `q` leaves copy mode.
5. Type `Ctrl+B :` and run the command `rename-window test`.
6. Move panes around. Split a window into three panes. Swap the current
   pane with its neighbours with `Ctrl+B {` and `Ctrl+B }`. Turn one pane
   into its own window with `Ctrl+B !`. Bring it back: go to the window
   you want it in and type `Ctrl+B :` then `join-pane -s 2` (the number of
   the window the pane is in now). Try the mouse-free shortcut too: mark a
   pane with `Ctrl+B m`, go to another window and run `join-pane` with no
   arguments; the marked pane moves there.
7. `exit` every shell (or `tmux kill-session`) so you start Part B clean.

## Part B: tasks (checked)

1. **Workspace.** Create a session named **`work`** with two windows named
   **`editor`** and **`logs`**.
2. **Watch a log.** Split the `logs` window into **two panes**. In one of
   them, follow `~/practice/e16/app.log` with `tail -f`.
3. **Survive a disconnect.** `~/practice/e16/backup.sh` takes about 40
   seconds. Run it inside a new session named **`job`**, detach right away
   and wait outside tmux. Reattach to see it finish. It writes
   `~/practice/e16/backup.done`.
4. **Scrollback.** In session **`incident`** a log replay has run and the
   one `ERROR` line has scrolled off the screen. The script is gone, so
   the line only exists in tmux's scrollback. Find the ticket number
   (`INC-....`) and write it to `~/answers/e16/ticket`.
5. **Clean up.** Kill the session **`old-debug`** without attaching to it.
6. **Config.** Write a `~/.tmux.conf` that:
   - makes **`Ctrl+A`** the prefix (instead of `Ctrl+B`), with
     `Ctrl+A Ctrl+A` sending a real `Ctrl+A` to the shell
   - turns the **mouse** on
   - numbers windows from **1** (`base-index`)
   - reloads the config with **prefix `r`**

   Load it into the running server (it only reads the file when it
   starts). From then on the prefix is `Ctrl+A`.
7. **Rearrange panes.** Session **`shuffle`** is a mess. Its window
   `code` has a shell and a pane reading notes in `less`, and its window
   `build` shows the build log. Fix it:
   - move the `less` pane out of `code` into its **own window named
     `notes`**
   - move the build-log pane into `code`, next to the shell, so `code`
     has **two panes: the shell and the build log**. The `build` window
     goes away by itself once its only pane has left.

   Don't quit `less` or `tail`: move the panes, don't restart them.
8. **More config.** Add two lines to `~/.tmux.conf` and reload it:
   - **vi keys** in copy mode (`mode-keys`)
   - `prefix %` and `prefix "` open the new pane in the **current pane's
     directory**, not in the directory tmux was started in

## Part C: quiz (checked)

For `q1`-`q8` and `q11`-`q12` write the key you press **after the
prefix**, like `d`. For `q9`, `q10`, `q13` and `q14` write the command.

| File | Question |
|------|----------|
| `~/answers/e16/q1` | detach from the session |
| `~/answers/e16/q2` | create a new window |
| `~/answers/e16/q3` | go to the next window |
| `~/answers/e16/q4` | split the pane into left and right |
| `~/answers/e16/q5` | split the pane into top and bottom |
| `~/answers/e16/q6` | enter copy mode (scroll back) |
| `~/answers/e16/q7` | zoom the current pane to full size and back |
| `~/answers/e16/q8` | rename the current window |
| `~/answers/e16/q9` | the command to attach to the session `work` |
| `~/answers/e16/q10` | the command to list sessions |
| `~/answers/e16/q11` | turn the current pane into its own window |
| `~/answers/e16/q12` | mark the current pane |
| `~/answers/e16/q14` | the command that attaches to session `work`, or creates it if it does not exist |
| `~/answers/e16/q13` | the command (run from a shell) that moves the pane of window `build` in session `shuffle` into window `code` |

```bash
echo d > ~/answers/e16/q1     # example of the format
```

When you are done: `kata check e16`. Stuck? `kata hint e16`.
