# Solution: ranges and views

The full files are in `exercises/e05-ranges-views/solution/`. The file uses
`namespace rv = std::views;`.

```cpp
// [task 1]
std::vector<int> even_squares(const std::vector<int>& v) {
    return v | rv::filter([](int x) { return x % 2 == 0; })
             | rv::transform([](int x) { return x * x; })
             | std::ranges::to<std::vector>();
}

// [task 2]
std::vector<int> first_odds(const std::vector<int>& v, std::size_t n) {
    return v | rv::filter([](int x) { return x % 2 != 0; })
             | rv::take(n)
             | std::ranges::to<std::vector>();
}

// [task 3]
std::vector<int> squares_below(int limit) {
    return rv::iota(1)
         | rv::transform([](int x) { return x * x; })
         | rv::take_while([limit](int sq) { return sq < limit; })
         | std::ranges::to<std::vector>();
}

// [task 4]
std::vector<int> chunk_sums(const std::vector<int>& v, std::size_t k) {
    return v | rv::chunk(k)
             | rv::transform([](auto group) { return std::ranges::fold_left(group, 0, std::plus{}); })
             | std::ranges::to<std::vector>();
}

// [task 5]
std::vector<int> pairwise_sums(const std::vector<int>& a, const std::vector<int>& b) {
    return rv::zip_transform(std::plus{}, a, b) | std::ranges::to<std::vector>();
}

// [task 6]
std::vector<std::string> numbered(const std::vector<std::string>& items) {
    return items | rv::enumerate
                 | rv::transform([](auto pair) {
                       auto [i, item] = pair;
                       return std::format("{}. {}", i + 1, item);
                   })
                 | std::ranges::to<std::vector>();
}

// [task 7]
std::string join(const std::vector<std::string>& words, std::string_view sep) {
    return words | rv::join_with(sep) | std::ranges::to<std::string>();
}

// [task 8]
std::vector<std::string> split_csv(std::string_view line) {
    return line | rv::split(',')
                | rv::transform([](auto field) { return std::string(field.begin(), field.end()); })
                | std::ranges::to<std::vector>();
}

// [task 9]
std::vector<double> moving_average(const std::vector<int>& v, std::size_t k) {
    return v | rv::slide(k)
             | rv::transform([k](auto window) {
                   return std::ranges::fold_left(window, 0.0, std::plus{}) / static_cast<double>(k);
               })
             | std::ranges::to<std::vector>();
}

// [task 10]
long count_increases(const std::vector<int>& v) {
    return std::ranges::count_if(v | rv::pairwise,
                                 [](auto pair) { return std::get<1>(pair) > std::get<0>(pair); });
}

// [task 11]
std::vector<int> every_nth(const std::vector<int>& v, std::size_t n) {
    return v | rv::stride(n) | std::ranges::to<std::vector>();
}

// [task 12]
std::vector<int> last_reversed(const std::vector<int>& v, std::size_t n) {
    return v | rv::reverse | rv::take(n) | std::ranges::to<std::vector>();
}

// [task 13]
std::vector<std::string> keys_at_least(const std::map<std::string, int>& m, int min) {
    return m | rv::filter([min](const auto& kv) { return kv.second >= min; })
             | rv::keys
             | std::ranges::to<std::vector>();
}

// [task 14]
std::vector<std::string> all_pairs(const std::vector<std::string>& xs,
                                   const std::vector<int>& ys) {
    return rv::cartesian_product(xs, ys)
         | rv::transform([](auto pair) {
               auto [x, y] = pair;
               return std::format("{}-{}", x, y);
           })
         | std::ranges::to<std::vector>();
}
```

## Notes

- Each function returns a container, not a view. A view of a parameter can
  dangle after the function returns.
- Task 3: `iota(1)` has no end. `take_while` must come after `transform`.
  If it comes first, it tests `x`, not the square.
- Task 4 and 9: each element of `chunk` and `slide` is a range. An algorithm
  (`fold_left`) reduces it to one value.
- Task 5: `zip_transform(f, a, b)` is the same as
  `zip(a, b) | transform([](auto p) { auto [x, y] = p; return x + y; })`.
- Task 8: `split` keeps empty fields, also the last one in `"x,y,"`.
- Task 10: `pairwise` is `adjacent<2>`. It gives `size() - 1` tuples, and no
  tuple for 0 or 1 values.
- Task 14: `cartesian_product` changes the last range first, like two nested
  loops.
