#include "task.hpp"

#include <stdexcept>

// [task 1]
std::size_t word_count(Doc d) {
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
void append_line(Doc d, std::string_view line) {
    d.text += line;
    d.text += '\n';
}

// [task 3]
void swap_ints(int a, int b) {
    int tmp = a;
    a = b;
    b = tmp;
}

// [task 4]
std::size_t total_chars(const std::vector<Doc>& docs) {
    std::size_t sum = 0;
    for (auto d : docs) sum += d.text.size();
    return sum;
}

// [task 7]
std::string_view extension(std::string path) {
    auto dot = path.rfind('.');
    if (dot == std::string::npos) return {};
    return std::string_view(path).substr(dot + 1);
}

// [task 8]
int max_ref(std::vector<int>& v) {
    std::size_t best = 0;
    for (std::size_t i = 1; i < v.size(); ++i)
        if (v[i] > v[best]) best = i;
    return v[best];
}

// [task 10]
std::string kind(const Doc&) { return "lvalue"; }

// [task 11]
const Doc* find_doc(const std::vector<Doc>&, std::string_view) {
    throw std::logic_error("TODO: task 11");
}

// [task 12]
void double_all(std::map<std::string, int>& m) {
    for (auto [key, value] : m) value *= 2;
}

// [task 13]
std::pair<int, int> min_max(const std::vector<int>&) {
    throw std::logic_error("TODO: task 13");
}
