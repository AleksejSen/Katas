# Learn: ranges and views

---

## 1. What a view is

A **view** is a light object that reads a range and changes what you see.
It does not copy the data. It does the work only when you read an element
(it is **lazy**).

```cpp
#include <ranges>
namespace rv = std::views;

std::vector<int> v{1, 2, 3, 4, 5, 6};

auto evens = v | rv::filter([](int x) { return x % 2 == 0; });
// No work yet. The loop below runs the filter.
for (int x : evens) std::print("{} ", x);   // 2 4 6
```

The `|` operator connects the steps. Read a pipeline from left to right:

```cpp
auto r = v | rv::filter(is_even)        // 2 4 6
           | rv::transform(square)      // 4 16 36
           | rv::take(2);               // 4 16
```

## 2. Make a container: `std::ranges::to` (C++23)

A view is not a container. To keep the result, convert it:

```cpp
std::vector<int> out = r | std::ranges::to<std::vector>();       // element type is found
auto s = words | rv::join_with(' ') | std::ranges::to<std::string>();
auto m = pairs | std::ranges::to<std::map<std::string, int>>();
```

## 3. Views that make values (factories)

| View | Result |
|------|--------|
| `rv::iota(1, 5)` | 1 2 3 4 |
| `rv::iota(1)` | 1 2 3 ... (no end; stop it with `take` or `take_while`) |
| `rv::repeat(7, 3)` | 7 7 7 |
| `rv::single(x)` | x |
| `rv::empty<int>` | nothing |

## 4. Views that select or change elements

| View | What it does |
|------|--------------|
| `filter(pred)` | only the elements where `pred` is true |
| `transform(f)` | `f(x)` for each element |
| `take(n)` / `drop(n)` | the first `n` / all except the first `n` |
| `take_while(pred)` / `drop_while(pred)` | stop / start at the first `false` |
| `reverse` | the last element first |
| `stride(n)` | every n-th element (C++23) |
| `keys` / `values` | the first / second part of pairs (for example a map) |
| `elements<i>` | the part `i` of each tuple |

## 5. Views that group elements (C++23)

```cpp
std::vector v{1, 2, 3, 4, 5};

v | rv::chunk(2)       // [1,2] [3,4] [5]          groups, no overlap
v | rv::slide(3)       // [1,2,3] [2,3,4] [3,4,5]  windows, overlap
v | rv::pairwise       // (1,2) (2,3) (3,4) (4,5)  tuples of 2 (= adjacent<2>)
v | rv::chunk_by(std::ranges::less{})   // groups where each step goes up
```

Each element of `chunk` and `slide` is itself a range. Use an algorithm on it:

```cpp
auto sums = v | rv::chunk(2)
              | rv::transform([](auto g) { return std::ranges::fold_left(g, 0, std::plus{}); });
```

## 6. Views that combine ranges

```cpp
std::vector<std::string> names{"ann", "bob"};
std::vector<int> ages{31, 42, 50};

rv::zip(names, ages)                  // (ann,31) (bob,42)   stops at the shorter one
rv::zip_transform(f, a, b)            // f(a[i], b[i])
rv::enumerate(names)                  // (0,ann) (1,bob)
rv::cartesian_product(names, ages)    // (ann,31) (ann,42) (ann,50) (bob,31) ...
```

Use structured bindings for the tuples:

```cpp
for (auto [i, name] : rv::enumerate(names))
    std::println("{}: {}", i, name);
```

## 7. Strings: split and join

```cpp
std::string_view line = "a,b,,c";

for (auto field : line | rv::split(','))           // field is a range of char
    std::string s(field.begin(), field.end());     // "a" "b" "" "c"

std::vector<std::string> w{"x", "y", "z"};
auto s1 = w | rv::join | std::ranges::to<std::string>();             // "xyz"
auto s2 = w | rv::join_with(", "sv) | std::ranges::to<std::string>(); // "x, y, z"
```

`split` keeps empty fields. `lazy_split` is for input that you can read
only one time.

## 8. Views and algorithms together

All `std::ranges::` algorithms accept a view:

```cpp
auto n = std::ranges::count_if(v | rv::pairwise,
                               [](auto p) { return std::get<1>(p) > std::get<0>(p); });
auto total = std::ranges::fold_left(v | rv::take(3), 0, std::plus{});
```

## 9. Dangers

- **Dangling.** A view does not own its data. Do not return a view of a local
  container. Return a container (`to<std::vector>()`).

  ```cpp
  auto bad() { std::vector v{1, 2}; return v | rv::reverse; }   // v is destroyed
  ```

- **Lazy means "again".** If you read a view two times, it does the work two
  times. A `transform` with a side effect runs two times.
- **`filter` stores a cache.** You cannot read a `filter` view through a
  `const` reference. Take views by value or by `auto&&`.
- **Do not change the data** under a view while you read it.

## 10. Cheat sheet

| Task | Pipeline |
|------|----------|
| Map and filter | `v \| filter(p) \| transform(f) \| to<vector>()` |
| First n that match | `v \| filter(p) \| take(n)` |
| Numbers 0..n-1 | `iota(0, n)` |
| With an index | `enumerate(v)` |
| Two lists together | `zip(a, b)` |
| Groups of k | `chunk(k)` |
| Windows of k | `slide(k)` |
| Neighbours | `pairwise` |
| Join strings | `join_with(sep) \| to<string>()` |
| Split a string | `split(',')` |
