# Containers: vector, map, set, unordered, adaptors, span

**Scenario:** You write the data part of a text analysis tool. It counts
words, groups them, and finds duplicates. Three functions from a colleague
have container bugs.

Work directory: `kata path e3` · Files: `task.hpp`, `task.cpp`

`task.hpp` describes each function and gives examples. Do not change the
signatures.

---

## Tasks

### Maps and sets

1. `word_freq`: count each word in a `std::map`.
2. `top_n`: the `n` most frequent words. The highest count comes first. For
   the same count, use alphabetical order.
4. `first_repeat`: the first value that occurs for the second time. It must
   be fast for 200000 values (use a hash set).
5. `group_by_length`: a map from the length to the words with that length.

### Fix the bugs

3. `erase_evens` removes the even numbers, but it has a bug. Fix it. Use the
   C++20 way.
8. `has_all` must not change the map, but it adds keys. Fix it. A key with
   the value 0 also exists.
9. `append_doubles` crashes with AddressSanitizer. Fix it.

### Sequences and adaptors

6. `moving_average`: the average of each window of `k` values. A
   `std::deque` is a good window.
7. `k_smallest`: the `k` smallest values in ascending order. Use a
   `std::priority_queue`.

### Hashing

10. `PointHash` returns 0 for all points, so `std::unordered_set` is very
    slow. Write a good hash. Combine the hashes of `x` and `y`. `{1, 2}` and
    `{2, 1}` must have different hashes.

### Fixed size, multimap, comparators, span

11. `letter_counts`: count the letters in a `std::array<int, 26>`.
12. `phones_of`: all numbers of a name in a `std::multimap`. Use
    `equal_range`.
13. `unique_by_length`: remove duplicates and sort by length, then
    alphabetically. Use a `std::set` with your own comparator.
14. `max_window_sum`: the largest sum of `k` consecutive values. The
    parameter is a `std::span`, so the function accepts a `std::array`, a
    `std::vector` and a C array.

---

Check your work: `kata check e3`
