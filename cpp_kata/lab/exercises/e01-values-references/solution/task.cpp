#include "task.hpp"

#include <algorithm>

// [task 1]
std::size_t word_count(const Doc& d) {
    std::size_t words = 0;
    bool in_word = false;
    for (char c : d.text) {
        if (c == ' ') {
            in_word = false;
        } else if (!in_word) {
            in_word = true;
            ++words;
        }
    }
    return words;
}

// [task 2]
void append_line(Doc& d, std::string_view line) {
    d.text += line;
    d.text += '\n';
}

// [task 3]
void swap_ints(int& a, int& b) {
    int tmp = a;
    a = b;
    b = tmp;
}

// [task 4]
std::size_t total_chars(const std::vector<Doc>& docs) {
    std::size_t sum = 0;
    for (const auto& d : docs) sum += d.text.size();
    return sum;
}

// [task 7]
std::string_view extension(std::string_view path) {
    auto dot = path.rfind('.');
    if (dot == std::string_view::npos) return {};
    return path.substr(dot + 1);
}

// [task 8]
int& max_ref(std::vector<int>& v) {
    std::size_t best = 0;
    for (std::size_t i = 1; i < v.size(); ++i)
        if (v[i] > v[best]) best = i;
    return v[best];
}

// [task 10]
std::string kind(const Doc&) { return "lvalue"; }
std::string kind(Doc&&) { return "rvalue"; }

// [task 11]
const Doc* find_doc(const std::vector<Doc>& docs, std::string_view word) {
    for (const auto& d : docs)
        if (d.text.find(word) != std::string::npos) return &d;
    return nullptr;
}

// [task 12]
void double_all(std::map<std::string, int>& m) {
    for (auto& [key, value] : m) value *= 2;
}

// [task 13]
std::pair<int, int> min_max(const std::vector<int>& v) {
    auto [lo, hi] = std::ranges::minmax_element(v);
    return {*lo, *hi};
}
