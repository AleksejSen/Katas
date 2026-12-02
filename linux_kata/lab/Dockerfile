# A small "cloud VM" to practise Linux sysadmin tasks on.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        sudo passwd procps psmisc iproute2 net-tools lsof htop sysstat \
        curl wget netcat-openbsd iputils-ping dnsutils \
        vim nano less tree file bash-completion man-db \
        python3 cron rsync tar gzip bzip2 xz-utils zip unzip \
        gawk jq bc acl ncdu tzdata ca-certificates \
        binutils xxd traceroute plocate logrotate tmux \
        systemd systemd-sysv dbus kmod chrony \
        nftables iptables tcpdump ethtool openssh-server openssh-client \
        strace libcap2-bin e2fsprogs xfsprogs dosfstools fdisk parted lvm2 \
        patch gettext-base shellcheck expect at \
    && rm -rf /var/lib/apt/lists/*

# systemd in a container: no udev, so LVM must create its own /dev nodes, and
# units that only make sense on real hardware stay off
RUN sed -i 's/^\(\s*\)# udev_sync = 1/\1udev_sync = 0/; s/^\(\s*\)# udev_rules = 1/\1udev_rules = 0/' /etc/lvm/lvm.conf \
    && systemctl mask getty@tty1.service console-getty.service systemd-udevd.service \
        systemd-udev-trigger.service systemd-udevd-control.socket systemd-udevd-kernel.socket \
        lvm2-monitor.service dm-event.socket dm-event.service \
    && systemctl enable ssh.socket cron chrony atd

COPY bin/lab-init /usr/local/sbin/lab-init

# Replace the default "ubuntu" user with "student" (uid 1000, passwordless sudo)
RUN userdel -r ubuntu 2>/dev/null || true \
    && useradd -m -u 1000 -s /bin/bash -c "Kata Student" student \
    && echo "student:student" | chpasswd \
    && usermod -aG sudo student \
    && echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student \
    && chmod 440 /etc/sudoers.d/student

COPY bin/kata /usr/local/bin/kata
COPY bin/motd /etc/motd
RUN chmod 755 /usr/local/bin/kata /usr/local/sbin/lab-init \
    && echo 'cat /etc/motd' >> /home/student/.bashrc \
    && echo 'export PS1="\[\e[32m\]\u@\h\[\e[0m\]:\[\e[34m\]\w\[\e[0m\]\$ "' >> /home/student/.bashrc \
    && mkdir -p /home/student/answers && chown student:student /home/student/answers

WORKDIR /home/student
# systemd is PID 1, like on a real server; SIGRTMIN+3 asks it to shut down cleanly
STOPSIGNAL SIGRTMIN+3
ENTRYPOINT ["/usr/local/sbin/lab-init"]
