# Kata: Linux OS - Brief code, verbose comments
#
# REQUIREMENTS:
# - Linux (fork, signals and /proc)
#
# Everything you do in a terminal has a Python call: run commands, check
# permissions, make links, start and kill processes. All files go into a
# temporary directory that is deleted at the end.
#
# Key concepts:
# - subprocess.run([...]) runs a command and waits; pass a LIST, not a string
# - capture_output=True, text=True gives you stdout as a str; check=True raises on failure
# - shell=True allows pipes, but quote untrusted text with shlex.quote
# - Exit code 0 = success; -N = killed by signal N
# - os.stat / chmod: the rwx bits from `ls -l`
# - os.replace() swaps a file in atomically
# - fork() copies the process: the child gets 0, the parent the child's PID
# - Signals: SIGTERM asks a process to stop, SIGKILL forces it
#
# THEORY
#
# A process
#   A running program: its own memory, open file descriptors, environment,
#   current directory and user id. Unix starts programs in two steps: fork()
#   copies the current process (memory is shared copy-on-write until changed),
#   then exec() replaces the copy's program with a new one. subprocess does
#   both for you (or uses posix_spawn).
#
# wait, zombies and orphans
#   A finished child keeps its exit status until the parent collects it with
#   wait(); until then it is a "zombie" in ps. If the parent dies first, the
#   child is adopted by init (PID 1), which reaps it.
#
# File descriptors and buffering
#   0 = stdin, 1 = stdout, 2 = stderr. Children inherit them, which is why a
#   child's output lands in your terminal. capture_output=True replaces them
#   with pipes. Python's stdout is line-buffered on a terminal but
#   block-buffered into a pipe or file; fork() copies any unflushed buffer, so
#   the text would print twice: hence flush() before fork.
#
# List vs shell
#   With a list, Python calls execve() directly: no shell, every element is
#   exactly one argument, nothing to inject. shell=True passes one string to
#   /bin/sh -c: you get pipes and globs, and any untrusted text can run
#   commands unless quoted with shlex.quote.
#
# Exit status
#   0-255, 0 = success. A process killed by signal N shows as returncode -N in
#   Python (the shell shows 128 + N).
#
# Environment
#   Copied into a child when it starts. Changes inside a child never flow back
#   to the parent, which is why a script can't change your shell's directory or
#   variables.
#
# Permissions
#   Three groups (user, group, others) of three bits: r = 4, w = 2, x = 1.
#   0o755 = rwxr-xr-x. To run a script the kernel needs the x bit plus a "#!"
#   (shebang) line naming the interpreter. umask removes bits from new files.
#
# Inodes and links
#   An inode is a file's data and metadata; a directory entry maps a NAME to an
#   inode. A hard link is a second name for the same inode (st_nlink counts
#   them; the data goes away when the count reaches 0). A symlink is a tiny
#   file containing a path: it can point anywhere, across filesystems, or
#   nowhere ("dangling").
#
# Atomic replace
#   rename() within one filesystem is atomic: readers see the old file or the
#   new one, never half of each. Hence: write a temp file, then os.replace().
#
# Signals
#   Asynchronous notifications from the kernel or kill. Python runs your
#   handler in the main thread between bytecode instructions. SIGINT (Ctrl+C)
#   becomes KeyboardInterrupt; SIGTERM's default is to terminate; SIGKILL and
#   SIGSTOP can't be caught or ignored.
#
# /proc
#   A virtual filesystem made by the kernel on demand: /proc/<pid>/status,
#   /proc/cpuinfo, /proc/meminfo. Reading it is how ps and top get their data.

import os
import shlex
import signal
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

if sys.platform != "linux":
    sys.exit("This kata needs Linux.")
sys.stdout.reconfigure(line_buffering=True)  # type: ignore[attr-defined] # Keep our lines in order with the children's

print("=== Linux OS Kata ===\n")

# === Running commands ===
r = subprocess.run(["uname", "-sr"], capture_output=True, text=True)
print(f"uname -sr -> rc={r.returncode}, stdout={r.stdout.strip()!r}")
subprocess.run(["echo", "not captured: printed straight to the terminal"])

try:
    subprocess.run(["ls", "/no/such/dir"], capture_output=True, text=True, check=True)
except subprocess.CalledProcessError as e:
    print(f"ls failed: rc={e.returncode}, stderr={e.stderr.strip()!r}")

r = subprocess.run(["sort"], input="pear\napple\nfig\n", capture_output=True, text=True)
print(f"sort via stdin -> {r.stdout.split()}")

r = subprocess.run("ls /etc | wc -l", shell=True, capture_output=True, text=True)
print(f"shell pipeline -> {r.stdout.strip()} entries in /etc")
print(f"safe quoting: {'echo ' + shlex.quote('x; rm -rf ~')}")

# === Environment and user ===
print(f"\nHOME={os.environ['HOME']}, uid={os.getuid()}, pid={os.getpid()}")
os.environ["KATA_VAR"] = "42"  # Child processes started after this see it
r = subprocess.run(["printenv", "KATA_VAR"], capture_output=True, text=True)
print(f"child sees KATA_VAR={r.stdout.strip()}")
print(f"load average: {Path('/proc/loadavg').read_text().split()[:3]}  (/proc is made by the kernel)")

# === Files ===
with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    f = work / "notes.txt"
    f.write_text("hello\n")
    print(f"\n{stat.filemode(f.stat().st_mode)} {f.stat().st_size}B {f.name}")
    f.chmod(0o600)  # rw------- (owner read+write: 4+2)
    print(f"after chmod 600: {stat.filemode(f.stat().st_mode)}")

    script = work / "hello.sh"
    script.write_text("#!/bin/sh\necho \"script says hi: $*\"\n")
    script.chmod(0o755)  # Executable
    subprocess.run([str(script), "a", "b"])

    os.link(f, work / "hard.txt")          # Second name for the same data (ln)
    (work / "soft.txt").symlink_to("notes.txt")  # Pointer to a path (ln -s)
    print(f"link count: {f.stat().st_nlink}, symlink -> {os.readlink(work / 'soft.txt')}")

    tmp_file = work / "notes.tmp"
    tmp_file.write_text("new content\n")
    os.replace(tmp_file, f)  # Atomic: readers see old or new, never half
    print(f"after os.replace: {f.read_text().strip()!r}")

# === Processes ===
sys.stdout.flush()  # Otherwise the child inherits unprinted output and prints it twice
pid = os.fork()
if pid == 0:  # Child
    print(f"\n[child] pid={os.getpid()}, exiting with 7")
    os._exit(7)
_, status = os.waitpid(pid, 0)  # Parent waits, or the child lingers as a zombie
print(f"[parent] child exit code {os.waitstatus_to_exitcode(status)}")

# === Signals ===
received = []
signal.signal(signal.SIGUSR1, lambda signum, frame: received.append(signum))
os.kill(os.getpid(), signal.SIGUSR1)  # Same as `kill -USR1 <pid>`
print(f"\nhandler got: {[signal.Signals(s).name for s in received]}")

child = subprocess.Popen(["sleep", "30"])  # Popen: start without waiting
child.terminate()  # SIGTERM; child.kill() would send SIGKILL
print(f"sleep after terminate(): returncode={child.wait()}")
