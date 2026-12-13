# Solution: values and references

The full files are in `exercises/e01-values-references/solution/`.

## task.hpp: the changed declarations

```cpp
std::size_t word_count(const Doc& d);                  // 1
void append_line(Doc& d, std::string_view line);       // 2
void swap_ints(int& a, int& b);                        // 3
std::string_view extension(std::string_view path);     // 7
int& max_ref(std::vector<int>& v);                     // 8
std::string kind(const Doc& d);                        // 10
std::string kind(Doc&& d);

class Library {
public:
    void add(Doc d) { docs_.push_back(std::move(d)); }                 // 5
    std::vector<Doc> take_all() { return std::exchange(docs_, {}); }   // 6
    ...
};

class Counter {
public:
    int value() const { return total_; }               // 9
    ...
};
```

## task.cpp

```cpp
// 4
for (const auto& d : docs) sum += d.text.size();

// 7
std::string_view extension(std::string_view path) {
    auto dot = path.rfind('.');
    if (dot == std::string_view::npos) return {};
    return path.substr(dot + 1);
}

// 10
std::string kind(const Doc&) { return "lvalue"; }
std::string kind(Doc&&) { return "rvalue"; }

// 11
const Doc* find_doc(const std::vector<Doc>& docs, std::string_view word) {
    for (const auto& d : docs)
        if (d.text.find(word) != std::string::npos) return &d;
    return nullptr;
}

// 12
for (auto& [key, value] : m) value *= 2;

// 13 (#include <algorithm>)
std::pair<int, int> min_max(const std::vector<int>& v) {
    auto [lo, hi] = std::ranges::minmax_element(v);
    return {*lo, *hi};
}
```

Tasks 1, 2, 3 and 8 change only the signature. The function bodies stay the
same.
