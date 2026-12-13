# Learn: standard algorithms

---

## 1. Why algorithms

```cpp
// A raw loop: you must read all of it to know what it does
bool found = false;
for (const auto& w : words)
    if (w.size() > 5) { found = true; break; }

// An algorithm: the name tells what it does
bool found = std::ranges::any_of(words, [](const auto& w) { return w.size() > 5; });
```

- The name tells the intent.
- The algorithm is tested and correct. It has no off-by-one errors.
- Many algorithms are faster than a simple loop (for example `sort`,
  `nth_element`, `lower_bound`).

## 2. Two styles: iterators and ranges

```cpp
#include <algorithm>

std::sort(v.begin(), v.end());           // classic: a pair of iterators
std::ranges::sort(v);                    // C++20: the whole container
std::ranges::sort(v.begin() + 2, v.end());   // ranges also accept iterators
```

Use `std::ranges::` when it exists. It is shorter, and it has
**projections**: a function that the algorithm applies to each element
before it compares.

```cpp
struct Person { std::string name; int age; };

std::ranges::sort(people, {}, &Person::age);                  // by age
std::ranges::sort(people, std::greater{}, &Person::age);      // by age, oldest first
std::ranges::max_element(people, {}, &Person::age);           // the oldest
std::ranges::find(people, "bob", &Person::name);              // find by name
```

The arguments are: the range, the comparator (`{}` means `std::ranges::less`),
the projection.

Sort by two keys: project to a `std::tuple`. Tuples compare element by element.

```cpp
std::ranges::sort(people, {}, [](const Person& p) { return std::tie(p.age, p.name); });
```

## 3. Lambdas, short form

```cpp
[](int x) { return x > 0; }            // no captures
[n](int x) { return x > n; }           // copy n into the lambda
[&total](int x) { total += x; }        // refer to total
[=](int x) { return x > n; }           // copy all used variables
[&](int x) { total += x; }             // refer to all used variables
```

(More in e06.)

## 4. Search and count

| Algorithm | Returns |
|-----------|---------|
| `find(r, value)` | Iterator to the first match, or `end` |
| `find_if(r, pred)` | Iterator to the first element where `pred` is true |
| `contains(r, value)` | `bool` (C++23) |
| `count(r, value)`, `count_if(r, pred)` | The number of matches |
| `any_of`, `all_of`, `none_of` | `bool`. `all_of` of an empty range is `true` |
| `min_element`, `max_element`, `minmax_element` | Iterators |
| `std::ranges::min(r)`, `max(r)` | Values (the range must not be empty) |
| `search(r, sub)` | The first position of a sub-sequence |
| `adjacent_find(r)` | The first pair of equal neighbours |
| `mismatch(a, b)` | The first position where a and b differ |
| `equal(a, b)` | `bool` |

```cpp
auto it = std::ranges::find_if(words, [](const std::string& w) { return w.size() >= 5; });
if (it != words.end()) use(*it);
```

## 5. Sorted ranges: binary search

These need a sorted range. They are O(log n).

```cpp
std::ranges::binary_search(v, 7);        // bool
std::ranges::lower_bound(v, 7);          // first element >= 7
std::ranges::upper_bound(v, 7);          // first element > 7
std::ranges::equal_range(v, 7);          // [lower_bound, upper_bound)
auto index = std::ranges::lower_bound(v, 7) - v.begin();   // iterator -> index
```

Insert and keep the order: `v.insert(std::ranges::upper_bound(v, x), x);`

## 6. Change, copy, fill

| Algorithm | Does |
|-----------|------|
| `transform(in, out, f)` | `out[i] = f(in[i])` |
| `transform(a, b, out, f)` | `out[i] = f(a[i], b[i])` |
| `copy(in, out)`, `copy_if(in, out, pred)` | Copy elements |
| `fill(r, value)` | Set all to value |
| `std::iota(first, last, start)` | `start, start+1, start+2, ...` (`<numeric>`) |
| `replace(r, old, new)`, `replace_if` | Replace values |
| `reverse(r)`, `rotate(r, middle)` | Change the order |
| `swap_ranges`, `shuffle(r, rng)` | |

