# C++ Kata Lab

Practise modern C++ (C++23) with small tasks and automatic checks. Each
exercise has a task, a guide, hints, a reference solution and a check
script, like `linux_kata/lab`.

The lab runs on your computer. It needs `g++` 14 (or `clang++` 18) and
`bash`. It does not need Docker.

## Quick start

```bash
cd cpp_kata/lab
./kata list          # all exercises and their status
./kata start e0      # copy the starter files to work/e00 and show the task
./kata learn e0      # read the guide
cd "$(./kata path e0)"   # go to your files and edit them
./kata check e0      # compile and check your work
./kata hint e0       # hints, if you cannot continue
./kata solution e0   # the reference solution, as a last step
./kata reset e0      # delete your work and start again
./kata build e8      # compile your main.cpp: all errors and warnings
./kata run e8        # compile and run your main.cpp
```

From `cpp_kata/` you can also use `make`: `make check 8`, `make run 8`,
`make build 8`. See `cpp_kata/README.md`.

Each exercise from e1 has a `main.cpp`. The check does not use it. Use it
to try your functions and to see debug prints. `kata build` and `kata run`
use the same flags as the check. For e0, give the file:
`./kata run e0 broken.cpp`.

Tip: add an alias, for example `alias kata=~/path/to/cpp_kata/lab/kata`.

Your files are in `work/eNN/` (git ignores this directory). Set `KATA_WORK`
to use a different directory. Each work directory has a
`compile_flags.txt`, so `clangd` in your editor finds the lab headers.

## How the check works

`kata check` does these steps:

1. It compiles your code and the tests with
   `-std=c++23 -Wall -Wextra -Werror -fsanitize=address,undefined`.
   A warning is an error. A memory error or undefined behaviour fails the test.
2. It runs each test in its own process. A crash fails only that test.
3. Some exercises have **compile-fail tests**. These files must not compile
   (for example, a copy of a move-only type).
4. Some exercises have **rules**. For example: "no raw loops" or "use
   `std::priority_queue`".

Each line starts with the task number. `✔` is a pass, `✘` is a fail.

To use clang: `CXX=clang++ ./kata check e0`.

## Exercises

Status: the exercises with ✅ are ready. The others are planned.

### Basics

| ID | Exercise | | Topics |
|----|----------|---|--------|
| e0 | Toolchain | ✅ | Compile errors, warnings, ASan, UBSan, include guards, ODR, gdb |
| e1 | Values and references | ✅ | Parameter passing, `const`, lifetime, lvalue/rvalue overloads, structured bindings |
| e2 | Strings | ✅ | `string_view`, split, trim, `from_chars`, `std::format`, string streams |
| e3 | Containers | ✅ | vector, map, set, unordered, custom hash, adaptors, `std::span` |
| e4 | Algorithms | ✅ | Replace raw loops: `std::ranges` algorithms, projections, `<numeric>` |
| e5 | Ranges and views | ✅ | Pipelines: `filter`, `transform`, `chunk`, `zip`, `enumerate`, `to` |
| e6 | Lambdas | ✅ | Captures, generic lambdas, IIFE, stateful lambdas, `std::function` |
| e7 | RAII | ✅ | `FileHandle`, `ScopeGuard`, `unique_ptr` with a custom deleter |

### Classes and object design

| ID | Exercise | | Topics |
|----|----------|---|--------|
| e8 | Classes basics | ✅ | Constructors, member initializer lists, `explicit`, `const` members, `static` members |
| e9 | Special member functions | ✅ | Copy/move constructor and assignment, destructor, copy-and-swap; the tests count each call |
| e10 | Rule of 0/3/5 | ✅ | When a class needs custom special members, `= default`, `= delete` |
| e11 | Function overloading | | Overload resolution, `const&`/`&&` overloads, ref-qualifiers, `= delete` for bad conversions |
| e12 | Operator overloading I | | Arithmetic, compound assignment, unary, stream `<<` and `>>`; member or free function |
| e13 | Operator overloading II | | `<=>` and `==`, `[]`, `()`, `explicit operator bool`, `++`/`--` |
| e14 | Custom iterator | | A container that works with range-for and `std::ranges` |
| e15 | Conversions | | Converting constructors, conversion operators, user-defined literals |
| e16 | Inheritance | | `virtual`, `override`, `final`, virtual destructor, slicing, abstract classes |

### Ownership, errors, generic code

| ID | Exercise | Topics |
|----|----------|--------|
| e17 | Smart pointers | `unique_ptr`, `shared_ptr`, `weak_ptr` cycles |
| e18 | Error handling | `std::expected`, exceptions, `noexcept`, the strong guarantee |
| e19 | Templates | Function and class templates, specialization, variadic templates, folds |
| e20 | Concepts | Write concepts; compile-fail tests reject bad types |
| e21 | constexpr | Compile-time tables, `consteval`, `static_assert` |
| e22 | variant and visitor | An expression evaluator with `std::variant` |
| e23 | Polymorphism | Virtual interfaces and type erasure |
| e24 | Design patterns | Factory registry, observer with `weak_ptr`, CRTP |

### Concurrency and systems

| ID | Exercise | Topics |
|----|----------|--------|
| e25 | Threads | Data races (TSan), `std::jthread`, `stop_token` |
| e26 | Synchronization | Thread-safe queue, `condition_variable`, atomics, `latch` |
| e27 | Async | `std::async`, futures, a thread pool |
| e28 | Filesystem and I/O | A `du`-like tool and a log parser |
| e29 | Bits and bytes | Bit flags, `<bit>`, endianness, a binary header |
| e30 | Sockets | Echo server and client |
| e31 | CMake | Library, executable and tests |
| e32 | Performance | Fix slow functions; a benchmark sets a time limit |
| e33 | Daily drill | Random small tasks from all topics |

## Exercise layout

```
exercises/eNN-topic/
  README.md     the task
  LEARN.md      the guide
  HINTS.md      hints for each task
  SOLUTION.md   the reference solution, explained
  starter/      copied to work/eNN by `kata start` (with main.cpp)
  solution/     the full reference files (used by `kata selftest`)
  tests/        test.cpp, and fail/*.cpp for compile-fail tests
  check.sh      the check script
lib/
  kata_test.hpp     TEST, CHECK, CHECK_EQ, CHECK_THROWS, FAIL
  kata_counted.hpp  kata::Counted counts copies and moves
  kata_run.hpp      kata::step and kata::str for main.cpp
  flags.sh          the compiler flags of the check and of `kata build`
  check.sh          helpers: run_tests, compile_fail, forbid, require, answer
```

For lab authors: `./kata selftest` runs each check two times. The starter
files must fail, and the files in `solution/` must pass. `main.cpp` must
compile with both. With the solution files it must also run without errors.
