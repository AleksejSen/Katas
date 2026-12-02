# Performance troubleshooting: vmstat, mpstat, pidstat, lsof, strace

**Scenario:** "the server is slow, and the new app won't start". `top`
(e13) shows you *that* something is wrong. This exercise is about
finding out **what kind** of wrong: CPU, disk, memory, or a process that
is just waiting. And about seeing what a program actually does with
`strace`.

Answers: `~/answers/e24/` · Use `sudo` for other users' processes.

The setup started four background processes (user `e24svc`). Don't look
at their source code: find out what they do with the tools.

---

## The big picture

1. Run `vmstat` with a **1-second interval** for **5** samples and save
   the output → `q1`. Look at the columns `r`, `b`, `si`/`so`, `wa`, `us`/`sy`/`id`
   and work out what they tell you (see LEARN).
2. One CPU **core** is at 100 %. Which one (its **number**, as `mpstat`
   shows it)? → `q2`.

## Disk

3. Which **process** writes the most to disk? Its name → `q3`.
4. Which **file** is it writing to? → `q4`.

## Waiting

5. The process `kata-stuck` uses almost no CPU and doesn't write
   anything. It's waiting. For **what**? It tries to connect somewhere:
   save the `IP:port` → `q5`.

## A program that won't start

6. `kata-hunter` refuses to start: `fatal: configuration missing`. It
   doesn't say **which** file it wants. Find out with `strace`: it tries
   several paths. Save the **last** path it tries → `q6`. Create that file
   with the single line `mode=production`, so that `kata-hunter` prints
   `config loaded: mode=production`.

## Memory

7. One process grows its memory (RSS) all the time. Its name → `q7`.
   **Stop it**, and only it.

## Affinity and slow calls

9. Pin the running `kata-writer` to **CPU core 0**, without restarting
   it. (It belongs to another user, so `sudo`.)
10. `kata-slow` takes about 2 seconds to print `done`, and uses no CPU
    meanwhile. Let `strace` show the **time spent inside each system
    call** and save the name of the call that takes the 2 seconds → `q10`.

## Quiz

8. In which **system call** did `strace` show the paths in task 6? → `q8`.

When you are done: `kata check e24`. Stuck? `kata hint e24`.
