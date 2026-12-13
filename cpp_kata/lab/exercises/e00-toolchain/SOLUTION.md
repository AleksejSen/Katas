# Solution: toolchain

The full files are in `exercises/e00-toolchain/solution/`.

## 1. broken.cpp

```cpp
void print_line(const std::string& label, int value);   // declaration before main

int total = 0;                    // add the missing ;
return best;                      // bset -> best
void add_one(std::vector<int>& v) // remove const: the function changes v
std::vector<int> numbers{...};    // vector -> std::vector
```

## 2. warnings.cpp

```cpp
int count_above(const std::vector<int>& v, int limit) {   // remove base
    int count = 0;                                         // initialize
    for (std::size_t i = 0; i < v.size(); ++i)             // unsigned index
        if (v[i] > limit) ++count;
    return count;
}

const char* grade(int score) {
    if (score >= 90) return "A";
    if (score >= 50) return "B";
    return "C";                                            // all paths return
}

// in main: remove total, use == and remove the third argument
if (mode == 1) std::cout << "mode one\n";
std::cout << count_above(v, 3) << '\n';
```

## 3. asan.cpp

```cpp
for (std::size_t i = 0; i < v.size(); ++i)    // < not <=
const int first = scores[0];                  // a copy, not a reference
```

## 4. ubsan.cpp

```cpp
#include <cstdint>
std::uint64_t factorial(int n) {
    std::uint64_t result = 1;
    ...
}
```

## 5. multi/geometry.hpp

```cpp
#pragma once

struct Rect { double w; double h; };

inline int area_calls = 0;
inline double area(const Rect& r) { ++area_calls; return r.w * r.h; }
```

## 6-8. gdb

```bash
g++ -std=c++23 -g -O0 mystery.cpp -o mystery

gdb -q -batch -ex 'break step if i == 37' -ex run -ex finish ./mystery
# Value returned is $1 = 2834556228
echo 2834556228 > answers/q6

gdb -q ./mystery
(gdb) run          # fatal error 23, the program stops in abort()
(gdb) bt           # #4 fail_hard (code=23) ... #6 validate (...)
(gdb) frame 6
(gdb) print i      # $1 = 775
```

```bash
echo 23  > answers/q7
echo 775 > answers/q8
```

## 9. Compile command

```bash
echo 'g++ -std=c++23 -Wall -Wextra -Werror -g app.cpp -o app' > answers/q9
```
