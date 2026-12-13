# Hints: toolchain

1. There are five errors. Compile, fix the first error, and compile again.
   Look for: a missing `;`, a typo, a `const` parameter that the function
   changes, a missing `std::`, and a function that `main` uses before its
   declaration.
2. Five warnings with `-O0`, one more with `-O2`. Use `std::size_t` for the
   loop index. Remove `base` (also from the call) and `total`. `=` is not `==`.
   `grade` needs a `return` for scores less than 50. Initialize `count`.
3. Bug 1: the loop condition `<=` reads one element after the end. Bug 2:
   `push_back` can move the elements, and `first` refers to the old memory.
   Keep a copy, not a reference.
4. `13!` is more than the maximum of `int`. Use a 64-bit type for the result:
   `std::uint64_t` from `<cstdint>`.
5. Two problems. Compile error: `main.cpp` includes `geometry.hpp` two times
   (one time through `report.hpp`). Add an include guard. Link error: two
   `.cpp` files include the definitions of `area` and `area_calls`. Mark both
   `inline`.
6. `break step if i == 37`, then `run`, then `finish`. gdb shows
   "Value returned is ...".
7. `run` without breakpoints. After the crash, `bt` shows `fail_hard (code=...)`.
8. After the crash: `bt`, then `frame N` for the frame of `validate`, then
   `print i`.
9. Start with `g++`. Add the standard, three warning options, the debug
   option, the source file, and `-o app`.
