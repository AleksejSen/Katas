# Kata: Linux OS - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ on Linux (fork, signals and /proc are POSIX/Linux features)
# - No external dependencies
#
# IMPORTS:
# - os: thin wrappers over the system calls (fork, exec, kill, stat, open, pipe...)
# - subprocess: the high-level way to run terminal commands
# - signal: install signal handlers, signal numbers
# - shutil: which, disk_usage, copy/move/rmtree
# - shlex: split/quote shell command strings safely
# - stat: decode permission bits and file types from os.stat()
# - pwd, grp: look up users and groups (/etc/passwd, /etc/group)
# - resource: process limits (ulimit) and resource usage
# - platform, tempfile, pathlib, sys, time
#
# Python as a scripting language for Linux: everything you do in a terminal
# (run commands, pipes, permissions, links, processes, kill) has a Python call,
# usually named after the C system call. Everything happens inside a temporary
# directory that is deleted at the end, so the kata is safe to run repeatedly.
#
# Key concepts:
# - subprocess.run([...]) runs a command and waits; pass a LIST, not a string
# - capture_output/text/check/timeout/cwd/env cover most real-world needs
# - shell=True hands a string to /bin/sh: pipes and globs work, but so does
#   injection, so quote any untrusted value with shlex.quote
# - Popen = run without waiting: stream output, connect processes with pipes
# - Exit code 0 = success; a negative returncode means "killed by signal N"
# - Files have a mode (rwx bits), an owner, an inode; hard links share the inode
# - os.replace() is atomic: the standard trick for safely rewriting a file
# - File descriptors are small ints; 0/1/2 are stdin/stdout/stderr
# - fork() copies the process; the child gets 0, the parent gets the child's PID
# - A parent must wait() for its children, or they linger as zombies
# - Signals are asynchronous notifications: SIGINT (Ctrl+C), SIGTERM (kill), SIGKILL (-9)

import grp
import os
import platform
import pwd
import resource
import shlex
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time
from pathlib import Path


# === 1. System information ===
def system_info() -> None:
    u = os.uname()  # Same data as `uname -a`
    print(f"  kernel: {u.sysname} {u.release} ({u.machine}), host {u.nodename}")
    print(f"  python {platform.python_version()}, {os.cpu_count()} CPUs")
    # /proc is a virtual filesystem: the kernel generates these "files" on read
    load1, load5, load15 = Path("/proc/loadavg").read_text().split()[:3]
    print(f"  load average: {load1} {load5} {load15}  (same as `uptime`)")
    rss = next(line for line in Path("/proc/self/status").read_text().splitlines() if line.startswith("VmRSS"))
    print(f"  this process memory: {rss.split(':')[1].strip()}  (/proc/self = the current process)")
    disk = shutil.disk_usage("/")  # Like `df /`
    print(f"  disk /: {disk.used / 2**30:.1f} of {disk.total / 2**30:.1f} GiB used")
    soft, hard = resource.getrlimit(resource.RLIMIT_NOFILE)  # Like `ulimit -n`
    print(f"  max open files: soft={soft}, hard={hard}")


