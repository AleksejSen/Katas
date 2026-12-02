# Functions: arguments, return, local, output, libraries

**Scenario:** your scripts repeat the same blocks. Turn them into
functions, and collect the useful ones in a library that other scripts
`source`. The checker runs your scripts **and** loads your library to call
the functions directly.

Practice files: `~/practice/e05/`

---

## Tasks

Tasks 1-8 are scripts `qN.sh` (already there, empty). Each one must
**define the function** named in the task and then use it.

1. `q1.sh` defines `greet` (prints `Hello, World!`) and calls it **twice**.
2. `q2.sh` defines `greet_person NAME` that prints `Hello, NAME!`, and
   calls it once for **each script argument**.
   `bash q2.sh Ada "Grace Hopper"` prints `Hello, Ada!` and
   `Hello, Grace Hopper!`.
3. `q3.sh` defines `add A B` that prints the sum, then prints the result
   of `add "$1" "$2"`.
4. `q4.sh` defines `is_even N` that **returns** 0 for even and 1 for odd
   (it prints nothing). The script then prints `$1 is even` or
   `$1 is odd` using `if is_even "$1"`.
5. `q5.sh` defines `counter` that uses a **local** variable `count`,
   starting from 0 each call, adds 1 and prints it. The script also sets a
   global `count=100` first. Call `counter` twice, then print `$count`.
   Output: `1`, `1`, `100`.
6. `q6.sh` defines `greet [NAME]` that prints `Hello, NAME!`, with `Guest`
   when no name is given. Call it as `greet "$@"` (so the script's own
   arguments are passed on).
7. `q7.sh` defines `factorial N`, **recursive**, that prints N!. The script
   prints `factorial "$1"`. (`factorial 0` is 1.)
8. `q8.sh` defines `max` that prints the **largest** of **all** its
   arguments (any number of integers, also negative), and prints
   `max "$@"`.

Then the library:

9. Create **`mathlib.sh`** (not executable needed) with these functions.
   The checker will run `source mathlib.sh; <function> ...`:
   - `square N` prints N*N
   - `cube N` prints N*N*N
   - `sum N...` prints the sum of all arguments (0 when there are none)
   - `is_prime N` **returns** 0 if N is prime, 1 if not (prints nothing)

   Loading the library must **print nothing** and must not run anything.
10. `q10.sh` **sources** `mathlib.sh` (from the same directory) and prints,
    for each argument, `N: square S, cube C, prime|not prime`.
    `bash q10.sh 3` prints `3: square 9, cube 27, prime`.

When you are done: `kata check e5`. Stuck? `kata hint e5`.
