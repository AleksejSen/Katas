# A small "cloud VM" to practise Linux sysadmin tasks on.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC \
    LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        sudo passwd procps psmisc iproute2 net-tools lsof htop sysstat \
        curl wget netcat-openbsd iputils-ping dnsutils \
        vim nano less tree file bash-completion man-db \
        python3 cron rsync tar gzip bzip2 xz-utils zip unzip \
        gawk jq bc acl ncdu tzdata ca-certificates \
        binutils xxd traceroute plocate logrotate tmux \
    && rm -rf /var/lib/apt/lists/*

# Replace the default "ubuntu" user with "student" (uid 1000, passwordless sudo)
RUN userdel -r ubuntu 2>/dev/null || true \
    && useradd -m -u 1000 -s /bin/bash -c "Kata Student" student \
    && echo "student:student" | chpasswd \
    && usermod -aG sudo student \
    && echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student \
    && chmod 440 /etc/sudoers.d/student

COPY bin/kata /usr/local/bin/kata
COPY bin/motd /etc/motd
RUN chmod 755 /usr/local/bin/kata \
    && echo 'cat /etc/motd' >> /home/student/.bashrc \
    && echo 'export PS1="\[\e[32m\]\u@\h\[\e[0m\]:\[\e[34m\]\w\[\e[0m\]\$ "' >> /home/student/.bashrc \
    && mkdir -p /home/student/answers && chown student:student /home/student/answers

WORKDIR /home/student
CMD ["sleep", "infinity"]
