# Ranges and views: pipelines

**Scenario:** A reporting tool has many small data steps: filter, convert,
group and join. The team wants each step as one short pipeline of views,
not as a loop with temporary vectors.

Work directory: `kata path e5` · Files: `task.cpp` (and `task.hpp` to read)

`task.hpp` describes each function and gives an example. Do not change the
signatures.

Write each function as a pipeline: `input | view | view | std::ranges::to<...>()`.
The check fails if a task contains `for`, `while` or `do`. Each task must use
a view from `std::views` (the starter has the alias `rv` for it).

---

## Tasks

| # | Function | A possible view |
|---|----------|-----------------|
| 1 | `even_squares` | `filter`, `transform` |
| 2 | `first_odds` | `filter`, `take` |
| 3 | `squares_below` | `iota` (no end), `transform`, `take_while` |
| 4 | `chunk_sums` | `chunk` |
| 5 | `pairwise_sums` | `zip_transform` or `zip` |
| 6 | `numbered` | `enumerate` |
| 7 | `join` | `join_with` |
| 8 | `split_csv` | `split` |
| 9 | `moving_average` | `slide` |
| 10 | `count_increases` | `pairwise` (or `adjacent<2>`) |
| 11 | `every_nth` | `stride` |
| 12 | `last_reversed` | `reverse`, `take` |
| 13 | `keys_at_least` | `filter`, `keys` |
| 14 | `all_pairs` | `cartesian_product` |

You can use other views if the result is correct and there is no loop.

---

Check your work: `kata check e5`
