# Learn: the C++ toolchain

This guide shows the tools that you use in all the other exercises: the
compiler, its warnings, the sanitizers, the rules for headers, and the
debugger.

---

## 1. From source to program

`g++` does four steps. Usually you see only the result.

| Step | What it does | Stop after this step |
|------|--------------|----------------------|
| Preprocessor | Copies `#include` files into the source, expands `#define` | `g++ -E file.cpp` |
| Compiler | Translates C++ to assembly | `g++ -S file.cpp` |
| Assembler | Makes an object file (`.o`) | `g++ -c file.cpp` |
| Linker | Joins the object files and libraries into one program | (the full command) |

```bash
g++ main.cpp -o app                  # all steps, the program is ./app
g++ -c main.cpp                      # only main.o
g++ -c util.cpp                      # only util.o
g++ main.o util.o -o app             # link the two object files
```

Each `.cpp` file is a **translation unit**. The compiler sees one translation
unit at a time. Only the linker sees all of them together.

- A **compile error** has the form `file.cpp:12:5: error: ...`. The problem
  is in one translation unit.
- A **link error** comes from `ld`. Examples: `undefined reference to 'f()'`
  (no definition) or `multiple definition of 'f()'` (more than one
  definition).

## 2. The options that you use every day

```bash
g++ -std=c++23 -Wall -Wextra -Werror -g -O0 main.cpp -o app
```

| Option | Meaning |
|--------|---------|
| `-std=c++23` | Use the C++23 standard |
| `-Wall` | The usual warnings (the name is wrong: it is not "all") |
| `-Wextra` | More warnings, for example unused parameters |
| `-Werror` | Every warning is an error. The build stops |
| `-g` | Add debug information for `gdb` |
| `-O0`, `-O2` | No optimization (easy debugging) or full optimization |
| `-I dir` | Look for `#include "..."` files in `dir` also |
| `-o name` | The name of the output file |
| `-c` | Compile only. Do not link |

Other useful warnings: `-Wshadow` (a variable hides another variable),
`-Wconversion` (a conversion can lose data), `-pedantic` (strict standard).

## 3. How to read a compiler error

1. Read the **first** error first. One mistake often causes many errors after it.
2. Look at the line number. Then look at the line **before** it also. A
   missing `;` often shows as an error on the next line.
3. Read the `note:` lines. They tell you which function or template the
   compiler tried.

Frequent errors:

| Message | Usual cause |
|---------|-------------|
| `expected ';' before ...` | A missing `;` on the line before |
| `'x' was not declared in this scope` | A typo, a missing `#include`, a missing `std::`, or use before the declaration |
| `binding reference of type 'int&' to 'const int' discards qualifiers` | You try to change a `const` object |
| `redefinition of 'struct X'` | The same header is included two times and it has no include guard |
| `no matching function for call to ...` | The argument types do not agree with the parameters |

A function must be **declared** before you call it. A declaration is only
the signature with `;`:

```cpp
void print_line(const std::string& label, int value);   // declaration
```

## 4. Warnings that find bugs

| Warning | Example | Fix |
|---------|---------|-----|
| `-Wsign-compare` | `int i; i < v.size()` | Use `std::size_t i`, or a range-for |
| `-Wunused-variable`, `-Wunused-parameter` | `int total = 0;` and no use | Remove it. If a parameter must stay, remove only its name: `void f(int /*flag*/)` |
| `-Wparentheses` | `if (x = 1)` | You want `==`. The `=` assigns |
| `-Wreturn-type` | A path in the function has no `return` | Return a value on all paths |
| `-Wmaybe-uninitialized` | `int count; ++count;` | Initialize: `int count = 0;` |

Some warnings show only with optimization (`-O2`). The optimizer examines
the data flow, so it finds uninitialized variables.

**Undefined behaviour (UB):** the C++ standard does not tell what happens.
The program can work, crash, or give wrong results. A missing `return` and
an uninitialized variable are UB.

## 5. Sanitizers

A sanitizer adds checks to your program when it runs. If a check finds a
problem, the program stops and shows the line.

```bash
g++ -std=c++23 -g -fsanitize=address file.cpp -o app      # ASan: memory errors
g++ -std=c++23 -g -fsanitize=undefined file.cpp -o app    # UBSan: undefined behaviour
g++ -std=c++23 -g -fsanitize=address,undefined file.cpp -o app   # both
g++ -std=c++23 -g -fsanitize=thread file.cpp -o app       # TSan: data races (more in e17)
```

**AddressSanitizer (ASan)** finds:

| Report | Cause |
|--------|-------|
| `heap-buffer-overflow` | Index after the end of a `new[]` array or a `std::vector` |
| `heap-use-after-free` | Use of memory after `delete`, or after a `std::vector` moved its elements |
| `stack-use-after-return` | A pointer or reference to a local variable of a function that returned |
| `detected memory leaks` | `new` without `delete` |

How to read an ASan report:

