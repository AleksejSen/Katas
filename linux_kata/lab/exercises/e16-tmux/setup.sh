#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# tmux as student, with student's HOME (for ~/.tmux.conf) and socket
T() { runuser -u student -- env HOME=/home/student tmux "$@"; }

fresh_dirs
for s in work job incident old-debug shuffle; do T kill-session -t "=$s" 2>/dev/null; done

# Task 2: a log file to follow
for i in $(seq 1 20); do
    echo "$(date -u +%FT%T) INFO app: heartbeat $i"
done > "$P/app.log"

# Task 3: a slow job that must survive a detach
cat > "$P/backup.sh" <<'JOB'
#!/bin/bash
# Pretend backup: takes about 40 seconds. Run it inside tmux, then detach.
[[ -z $TMUX ]] && echo "WARNING: you are not inside tmux. Closing this terminal kills the backup."
for i in $(seq 1 40); do
    printf '\rcopying... %3d%%' $((i * 100 / 40))
    sleep 1
done
echo
session=$(tmux display-message -p '#S' 2>/dev/null)
echo "backup finished in tmux session: ${session:-none}" | tee ~/practice/e16/backup.done
JOB
chmod 755 "$P/backup.sh"

# Task 4: a session whose scrollback hides the answer
code=$(( RANDOM % 9000 + 1000 ))
echo "$code" > "$STATE/ticket"
replay=$(mktemp /tmp/replay.XXXXXX)
cat > "$replay" <<REPLAY
#!/bin/bash
rm -f -- "\$0"     # gone once started: the answer only lives in the scrollback
for i in \$(seq 1 1200); do
    t=\$(printf '2026-11-22T03:%02d:%02d' \$((i / 60 % 60)) \$((i % 60)))
    if (( i == 211 )); then
        echo "\$t ERROR payment-api: upstream timeout, opened ticket INC-$code"
    elif (( i % 97 == 0 )); then
        echo "\$t WARN  payment-api: slow response (\$((i % 900 + 600)) ms)"
    else
        echo "\$t INFO  payment-api: GET /v1/charge/\$i 200"
    fi
done
echo "--- end of log replay. The ERROR line scrolled away: find it in copy mode ---"
exec bash
REPLAY
chmod 755 "$replay"
chown student:student "$replay"
T new-session -d -s incident -x 160 -y 40 "$replay"

# Task 5: a forgotten session to clean up
T new-session -d -s old-debug "bash"

# Task 7: panes in the wrong windows
printf '%s\n' "Notes for today" "- move this pane into its own window" \
    "- put the build log next to the shell" > "$P/notes.txt"
for i in $(seq 1 15); do echo "[build] step $i/15 ok"; done > "$P/build.log"
chown student:student "$P/notes.txt" "$P/build.log"
T new-session -d -s shuffle -n code -x 160 -y 40 "bash"
T split-window -h -t =shuffle:code "less $P/notes.txt"
T new-window -d -t =shuffle -n build "tail -f $P/build.log"

give_to_student
