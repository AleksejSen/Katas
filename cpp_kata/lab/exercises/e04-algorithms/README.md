# Algorithms: replace raw loops with the standard library

**Scenario:** A code review found 18 hand-written loops. All of them work,
but they are long, and some of them are slow (O(n²)). The team rule is: use
a standard algorithm when one exists.

Work directory: `kata path e4` · Files: `task.cpp` (and `task.hpp` to read)

Each function in `task.cpp` already works. Rewrite each function with
algorithms from `<algorithm>` and `<numeric>`. The check fails if a task
contains `for`, `while` or `do`. The behaviour must stay the same.

Use the `std::ranges::` versions where they exist. They take a whole
container, and they accept a projection.

---

## Tasks

| # | Function | A possible algorithm |
|---|----------|----------------------|
| 1 | `sum` | `std::ranges::fold_left` or `std::accumulate` |
| 2 | `count_negatives` | `count_if` |
| 3 | `all_positive` | `all_of` |
| 4 | `contains` | `std::ranges::contains` (C++23) or `find` |
| 5 | `squares` | `transform` |
| 6 | `first_long_word` | `find_if` |
| 7 | `sort_people` | `sort` with a projection (age, then name) |
| 8 | `oldest` | `max_element` with a projection |
| 9 | `unique_sorted` | `sort`, `unique`, `erase` |
| 10 | `evens_first` | `stable_partition` |
| 11 | `range_vec` | `std::iota` |
| 12 | `diffs` | `std::adjacent_difference` |
| 13 | `dot` | `std::transform_reduce` or `std::inner_product` |
| 14 | `top3` | `partial_sort` |
| 15 | `rotate_left` | `rotate` |
| 16 | `merge_sorted` | `merge` with `std::back_inserter` |
| 17 | `insert_position` | `lower_bound` (it must be O(log n)) |
| 18 | `is_anagram` | `sort` both, or `is_permutation` |

You can use another algorithm if the result is correct and there is no loop.

---

Check your work: `kata check e4`
