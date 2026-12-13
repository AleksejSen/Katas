# Solution: containers

The full files are in `exercises/e03-containers/solution/`.

## task.hpp: PointHash (task 10)

```cpp
struct PointHash {
    std::size_t operator()(const Point& p) const {
        std::size_t h1 = std::hash<int>{}(p.x);
        std::size_t h2 = std::hash<int>{}(p.y);
        return h1 ^ (h2 + 0x9e3779b97f4a7c15ULL + (h1 << 6) + (h1 >> 2));
    }
};
```

## task.cpp

```cpp
// [task 1]
std::map<std::string, int> word_freq(std::string_view text) {
    std::map<std::string, int> f;
    std::istringstream in{std::string(text)};
    for (std::string w; in >> w;) ++f[w];
    return f;
}

// [task 2]
std::vector<std::pair<std::string, int>> top_n(const std::map<std::string, int>& freq,
                                               std::size_t n) {
    std::vector<std::pair<std::string, int>> all(freq.begin(), freq.end());
    // stable_sort keeps the alphabetical order of the map for the same count
    std::ranges::stable_sort(all, std::greater{}, &std::pair<std::string, int>::second);
    if (all.size() > n) all.resize(n);
    return all;
}

// [task 3]
void erase_evens(std::vector<int>& v) {
    std::erase_if(v, [](int x) { return x % 2 == 0; });
}

// [task 4]
std::optional<int> first_repeat(const std::vector<int>& v) {
    std::unordered_set<int> seen;
    for (int x : v)
        if (!seen.insert(x).second) return x;
    return std::nullopt;
}

// [task 5]
std::map<std::size_t, std::vector<std::string>> group_by_length(
    const std::vector<std::string>& words) {
    std::map<std::size_t, std::vector<std::string>> g;
    for (const auto& w : words) g[w.size()].push_back(w);
    return g;
}

// [task 6]
std::vector<double> moving_average(const std::vector<int>& v, std::size_t k) {
    std::vector<double> out;
    std::deque<int> window;
    long long sum = 0;
    for (int x : v) {
        window.push_back(x);
        sum += x;
        if (window.size() > k) {
            sum -= window.front();
            window.pop_front();
        }
        if (window.size() == k) out.push_back(static_cast<double>(sum) / k);
    }
    return out;
}

// [task 7]
std::vector<int> k_smallest(const std::vector<int>& v, std::size_t k) {
    std::priority_queue<int, std::vector<int>, std::greater<int>> heap(v.begin(), v.end());
    std::vector<int> out;
    while (out.size() < k && !heap.empty()) {
        out.push_back(heap.top());
        heap.pop();
    }
    return out;
}

// [task 8]
bool has_all(std::map<std::string, int>& m, const std::vector<std::string>& keys) {
    return std::ranges::all_of(keys, [&](const std::string& k) { return m.contains(k); });
}

// [task 9]
void append_doubles(std::vector<int>& v) {
    const std::size_t n = v.size();
    v.reserve(2 * n);
    for (std::size_t i = 0; i < n; ++i) v.push_back(2 * v[i]);
}

// [task 10]
std::size_t count_unique(const std::vector<Point>& points) {
    std::unordered_set<Point, PointHash> seen(points.begin(), points.end());
    return seen.size();
}

// [task 11]
std::array<int, 26> letter_counts(std::string_view text) {
    std::array<int, 26> c{};
    for (unsigned char ch : text)
        if (std::isalpha(ch)) ++c[std::tolower(ch) - 'a'];
    return c;
}

// [task 12]
std::vector<std::string> phones_of(const std::multimap<std::string, std::string>& book,
                                   const std::string& name) {
    std::vector<std::string> out;
    auto [first, last] = book.equal_range(name);
    for (auto it = first; it != last; ++it) out.push_back(it->second);
    return out;
}

// [task 13]
std::vector<std::string> unique_by_length(const std::vector<std::string>& words) {
    struct ByLength {
        bool operator()(const std::string& a, const std::string& b) const {
            if (a.size() != b.size()) return a.size() < b.size();
            return a < b;
        }
    };
    std::set<std::string, ByLength> s(words.begin(), words.end());
    return {s.begin(), s.end()};
}

// [task 14]
int max_window_sum(std::span<const int> v, std::size_t k) {
    int sum = std::accumulate(v.begin(), v.begin() + k, 0);
    int best = sum;
    for (std::size_t i = k; i < v.size(); ++i) {
        sum += v[i] - v[i - k];
        best = std::max(best, sum);
    }
    return best;
}
```

Includes: `<algorithm>`, `<cctype>`, `<numeric>`, `<sstream>`.
