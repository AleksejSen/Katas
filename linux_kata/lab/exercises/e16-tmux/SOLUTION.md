# Solution: tmux

```bash
A=~/answers/e16

# B1 + B2: build the workspace from outside, without attaching
tmux new-session -d -s work -n editor
tmux new-window  -t work -n logs
tmux split-window -h -t work:logs
tmux send-keys   -t work:logs 'tail -f ~/practice/e16/app.log' Enter
tmux attach -t work            # have a look, then Ctrl+B d

# B3: run the job in its own session, detached
tmux new-session -d -s job ~/practice/e16/backup.sh
#   (interactive way: tmux new -s job, run the script, Ctrl+B d)
sleep 45; cat ~/practice/e16/backup.done

# B4: dump the whole scrollback and search it
tmux capture-pane -p -S - -t incident | grep -o 'INC-[0-9]*' > $A/ticket
#   (interactive way: tmux attach -t incident, Ctrl+B [, Ctrl+R or ?, ERROR)

# B5
tmux kill-session -t old-debug

# B6
cat > ~/.tmux.conf <<'CONF'
set -g prefix C-a
unbind C-b
bind C-a send-prefix
set -g mouse on
set -g base-index 1
bind r source-file ~/.tmux.conf \; display-message "config reloaded"
CONF
tmux source-file ~/.tmux.conf
# B8
cat >> ~/.tmux.conf <<'CONF'
setw -g mode-keys vi
bind % split-window -h -c "#{pane_current_path}"
bind '"' split-window -v -c "#{pane_current_path}"
CONF
tmux source-file ~/.tmux.conf

# B7: break-pane moves a pane out, join-pane moves one in
tmux break-pane -d -s shuffle:code.1 -t shuffle: -n notes   # pane 1 is the less pane; -t: else it lands in the last-used session
tmux join-pane  -h -s shuffle:build -t shuffle:code
#   (interactive: in code, select the less pane, Ctrl+B ! then Ctrl+B , notes;
#    go to build, Ctrl+B m; go to code, Ctrl+B : join-pane -h)

# Quiz
echo d  > $A/q1
echo c  > $A/q2
echo n  > $A/q3
echo %  > $A/q4
echo '"' > $A/q5
echo '[' > $A/q6
echo z  > $A/q7
echo ,  > $A/q8
echo 'tmux attach -t work' > $A/q9
echo 'tmux ls'             > $A/q10
echo '!' > $A/q11
echo m   > $A/q12
echo 'tmux join-pane -s shuffle:build -t shuffle:code' > $A/q13
echo 'tmux new -A -s work' > $A/q14
```

Notes:

- When `backup.sh` is started as the session's command (no shell around
  it), the session closes when the script ends. The check only needs
  `backup.done`.
- `-S -` in `capture-pane` means "from the start of the history".
  Without it you only get the visible screen.
- `break-pane` and `join-pane` move the running process with the pane:
  `less` and `tail` keep going, nothing restarts. If you used
  `~/.tmux.conf` from B6, panes are numbered from 0 still (only windows
  start at 1), so the less pane is `code.1`.
- `-t =work` matches the name exactly. Plain `-t work` also matches a
  session that only *starts* with `work`.
