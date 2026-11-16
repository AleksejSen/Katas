# Shell environment: variables, PATH, aliases and compgen

**Scenario:** you get a shell on a new box and want it to feel like home:
your aliases, your tools on the `PATH`, a helper function. You also want to
know what the shell can do here: which commands exist, what is a builtin,
what is an alias.

Practice files: `~/practice/e03/` · Answers: `~/answers/e03/`

---

## Part A: explore (answers checked)

1. How many **builtin** commands does bash have? Save the number to `q1`.
2. List every command you can run whose name **starts with `user`**,
   sorted, without duplicates. Save it to `q2`.
3. What **type** of command is `cd` (alias, keyword, function, builtin or
   file)? Save the one-word answer to `q3`.
4. What is the **full path** of the program that runs when you type
   `useradd`? Save it to `q4`.
5. Run `ls /nonexistent`. Save the command's **exit code** to `q5`.
6. `~/practice/e03/app.env` is a small shell file that sets variables.
   **Load it** into your shell and save the value of `$PORT` to `q6`.
   (Don't just read it: `PORT` is computed.)
7. In your current shell, is the `ls` you type an alias? Save the output of
   the command that shows what `ls` really runs to `q7`.

## Part B: make it permanent (checked in a new shell)

Edit `~/.bashrc` (`nano ~/.bashrc` or `vim ~/.bashrc`). Then run
`source ~/.bashrc` to load the changes into your current shell.

8. Add an alias `lt` that runs `ls -ltr`.
9. Export an environment variable `KATA_ENV` with the value `practice`.
10. `~/practice/e03/bin` contains a script `hello-kata`. Add that directory
    to your `PATH`, so that typing `hello-kata` works from any directory.
11. Write a shell **function** `mkcd` that creates a directory (with
    parents) and `cd`s into it: `mkcd /tmp/a/b/c`.

When you are done: `kata check e3`. Stuck? `kata hint e3`.
