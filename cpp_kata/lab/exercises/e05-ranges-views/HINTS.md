# Hints: ranges and views

General: end each pipeline with `| std::ranges::to<std::vector>()`. The
compiler finds the element type.

1. `v | rv::filter(is_even) | rv::transform(square) | std::ranges::to<std::vector>()`.
2. `rv::take(n)` after the filter. `take` stops early if there are fewer values.
3. `rv::iota(1)` has no end. `rv::take_while(...)` gives the end. Put
   `take_while` after `transform`, so that it tests the square.
4. Each element of `rv::chunk(k)` is a range. Use
   `std::ranges::fold_left(group, 0, std::plus{})` on it.
5. `rv::zip_transform(std::plus{}, a, b)`. `zip` stops at the shorter range.
6. Each element of `rv::enumerate` is a tuple `(index, value)`. Use
   `auto [i, item] = pair;` and `std::format("{}. {}", i + 1, item)`.
7. `words | rv::join_with(sep) | std::ranges::to<std::string>()`.
8. Each element of `rv::split(',')` is a range of `char`. Make a string with
   `std::string(field.begin(), field.end())`.
9. `rv::slide(k)` gives each window of `k` values. If `v` has fewer values,
   it gives no window. Sum with `fold_left(window, 0.0, std::plus{})`.
10. `rv::pairwise` gives tuples `(v[i], v[i+1])`. Use `std::ranges::count_if`
    and `std::get<0>` / `std::get<1>`.
11. `rv::stride(n)`.
12. `rv::reverse | rv::take(n)`.
13. `filter` on `kv.second`, then `rv::keys`. A `std::map` is already in key order.
14. `rv::cartesian_product(xs, ys)` gives tuples `(x, y)` in the correct order.
