#include "task.hpp"

#include <stdexcept>

// [task 1]
std::map<std::string, int> word_freq(std::string_view /*text*/) {
    throw std::logic_error("TODO: task 1");
}

// [task 2]
std::vector<std::pair<std::string, int>> top_n(const std::map<std::string, int>& /*freq*/,
                                               std::size_t /*n*/) {
    throw std::logic_error("TODO: task 2");
}

// [task 3] This code has a bug. Fix it.
void erase_evens(std::vector<int>& v) {
    for (auto it = v.begin(); it != v.end(); ++it)
        if (*it % 2 == 0) v.erase(it);
}

// [task 4]
std::optional<int> first_repeat(const std::vector<int>& /*v*/) {
    throw std::logic_error("TODO: task 4");
}

// [task 5]
std::map<std::size_t, std::vector<std::string>> group_by_length(
    const std::vector<std::string>& /*words*/) {
    throw std::logic_error("TODO: task 5");
}

// [task 6]
std::vector<double> moving_average(const std::vector<int>& /*v*/, std::size_t /*k*/) {
    throw std::logic_error("TODO: task 6");
}

// [task 7]
std::vector<int> k_smallest(const std::vector<int>& /*v*/, std::size_t /*k*/) {
    throw std::logic_error("TODO: task 7");
}

// [task 8] This code has a bug. Fix it.
bool has_all(std::map<std::string, int>& m, const std::vector<std::string>& keys) {
    for (const auto& k : keys)
        if (m[k] == 0) return false;
    return true;
}

// [task 9] This code has a bug. Fix it.
void append_doubles(std::vector<int>& v) {
    for (int x : v) v.push_back(2 * x);
}

// [task 10]
std::size_t count_unique(const std::vector<Point>& points) {
    std::unordered_set<Point, PointHash> seen(points.begin(), points.end());
    return seen.size();
}

// [task 11]
std::array<int, 26> letter_counts(std::string_view /*text*/) {
    throw std::logic_error("TODO: task 11");
}

// [task 12]
std::vector<std::string> phones_of(const std::multimap<std::string, std::string>& /*book*/,
                                   const std::string& /*name*/) {
    throw std::logic_error("TODO: task 12");
}

// [task 13]
std::vector<std::string> unique_by_length(const std::vector<std::string>& /*words*/) {
    throw std::logic_error("TODO: task 13");
}

// [task 14]
int max_window_sum(std::span<const int> /*v*/, std::size_t /*k*/) {
    throw std::logic_error("TODO: task 14");
}
