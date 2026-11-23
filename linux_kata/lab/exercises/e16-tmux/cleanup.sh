#!/usr/bin/env bash
# Stop the tmux sessions started by setup.sh (the student's own are left alone)
for s in incident old-debug shuffle; do
    runuser -u student -- env HOME=/home/student tmux kill-session -t "=$s" 2>/dev/null
done
true