```
ERROR: AddressSanitizer: heap-use-after-free on address 0x502000000010
READ of size 4 at 0x502000000010 thread T0
    #0 0x55d6c18918b9 in main asan.cpp:16          <- the bad access
...
freed by thread T0 here:
    #3 ... in main asan.cpp:15                     <- where the memory was freed
```

**A std::vector can move its elements.** When `push_back` needs more space,
the vector allocates a new array, moves the elements, and frees the old
array. All pointers, references and iterators to the old elements are then
invalid ("dangling").

```cpp
std::vector<int> v{1, 2, 3};
int& first = v[0];
v.push_back(4);        // can reallocate
std::cout << first;    // UB: first refers to freed memory
```

**UndefinedBehaviorSanitizer (UBSan)** finds signed integer overflow, a
division by zero, a bad shift, a null pointer use, and more.

```
ubsan.cpp:7:41: runtime error: signed integer overflow: 13 * 479001600 cannot be represented in type 'int'
```

Integer ranges:

| Type | Maximum value (approximately) |
|------|-------------------------------|
| `int` (32 bit) | 2.1 × 10⁹ |
| `long long`, `std::int64_t` | 9.2 × 10¹⁸ |
| `std::uint64_t` | 1.8 × 10¹⁹ |

Unsigned overflow is not UB. It wraps around (modulo 2ⁿ). Signed overflow is UB.

## 6. Headers, include guards and the ODR

`#include "file.hpp"` copies the text of the file. If a translation unit
includes the same header two times (directly, or through another header),
the compiler sees the same definitions two times.

An **include guard** prevents this:

```cpp
#pragma once            // the easy way, all major compilers know it

// or the classic way:
#ifndef GEOMETRY_HPP
#define GEOMETRY_HPP
// ... the content ...
#endif
```

The **One Definition Rule (ODR):** a function or a global variable must have
only one definition in the whole program. If you define a function in a
header, and two `.cpp` files include the header, then the program has two
definitions. The linker shows `multiple definition of ...`.

You can fix it in two ways:

```cpp
// 1. In the header: mark the definition as inline. Then many copies are permitted.
inline int area_calls = 0;                 // inline variable (C++17)
inline double area(const Rect& r) { ... }

// 2. Put only the declaration in the header, and the definition in one .cpp file
// geometry.hpp
extern int area_calls;
double area(const Rect& r);
// geometry.cpp
int area_calls = 0;
double area(const Rect& r) { ... }
```

Class definitions, templates and `constexpr` functions can be in a header.
They are inline automatically. A member function that you define inside the
class body is inline also.

## 7. gdb, the debugger

Build with `-g -O0`. Then start gdb:

```bash
gdb ./mystery          # then type the commands below
gdb -q --args ./app arg1 arg2      # with program arguments
```

| Command | Short | What it does |
|---------|-------|--------------|
| `run` | `r` | Start the program |
| `break step` | `b step` | Stop when the function `step` starts |
| `break file.cpp:25` | | Stop at line 25 |
| `break step if i == 37` | | Stop only when the condition is true |
| `continue` | `c` | Run to the next breakpoint |
| `next` | `n` | Execute the next line (do not go into functions) |
| `step` | `s` | Execute the next line, go into functions |
| `finish` | | Run until the current function returns, show the return value |
| `print x` | `p x` | Show the value of `x` (also `p v.size()`, `p *ptr`) |
| `info locals` | | Show all local variables |
| `backtrace` | `bt` | Show the call stack: which function called which |
| `frame 3` | `f 3` | Go to frame 3 of the stack (then `p` its variables) |
| `up`, `down` | | Go one frame up (to the caller) or down |
| `watch x` | | Stop when the value of `x` changes |
| `quit` | `q` | Stop gdb |

When the program crashes (for example `std::abort()`, or a segmentation
fault), gdb stops at the crash. Use `bt` to see where you are. Frames 0 to 3
are usually in the C library. Find the first frame in your code, go there
with `frame N`, and examine the variables.

```
(gdb) bt
#4  fail_hard (code=23) at mystery.cpp:17
#5  check_value (v=52123) at mystery.cpp:21
#6  validate (values=...) at mystery.cpp:25
(gdb) frame 6
(gdb) print i
```

The arguments of each frame are in the `bt` output: `fail_hard (code=23)`.

You can also run gdb without the interactive mode:

```bash
gdb -q -batch -ex run -ex bt ./mystery
```

## 8. Other useful tools

| Tool | Use |
|------|-----|
| `clang++` | A second compiler. It often gives clearer error messages |
| `clang-tidy file.cpp -- -std=c++23` | Finds bad style and frequent bugs |
| `clang-format -i file.cpp` | Formats the code |
| `valgrind ./app` | Finds memory errors without a new build (slow) |
| `nm -C app` | Shows the symbols (functions, variables) in a program or `.o` file |
| `c++filt` | Translates mangled names (`_Z4areaRK4Rect`) to C++ names |
| `ldd app` | Shows the shared libraries of a program |
