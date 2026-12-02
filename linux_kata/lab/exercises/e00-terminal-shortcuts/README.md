# Terminal shortcuts: edit, recall and control commands fast

**Goal:** stop using the arrow keys and Backspace for everything. Admins
live in the terminal, and these shortcuts (from the *readline* library used
by bash) save you minutes every hour.

Practice files: `~/practice/e00/` · Answers: `~/answers/e00/`

Read `kata learn e0` first, then work through the parts below.

---

## Part A: hands-on (nothing is checked, just do it)

1. Type `echo one two three four five six seven eight` **without pressing Enter**.
   Jump to the start (`Ctrl+A`), to the end (`Ctrl+E`), back one word at a
   time (`Alt+B`) and forward again (`Alt+F`).
2. On the same line: put the cursor on `four` and delete everything after it
   (`Ctrl+K`), then paste it back (`Ctrl+Y`). Delete the word before the
   cursor (`Ctrl+W`), then delete the whole start of the line (`Ctrl+U`).
3. Run `ls /etc/hostname`, then `cat !$`. Run `!!`. Run `ech hello`, then fix
   it with `^ech^echo`.
4. Run `sleep 100`, cancel it with `Ctrl+C`. Run it again, suspend it with
   `Ctrl+Z`, run `jobs`, `bg`, `fg`, then `Ctrl+C`.
5. Type `ls /usr/sh` and press `Tab`. Type `ls /usr/s` and press `Tab Tab`.
6. Run `seq 1 100000`, and press `Ctrl+S` / `Ctrl+Q` while it scrolls.
   `Ctrl+L` clears the screen.

## Part B: tasks (checked)

1. **Fix the typos.** `~/practice/e00/fixme.txt` holds one long command full
   of typos. Copy it to your prompt (`cat` it and select it with the mouse),
   fix it **with the shortcuts only** and run it. It creates a file in
   `~/practice/e00/`.
2. **Search your history.** Someone ran a command containing the word
   `vault` on this machine. Your history file has it. Start a new shell
   (`bash`) or run `history -r` so it loads, then find it with `Ctrl+R`
   (type `vault`). Write the code it mentions to `~/answers/e00/vault`.
3. **Background job.** Start `sleep 4242` and leave it running **in the
   background** (start it in the foreground, then `Ctrl+Z` and `bg`, or use `&`).
   Leave it running until `kata check` passes, then `kill %1`.
4. **Better history.** In `~/.bashrc`, make the shell keep **10000**
   commands in memory (`HISTSIZE`; the default file sets 1000), and make
   `history` show a **date and time** next to each command
   (`HISTTIMEFORMAT`). Run `source ~/.bashrc`, then `history 5`. While
   you are in the file: what does the existing `HISTCONTROL=ignoreboth`
   line do?

## Part C: quiz (checked)

Write one key combination per file, like `ctrl+a` or `alt+b`.
History expansions are written as is, like `!!`.

| File | Question |
|------|----------|
| `~/answers/e00/q1` | jump to the start of the line |
| `~/answers/e00/q2` | delete from the cursor to the end of the line |
| `~/answers/e00/q3` | delete the word before the cursor |
| `~/answers/e00/q4` | paste the text you just deleted |
| `~/answers/e00/q5` | search the history backwards |
| `~/answers/e00/q6` | the last argument of the previous command |
| `~/answers/e00/q7` | suspend the running foreground program |
| `~/answers/e00/q8` | log out / end input (EOF) on an empty line |
| `~/answers/e00/q9` | run the whole previous command again |

```bash
echo ctrl+a > ~/answers/e00/q1     # example of the format
```

When you are done: `kata check e0`. Stuck? `kata hint e0`.