# === 2. Running terminal commands ===
def run_commands(workdir: Path) -> None:
    # The basic call: a list of arguments, exactly what you would type, split on spaces.
    # No shell is involved, so spaces or ; in an argument are just characters.
    r = subprocess.run(["uname", "-sr"], capture_output=True, text=True)
    # capture_output -> r.stdout/r.stderr instead of printing to the terminal
    # text=True      -> decode bytes to str
    print(f"  uname -sr -> rc={r.returncode}, stdout={r.stdout.strip()!r}")

    # Not captured: the child inherits our stdout and prints straight to the terminal
    subprocess.run(["echo", "  hello from a child process"])

    # Find a program on $PATH before running it, like `which`
    print(f"  which ls -> {shutil.which('ls')}, which nonexistent-cmd -> {shutil.which('nonexistent-cmd')}")

    # check=True turns a non-zero exit code into an exception
    try:
        subprocess.run(["ls", "/no/such/dir"], capture_output=True, text=True, check=True)
    except subprocess.CalledProcessError as e:
        print(f"  ls failed: rc={e.returncode}, stderr={e.stderr.strip()!r}")
    # Running a program that does not exist raises before anything starts
    try:
        subprocess.run(["nonexistent-cmd"])
    except FileNotFoundError as e:
        print(f"  not installed: {e.strerror}")

    # timeout= kills the child if it takes too long
    try:
        subprocess.run(["sleep", "5"], timeout=0.2)
    except subprocess.TimeoutExpired as e:
        print(f"  {e.cmd} timed out after {e.timeout}s and was killed")

    # cwd= and env= : run in another directory, with extra environment variables
    r = subprocess.run(["sh", "-c", 'echo "$GREETING from $(pwd)"'], cwd=workdir,
                       env={**os.environ, "GREETING": "hi"}, capture_output=True, text=True)
    print(f"  cwd+env -> {r.stdout.strip()}")

    # input= feeds stdin, like `printf ... | sort`
    r = subprocess.run(["sort"], input="pear\napple\nfig\n", capture_output=True, text=True)
    print(f"  sort via stdin -> {r.stdout.split()}")

    # shell=True: one string, interpreted by /bin/sh, so pipes, globs and && work
    r = subprocess.run("ls /etc | wc -l", shell=True, capture_output=True, text=True)
    print(f"  shell pipeline 'ls /etc | wc -l' -> {r.stdout.strip()} entries")
    # ...but never paste untrusted text into it. shlex.quote makes it a single safe argument.
    filename = "x; echo INJECTED"
    print(f"  unsafe: {'echo ' + filename!r}  safe: {'echo ' + shlex.quote(filename)!r}")
    print(f"  shlex.split('grep -i \"two words\" f.txt') -> {shlex.split('grep -i \"two words\" f.txt')}")

    # The same pipeline without a shell: connect stdout of one Popen to stdin of the next
    ls = subprocess.Popen(["ls", "/etc"], stdout=subprocess.PIPE)
    wc = subprocess.Popen(["wc", "-l"], stdin=ls.stdout, stdout=subprocess.PIPE, text=True)
    assert ls.stdout is not None
    ls.stdout.close()  # So ls gets SIGPIPE if wc exits early
    print(f"  Popen pipeline ls | wc -l -> {wc.communicate()[0].strip()} entries")
    ls.wait()

    # Popen also lets you read output line by line while the command is still running
    with subprocess.Popen(["sh", "-c", "for i in 1 2 3; do echo tick $i; sleep 0.05; done"],
                          stdout=subprocess.PIPE, text=True) as proc:
        assert proc.stdout is not None
        for line in proc.stdout:
            print(f"  streamed: {line.rstrip()}")
    print(f"  streamed command exited with {proc.returncode}")


# === 3. Environment and users ===
def env_and_users() -> None:
    print(f"  HOME={os.environ.get('HOME')}, SHELL={os.environ.get('SHELL')}")
    print(f"  PATH has {len(os.environ['PATH'].split(os.pathsep))} directories")
    # os.environ changes are inherited by child processes started afterwards
    os.environ["KATA_VAR"] = "42"
    print(f"  child sees KATA_VAR={subprocess.run(['printenv', 'KATA_VAR'], capture_output=True, text=True).stdout.strip()}")
    uid, gid = os.getuid(), os.getgid()  # Like `id`
    user = pwd.getpwuid(uid)  # One /etc/passwd row
    groups = [grp.getgrgid(g).gr_name for g in os.getgroups()]
    print(f"  user {user.pw_name} uid={uid} gid={gid} home={user.pw_dir} shell={user.pw_shell}")
    print(f"  groups: {', '.join(groups)}")
    print(f"  running as root: {uid == 0}")


