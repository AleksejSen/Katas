# Hints: tmux

**B1** `tmux new-session -d -s work -n editor` creates the session and its
first window without attaching. `tmux new-window -t work -n logs` adds the
second. Inside tmux, `Ctrl+B ,` renames the current window.

**B2** `tmux split-window -h -t work:logs` splits it from outside. Then
`tmux send-keys -t work:logs 'tail -f ~/practice/e16/app.log' Enter`.
Or attach, go to `logs`, `Ctrl+B %`, type the command.

**B3** `tmux new -s job`, run `~/practice/e16/backup.sh`, `Ctrl+B d`.
Back outside, `tmux ls` still shows `job`. `tmux attach -t job` after 40 s.
Or in one go: `tmux new -d -s job '~/practice/e16/backup.sh; bash'`.

**B4** `tmux attach -t incident`, then `Ctrl+B [` for copy mode. Search
backwards: `Ctrl+R` (emacs keys, the default) or `?` (vi keys), type
`ERROR`, Enter. Without attaching:
`tmux capture-pane -p -S - -t incident | grep ERROR`.

**B5** `tmux kill-session -t old-debug`

**B6** The lines are `set -g prefix C-a`, `unbind C-b`,
`bind C-a send-prefix`, `set -g mouse on`, `set -g base-index 1`, and
`bind r source-file ~/.tmux.conf`. Load with `tmux source-file ~/.tmux.conf`
(works from outside tmux, too). Check with `tmux show -g prefix`.

**B7** Two commands: `break-pane` (pane → its own window, key `!`) and
`join-pane` (pane → into another window). From outside:
`tmux break-pane -s shuffle:code.1 -n notes` and
`tmux join-pane -h -s shuffle:build -t shuffle:code`. `-s` is the pane that
moves, `-t` is where it goes. `tmux list-panes -t shuffle:code -F
'#{pane_index} #{pane_current_command}'` shows which pane is which.

**Quiz** `d c n % " [ z ,` and `tmux attach -t work`, `tmux ls`; then `! m`
and `tmux join-pane -s shuffle:build -t shuffle:code`.

**B8:** `setw -g mode-keys vi`, and rebind the split keys:
`bind % split-window -h -c "#{pane_current_path}"` (same for `"` with `-v`).
Check with `tmux list-keys -T prefix %`.

**Q14:** `tmux new -A -s NAME`: `-A` attaches if the session exists.
