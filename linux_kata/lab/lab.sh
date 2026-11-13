#!/usr/bin/env bash
# Manage the Linux Kata Lab container.
set -euo pipefail

IMAGE=linux-kata-lab
NAME=linux-kata-lab
HOSTNAME=cloud-vm-01
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

running() { [[ $(docker inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null) == true ]]; }

build() { docker build -t "$IMAGE" "$HERE"; }

up() {
    docker image inspect "$IMAGE" &>/dev/null || build
    if running; then return; fi
    docker rm -f "$NAME" &>/dev/null || true
    # --init:      a real PID 1 that adopts and reaps background processes
    # SYS_PTRACE:  lets root inspect other users' processes (lsof, ss -p, /proc/PID/fd)
    # challenges are mounted read-only so edits on the host show up instantly
    docker run -d --name "$NAME" --hostname "$HOSTNAME" --init \
        --cap-add SYS_PTRACE \
        -v "$HERE/challenges:/kata/challenges:ro" \
        "$IMAGE" >/dev/null
    echo "Lab is running."
}

shell() {
    up
    docker exec -it -u student -w /home/student "$NAME" bash -l
}

case ${1:-shell} in
    build)  build ;;
    up)     up ;;
    shell)  shell ;;
    root)   up; docker exec -it "$NAME" bash -l ;;
    down)   docker rm -f "$NAME" >/dev/null && echo "Lab removed." ;;
    reset)  docker rm -f "$NAME" &>/dev/null || true; up; echo "Fresh machine ready." ;;
    rebuild) docker rm -f "$NAME" &>/dev/null || true; build; up ;;
    *) echo "Usage: $0 [shell|up|down|reset|build|rebuild|root]"; exit 1 ;;
esac