# === 4. Files at the OS level ===
def files(workdir: Path) -> None:
    f = workdir / "notes.txt"
    f.write_text("line one\nline two\n")

    # --- stat: everything `ls -l` shows ---
    st = f.stat()
    owner = pwd.getpwuid(st.st_uid).pw_name
    print(f"  {stat.filemode(st.st_mode)} {st.st_nlink} {owner} {st.st_size}B inode={st.st_ino} {f.name}")
    print(f"  modified: {time.ctime(st.st_mtime)}")

    # --- permissions: chmod with octal (rwx = 4+2+1 for user, group, others) ---
    f.chmod(0o600)  # rw------- : private file
    print(f"  after chmod 600: {stat.filemode(f.stat().st_mode)}")
    script = workdir / "hello.sh"
    script.write_text("#!/bin/sh\necho \"  script says hi, args: $*\"\n")
    script.chmod(script.stat().st_mode | stat.S_IXUSR)  # Like `chmod u+x`: add one bit, keep the rest
    print(f"  hello.sh: {stat.filemode(script.stat().st_mode)}, executable: {os.access(script, os.X_OK)}")
    subprocess.run([str(script), "a", "b"])  # Runnable directly because of #! and the x bit

    # umask: bits removed from the mode of every NEW file (usually 022)
    old_mask = os.umask(0o077)
    (workdir / "secret.txt").touch()
    os.umask(old_mask)  # umask() returns the previous value; always restore it
    print(f"  created with umask 077: {stat.filemode((workdir / 'secret.txt').stat().st_mode)}")

    # --- links ---
    hard, soft = workdir / "hard.txt", workdir / "soft.txt"
    os.link(f, hard)  # Hard link: a second name for the SAME inode (ln f hard)
    soft.symlink_to(f.name)  # Symlink: a tiny file that stores a path (ln -s f soft)
    print(f"  hard link inode={hard.stat().st_ino} (same), link count now {f.stat().st_nlink}")
    print(f"  symlink -> {os.readlink(soft)!r}, is_symlink={soft.is_symlink()}, lstat type={stat.filemode(soft.lstat().st_mode)[0]}")

    # --- atomic rewrite: write to a temp file, then os.replace() over the original ---
    # A crash at any point leaves either the old or the new file, never half a file.
    config = workdir / "app.conf"
    config.write_text("mode=old\n")
    tmp = config.with_suffix(".tmp")
    tmp.write_text("mode=new\n")
    os.replace(tmp, config)
    print(f"  atomic replace -> {config.read_text().strip()}")

    # --- walk a tree, like `find` ---
    (workdir / "sub" / "deep").mkdir(parents=True)
    (workdir / "sub" / "deep" / "a.log").write_text("x")
    for root, dirs, names in os.walk(workdir):
        rel = Path(root).relative_to(workdir)
        print(f"  walk {str(rel):<9} dirs={sorted(dirs)} files={sorted(names)}")
    print(f"  glob **/*.log -> {[str(p.relative_to(workdir)) for p in workdir.rglob('*.log')]}")

    # --- copy, move, delete ---
    shutil.copy2(f, workdir / "copy.txt")  # copy2 also keeps timestamps and mode (cp -p)
    shutil.move(workdir / "copy.txt", workdir / "sub" / "moved.txt")  # mv
    shutil.rmtree(workdir / "sub" / "deep")  # rm -r
    hard.unlink()  # rm; the data stays until the last hard link is gone
    print(f"  after cp/mv/rm: {sorted(p.name for p in workdir.iterdir())}")

    # --- raw file descriptors: what open() is built on ---
    fd = os.open(workdir / "raw.bin", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)
    os.write(fd, b"written with os.write\n")
    os.close(fd)
    print(f"  fd={fd} (0,1,2 are taken by stdin/stdout/stderr); /proc/self/fd has {len(os.listdir('/proc/self/fd'))} entries")


