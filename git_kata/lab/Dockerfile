# A small machine to practise git on.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC \
    LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        sudo passwd procps less tree file bash-completion man-db \
        git git-lfs git-man git-filter-repo gnupg openssh-client \
        vim nano python3 make diffutils patch \
        curl ca-certificates tzdata \
    && rm -rf /var/lib/apt/lists/*

# Replace the default "ubuntu" user with "student" (uid 1000, passwordless sudo)
RUN userdel -r ubuntu 2>/dev/null || true \
    && useradd -m -u 1000 -s /bin/bash -c "Kata Student" student \
    && echo "student:student" | chpasswd \
    && usermod -aG sudo student \
    && echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student \
    && chmod 440 /etc/sudoers.d/student

# System-wide git settings. The student's own settings go in ~/.gitconfig (e00).
#   safe.directory: the checker runs as root and reads the student's repos
#   protocol.file.allow: the lab's "servers" are local folders, also for submodules (e21)
RUN git config --system init.defaultBranch main \
    && git config --system safe.directory '*' \
    && git config --system protocol.file.allow always \
    && git config --system core.pager 'less -FRX'

COPY bin/kata /usr/local/bin/kata
COPY bin/motd /etc/motd
RUN chmod 755 /usr/local/bin/kata \
    && echo 'cat /etc/motd' >> /home/student/.bashrc \
    && echo 'source /usr/lib/git-core/git-sh-prompt 2>/dev/null' >> /home/student/.bashrc \
    && echo 'export GIT_PS1_SHOWDIRTYSTATE=1 GIT_PS1_SHOWUNTRACKEDFILES=1' >> /home/student/.bashrc \
    && echo 'export PS1="\[\e[32m\]\u@\h\[\e[0m\]:\[\e[34m\]\w\[\e[33m\]\$(__git_ps1 \" (%s)\")\[\e[0m\]\$ "' >> /home/student/.bashrc \
    && mkdir -p /home/student/answers && chown student:student /home/student/answers

WORKDIR /home/student
CMD ["sleep", "infinity"]
