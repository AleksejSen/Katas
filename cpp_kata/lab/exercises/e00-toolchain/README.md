# Toolchain: g++, warnings, sanitizers, headers, gdb

**Scenario:** You get a small C++ project from a colleague. Some files do
not compile. Some files compile, but they have hidden bugs. Use the compiler,
the sanitizers and the debugger to find and fix the problems.

Work directory: `kata path e0` · Answers: `answers/qN` in the work directory

Each program must compile with these options and show no warnings:

```bash
g++ -std=c++23 -Wall -Wextra -Werror -g file.cpp -o file
```

The check also adds `-fsanitize=address,undefined`. Thus a memory error or
undefined behaviour makes the task fail.

---

## Tasks

### Compiler errors and warnings

1. `broken.cpp` does not compile. Fix all the errors. The program must print:

   ```
   sum = 20
   max = 6
   ```

2. `warnings.cpp` compiles, but `-Wall -Wextra` shows warnings. Fix the
   code, not the options. Remove the variables and the parameters that the
   code does not use. The program must print `3` and then `ABC`. Compile it
   with `-O2` also, because the optimizer finds more problems.

### Sanitizers

3. `asan.cpp` has two memory bugs. Build it with `-fsanitize=address` and run
   it. Fix the bugs. The program must print `first = 70` and
   `average = 82`.
4. `ubsan.cpp` gives wrong results for large `n`. Build it with
   `-fsanitize=undefined` and run it. Fix the bug. `20!` is
   `2432902008176640000`.

### Headers and linking

5. The project in `multi/` does not compile and does not link. Fix only
   `geometry.hpp`. This command must work:

   ```bash
   g++ -std=c++23 -Wall -Wextra -Werror multi/main.cpp multi/report.cpp -o geo
   ```

   The program must print `area = 12`, `area = 10`, `big = 100`, `calls = 3`.

### Debugger

Build `mystery.cpp` with `-g -O0`. Do not change the file. Use `gdb` to find
the answers. Write each answer (only the number) in the answer file.

6. Find the value that `step()` returns when its parameter `i` is 37.
   Write it in `answers/q6`.
7. The program crashes in `fail_hard()`. Find the value of its parameter
   `code`. Write it in `answers/q7`.
8. At the crash, find the value of the loop index `i` in `validate()`.
   Write it in `answers/q8`.

### Compiler options

9. Write one `g++` command in `answers/q9`. It must compile `app.cpp` to the
   program `app`. Use C++23, all usual warnings, warnings as errors, and
   debug information.

---

Check your work: `kata check e0`