# === 5. Processes: fork, wait, exec ===
def processes() -> None:
    print(f"  my pid={os.getpid()}, parent pid={os.getppid()} (the shell that started me)")
    sys.stdout.flush()  # Otherwise buffered output is duplicated in the child

    # fork: both processes continue from here; only the return value differs
    pid = os.fork()
    if pid == 0:  # --- child ---
        print(f"  [child] pid={os.getpid()}, parent={os.getppid()}, exiting with 7", flush=True)
        os._exit(7)  # _exit: leave immediately, no cleanup and no buffer flush (hence flush=True)
    _, status = os.waitpid(pid, 0)  # --- parent: reap the child, get its status ---
    print(f"  [parent] child {pid} exit code {os.waitstatus_to_exitcode(status)}")

    # fork + pipe + dup2 + exec: what subprocess does under the hood
    read_end, write_end = os.pipe()  # Two fds: bytes written to one come out of the other
    sys.stdout.flush()
    pid = os.fork()
    if pid == 0:
        os.close(read_end)
        os.dup2(write_end, 1)  # Make fd 1 (stdout) point into the pipe
        os.execvp("echo", ["echo", "output of exec'd echo"])  # Replace this process; never returns
    os.close(write_end)  # Parent must close its copy, or read() never sees EOF
    with os.fdopen(read_end) as pipe:
        print(f"  [parent] read from pipe: {pipe.read().strip()!r}")
    os.waitpid(pid, 0)


# === 6. Signals ===
def signals() -> None:
    received: list[str] = []

    def handler(signum: int, frame: object) -> None:
        received.append(signal.Signals(signum).name)

    # Install a handler for SIGUSR1 (a signal reserved for your own use), then send it to ourselves
    old = signal.signal(signal.SIGUSR1, handler)
    os.kill(os.getpid(), signal.SIGUSR1)  # `kill -USR1 <pid>` from another terminal does the same
    signal.signal(signal.SIGUSR1, old)
    print(f"  handler ran for: {received}")

    # SIGALRM as a timeout: the kernel delivers it after N seconds
    def on_alarm(signum: int, frame: object) -> None:
        raise TimeoutError("operation took too long")

    signal.signal(signal.SIGALRM, on_alarm)
    signal.setitimer(signal.ITIMER_REAL, 0.1)  # alarm() with sub-second precision
    try:
        time.sleep(2)
    except TimeoutError as e:
        print(f"  SIGALRM interrupted sleep: {e}")
    finally:
        signal.setitimer(signal.ITIMER_REAL, 0)  # Cancel, in case it has not fired

    # Stopping another process: SIGTERM asks politely (can be handled), SIGKILL cannot be caught
    child = subprocess.Popen(["sleep", "30"])
    child.terminate()  # Sends SIGTERM; child.kill() would send SIGKILL
    child.wait()
    print(f"  sleep after terminate(): returncode={child.returncode} (= -SIGTERM = -{int(signal.SIGTERM)})")

    # A shell-like script whose child traps SIGTERM to clean up before exiting
    script = "trap 'echo \"  [child] got SIGTERM, cleaning up\"; exit 0' TERM; sleep 30 & wait"
    child = subprocess.Popen(["sh", "-c", script])
    time.sleep(0.2)  # Give the shell time to install its trap
    child.send_signal(signal.SIGTERM)
    print(f"  trapped child exited with {child.wait()} (handled, so a normal exit)")
    # In Python, the same graceful-shutdown idea is:
    #   signal.signal(signal.SIGTERM, lambda s, f: sys.exit(0))  -> finally/with blocks still run


def main() -> None:
    print("=== Linux OS Kata ===\n")
    if sys.platform != "linux":
        sys.exit("This kata needs Linux (fork, signals, /proc).")
    # Python buffers stdout when it is a pipe or file, while child processes write to the
    # same fd directly, so their lines would come out of order. Flush on every newline.
    sys.stdout.reconfigure(line_buffering=True)  # type: ignore[attr-defined]

    with tempfile.TemporaryDirectory(prefix="kata_os_") as tmp:  # Deleted with everything in it
        workdir = Path(tmp)
        sections = [
            ("System information", system_info),
            ("Running terminal commands", lambda: run_commands(workdir)),
            ("Environment and users", env_and_users),
            (f"Files (in {workdir})", lambda: files(workdir)),
            ("Processes: fork, wait, exec", processes),
            ("Signals", signals),
        ]
        for title, section in sections:
            print(f"--- {title} ---")
            section()
            print()


if __name__ == "__main__":
    main()
