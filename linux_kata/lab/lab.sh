#!/usr/bin/env bash
# Manage the Linux Kata Lab container.
set -euo pipefail

IMAGE=linux-kata-lab
NAME=${LAB_NAME:-linux-kata-lab}      # LAB_NAME: run a second, test copy
HOSTNAME=cloud-vm-01
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

running() { [[ $(docker inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null) == true ]]; }

build() { docker build -t "$IMAGE" "$HERE"; }

up() {
    docker image inspect "$IMAGE" &>/dev/null || build
    if running; then return; fi
    # a stopped lab (e.g. after a host reboot) is restarted, keeping the student's work
    if docker container inspect "$NAME" &>/dev/null; then
        docker start "$NAME" >/dev/null
    else
        create
    fi
    # wait until systemd has started the basic services
    local i
    for i in {1..60}; do
        [[ $(docker exec "$NAME" systemctl is-system-running 2>/dev/null) == @(running|degraded) ]] && break
        sleep 1
    done
    echo "Lab is running."
}

create() {
    # systemd is PID 1 inside, like on a real server. It needs:
    #   --cgroupns=private, tmpfs /run, SYS_ADMIN + no AppArmor profile (to
    #   remount its own cgroup tree read-write, see bin/lab-init)
    # SYS_PTRACE:  lets root inspect other users' processes (lsof, ss -p, strace)
    # SYS_NICE:    lets root renice other users' processes
    # NET_ADMIN, NET_RAW: change interfaces, routes, namespaces, nftables, tcpdump
    #              (only inside the container's own network namespace)
    # SYSLOG:      read the kernel log with dmesg (it is the host kernel's log)
    # LINUX_IMMUTABLE: chattr +i / +a
    # SYS_RESOURCE, IPC_LOCK: online filesystem resize, LVM locks its memory
    # loop devices (major 7) for the storage exercise; device-mapper for LVM
    #   only when the host itself has no device-mapper volumes in use
    # challenges and exercises are mounted read-only so edits on the host show up instantly
    #   (dm_mod must be loaded on the host, or its block major is unknown)
    local dm=() dm_major
    dm_major=$(awk '$2 == "device-mapper" {print $1}' /proc/devices)
    if [[ -n $dm_major && -e /dev/mapper/control ]] && ! ls /sys/block | grep -q '^dm-'; then
        dm=(--device /dev/mapper/control --device-cgroup-rule "b $dm_major:* rmw")
    elif [[ -z $dm_major ]]; then
        echo "note: dm_mod not loaded, LVM disabled (sudo modprobe dm_mod, then recreate the lab)" >&2
    fi
    docker run -d --name "$NAME" --hostname "$HOSTNAME" \
        --cgroupns=private --tmpfs /run --tmpfs /run/lock \
        --cap-add SYS_ADMIN --security-opt apparmor=unconfined \
        --cap-add SYS_PTRACE --cap-add SYS_NICE \
        --cap-add NET_ADMIN --cap-add NET_RAW --cap-add SYSLOG --cap-add LINUX_IMMUTABLE \
        --cap-add SYS_RESOURCE --cap-add IPC_LOCK \
        --device /dev/loop-control --device-cgroup-rule 'b 7:* rmw' "${dm[@]}" \
        -v "$HERE/challenges:/kata/challenges:ro" \
        -v "$HERE/exercises:/kata/exercises:ro" \
        "$IMAGE" >/dev/null
}

# Warn when Dockerfile or bin/ changed after the image was built
stale_warning() {
    local built newest
    built=$(date -d "$(docker image inspect -f '{{.Created}}' "$IMAGE")" +%s)
    newest=$(stat -c %Y "$HERE/Dockerfile" "$HERE"/bin/* | sort -n | tail -n1)
    if (( newest > built )); then
        echo "NOTE: the lab image is older than lab/Dockerfile or lab/bin/."
        echo "      Run './lab.sh rebuild' to get the latest version (resets the machine)."
    fi
}

# Loop devices and LVM volumes belong to the host kernel and outlive the
# container: release them before it is removed (the exercises' cleanup.sh)
release() {
    running || return 0
    docker exec "$NAME" bash -c 'for f in /kata/*/*/cleanup.sh; do bash "$f"; done' &>/dev/null || true
}

shell() {
    up
    stale_warning
    docker exec -it -u student -w /home/student "$NAME" bash -l
}

case ${1:-shell} in
    build)  build ;;
    up)     up ;;
    shell)  shell ;;
    root)   up; docker exec -it "$NAME" bash -l ;;
    down)   release; docker rm -f "$NAME" >/dev/null && echo "Lab removed." ;;
    reset)  release; docker rm -f "$NAME" &>/dev/null || true; up; echo "Fresh machine ready." ;;
    rebuild) release; docker rm -f "$NAME" &>/dev/null || true; build; up ;;
    *) echo "Usage: $0 [shell|up|down|reset|build|rebuild|root]"; exit 1 ;;
esac