**The output must have space.** `transform` and `copy` write into existing
elements. They do not make new ones. Two ways:

```cpp
std::vector<int> out(v.size());                     // 1. make the elements first
std::ranges::transform(v, out.begin(), f);

std::vector<int> out;                               // 2. an inserter calls push_back
std::ranges::transform(v, std::back_inserter(out), f);   // #include <iterator>
```

`rotate(r, middle)`: the element at `middle` becomes the first element.

## 7. Remove and unique

`remove`, `remove_if` and `unique` do **not** change the size. They move the
kept elements to the front and return the "garbage" part. Then you erase it:

```cpp
std::ranges::sort(v);
auto dup = std::ranges::unique(v);          // a subrange: the part to erase
v.erase(dup.begin(), dup.end());

std::erase_if(v, pred);                     // C++20, for remove_if: one call
```

`unique` removes only **consecutive** duplicates. Sort first.

## 8. Sorting and partitioning

| Algorithm | Does | Cost |
|-----------|------|------|
| `sort(r)` | Sort | O(n log n) |
| `stable_sort(r)` | Sort, equal elements keep their order | O(n log n) |
| `partial_sort(r, middle)` | Only the first `middle` positions are sorted | O(n log k) |
| `nth_element(r, nth)` | The `nth` element is correct; smaller ones before it | O(n) |
| `is_sorted(r)` | `bool` | O(n) |
| `partition(r, pred)` | `pred`-true elements first | O(n) |
| `stable_partition(r, pred)` | The same, keep the order in each group | O(n log n) |
| `merge(a, b, out)` | Merge two sorted ranges | O(n) |

```cpp
std::ranges::partial_sort(v, v.begin() + 3, std::greater{});   // top 3, largest first
std::ranges::nth_element(v, v.begin() + v.size() / 2);          // the median
```

## 9. Numeric algorithms (<numeric>)

```cpp
#include <numeric>
std::accumulate(v.begin(), v.end(), 0);              // sum. The type of 0 is the result type!
std::accumulate(v.begin(), v.end(), 0.0);            // sum as double
std::accumulate(v.begin(), v.end(), 1, std::multiplies{});   // product
std::ranges::fold_left(v, 0, std::plus{});           // C++23, in <algorithm>
std::reduce(v.begin(), v.end());                     // like accumulate, any order (parallel)
std::transform_reduce(a.begin(), a.end(), b.begin(), 0L);    // dot product
std::inner_product(a.begin(), a.end(), b.begin(), 0L);       // dot product (older)
std::adjacent_difference(v.begin(), v.end(), out.begin());   // out[0]=v[0], out[i]=v[i]-v[i-1]
std::partial_sum(v.begin(), v.end(), out.begin());           // running total
std::gcd(12, 18);  std::lcm(4, 6);
```

**Caution:** `std::accumulate(v.begin(), v.end(), 0)` computes in `int`,
also for a `std::vector<long>` or `double`. Give the start value in the
correct type: `0L`, `0.0`.

## 10. Function objects

`<functional>` has ready function objects: `std::plus{}`, `std::minus{}`,
`std::multiplies{}`, `std::less{}`, `std::greater{}`, `std::equal_to{}`.

```cpp
std::ranges::sort(v, std::greater{});           // descending
```

## 11. Which algorithm? A short list

| You want | Use |
|----------|-----|
| "Is there one?" | `any_of`, `contains`, `find_if` |
| "How many?" | `count_if` |
| "Make a new value from each" | `transform` |
| "Total" | `fold_left`, `accumulate`, `reduce` |
| "Keep some" | `copy_if`, `erase_if` |
| "Best one" | `max_element` with a projection |
| "Top k" | `partial_sort`, `nth_element` |
| "Where would x go" | `lower_bound` |
| "Groups" | `partition`, `stable_partition` |
| "No duplicates" | `sort` + `unique` + `erase` |

See also <https://en.cppreference.com/w/cpp/algorithm>.
