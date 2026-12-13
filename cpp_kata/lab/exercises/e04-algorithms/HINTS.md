# Hints: algorithms

1. `std::ranges::fold_left(v, 0, std::plus{})` or
   `std::accumulate(v.begin(), v.end(), 0)`.
2. `std::ranges::count_if(v, [](int x) { return x < 0; })`.
3. `std::ranges::all_of` with `x > 0`.
4. `std::ranges::contains(v, x)`.
5. Make `out(v.size())` first. Then `std::ranges::transform(v, out.begin(), ...)`.
6. `find_if` returns an iterator. Compare it with `words.end()`. Capture
   `min_len` in the lambda.
7. `std::ranges::sort(people, {}, projection)`. The projection returns
   `std::tie(p.age, p.name)`.
8. `*std::ranges::max_element(people, {}, &Person::age)`. For equal values,
   `max_element` returns the first one.
9. `sort`, then `auto dup = std::ranges::unique(v);`, then
   `v.erase(dup.begin(), dup.end())`.
10. `std::ranges::stable_partition(v, is_even)`.
11. Make a vector with `count` elements, then `std::iota(out.begin(), out.end(), first)`.
12. `std::adjacent_difference` writes `v[0]` first. Remove that element.
    Return early if `v.size() < 2`.
13. `std::transform_reduce(a.begin(), a.end(), b.begin(), 0L, std::plus{}, multiply)`.
    Multiply in `long`, or `100000 * 100000` overflows.
14. `n = std::min<std::size_t>(3, v.size())`. Then
    `std::ranges::partial_sort(v, v.begin() + n, std::greater{})` and `v.resize(n)`.
15. `std::ranges::rotate(v, v.begin() + k)`.
16. `reserve`, then `std::ranges::merge(a, b, std::back_inserter(out))`.
17. `std::ranges::lower_bound(sorted, x) - sorted.begin()`, cast to `std::size_t`.
18. The parameters are copies, so you can sort them. Then compare.
