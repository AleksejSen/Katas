# Solution: algorithms

The full files are in `exercises/e04-algorithms/solution/`.

```cpp
// [task 1]
int sum(const std::vector<int>& v) {
    return std::ranges::fold_left(v, 0, std::plus{});   // or std::accumulate
}

// [task 2]
long count_negatives(const std::vector<int>& v) {
    return std::ranges::count_if(v, [](int x) { return x < 0; });
}

// [task 3]
bool all_positive(const std::vector<int>& v) {
    return std::ranges::all_of(v, [](int x) { return x > 0; });
}

// [task 4]
bool contains(const std::vector<int>& v, int x) {
    return std::ranges::contains(v, x);   // C++23; or find(...) != end
}

// [task 5]
std::vector<int> squares(const std::vector<int>& v) {
    std::vector<int> out(v.size());
    std::ranges::transform(v, out.begin(), [](int x) { return x * x; });
    return out;
}

// [task 6]
std::optional<std::string> first_long_word(const std::vector<std::string>& words,
                                           std::size_t min_len) {
    auto it = std::ranges::find_if(words, [=](const std::string& w) { return w.size() >= min_len; });
    if (it == words.end()) return std::nullopt;
    return *it;
}

// [task 7]
void sort_people(std::vector<Person>& people) {
    std::ranges::sort(people, {}, [](const Person& p) { return std::tie(p.age, p.name); });
}

// [task 8]
Person oldest(const std::vector<Person>& people) {
    return *std::ranges::max_element(people, {}, &Person::age);
}

// [task 9]
std::vector<int> unique_sorted(std::vector<int> v) {
    std::ranges::sort(v);
    auto dup = std::ranges::unique(v);
    v.erase(dup.begin(), dup.end());
    return v;
}

// [task 10]
void evens_first(std::vector<int>& v) {
    std::ranges::stable_partition(v, [](int x) { return x % 2 == 0; });
}

// [task 11]
std::vector<int> range_vec(int first, int count) {
    std::vector<int> out(static_cast<std::size_t>(count));
    std::iota(out.begin(), out.end(), first);
    return out;
}

// [task 12]
std::vector<int> diffs(const std::vector<int>& v) {
    if (v.size() < 2) return {};
    std::vector<int> out(v.size());
    std::adjacent_difference(v.begin(), v.end(), out.begin());
    out.erase(out.begin());   // the first element is v[0] itself
    return out;
}

// [task 13]
long dot(const std::vector<int>& a, const std::vector<int>& b) {
    return std::transform_reduce(a.begin(), a.end(), b.begin(), 0L, std::plus{},
                                 [](int x, int y) { return static_cast<long>(x) * y; });
}

// [task 14]
std::vector<int> top3(std::vector<int> v) {
    auto n = std::min<std::size_t>(3, v.size());
    std::ranges::partial_sort(v, v.begin() + static_cast<long>(n), std::greater{});
    v.resize(n);
    return v;
}

// [task 15]
void rotate_left(std::vector<int>& v, std::size_t k) {
    std::ranges::rotate(v, v.begin() + static_cast<long>(k));
}

// [task 16]
std::vector<int> merge_sorted(const std::vector<int>& a, const std::vector<int>& b) {
    std::vector<int> out;
    out.reserve(a.size() + b.size());
    std::ranges::merge(a, b, std::back_inserter(out));
    return out;
}

// [task 17]
std::size_t insert_position(const std::vector<int>& sorted, int x) {
    return static_cast<std::size_t>(std::ranges::lower_bound(sorted, x) - sorted.begin());
}

// [task 18]
bool is_anagram(std::string a, std::string b) {
    std::ranges::sort(a);
    std::ranges::sort(b);
    return a == b;   // or std::ranges::is_permutation(a, b)
}
```

Includes: `<algorithm>`, `<functional>`, `<iterator>`, `<numeric>`, `<tuple>`.

Other correct answers exist. For example, `std::accumulate` for task 1,
`std::inner_product` for task 13, and `std::ranges::is_permutation` for task 18.
