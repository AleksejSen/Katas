# Hints: containers

1. `std::istringstream` and `>>` give the words. `++f[w]` counts.
2. Copy the map into a vector of pairs. The map is already alphabetical.
   Then use `std::ranges::stable_sort` by the count, highest first:
   `std::ranges::stable_sort(all, std::greater{}, &std::pair<std::string, int>::second)`.
   Then `resize(n)` if the vector is larger.
3. `erase` makes `it` invalid. Use `std::erase_if(v, pred)`.
4. A `std::unordered_set<int>`. `insert(x).second` is `false` if `x` is
   already there.
5. `g[w.size()].push_back(w)`. `[]` makes the empty vector.
6. Push each value at the back and add it to a sum. When the window has more
   than `k` values, remove the front value from the sum and the deque. When
   the window has `k` values, add `sum / k` to the result.
7. A min-heap: `std::priority_queue<int, std::vector<int>, std::greater<int>>`.
   Build it from `v.begin(), v.end()`, then `top()` and `pop()` `k` times. Stop
   when the queue is empty.
8. `m[k]` inserts a missing key. Use `m.contains(k)`.
9. The range-for loop uses iterators. `push_back` makes them invalid. Save
   `n = v.size()`, then loop with an index to `n`. `reserve` is good also.
10. Hash `x` and `y` with `std::hash<int>{}`, then combine them. See LEARN.md
    section 6.
11. `std::array<int, 26> c{}` (the braces set zeros). Use `std::isalpha` and
    `std::tolower` with `unsigned char`. The index is `ch - 'a'`.
12. `auto [first, last] = book.equal_range(name);`, then loop from `first` to `last`.
13. Write a comparator struct: compare the sizes first, then the strings. Build
    `std::set<std::string, ByLength>` from the words, then return
    `{s.begin(), s.end()}`.
14. Add the first `k` values. Then move the window: add `v[i]` and subtract
    `v[i - k]`. Keep the maximum.
