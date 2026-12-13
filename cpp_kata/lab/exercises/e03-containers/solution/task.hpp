// e03: containers. Do not change the signatures.
#pragma once

#include <array>
#include <cstddef>
#include <deque>
#include <functional>
#include <map>
#include <optional>
#include <queue>
#include <set>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

// [task 1] How often each word occurs. Words are separated by spaces.
std::map<std::string, int> word_freq(std::string_view text);

// [task 2] The n most frequent words: the highest count first. For the same
// count, alphabetical order. If there are fewer than n words, return all.
std::vector<std::pair<std::string, int>> top_n(const std::map<std::string, int>& freq,
                                               std::size_t n);

// [task 3] Remove all even numbers. Keep the order of the other numbers.
void erase_evens(std::vector<int>& v);

// [task 4] The first value that occurs for the second time, while you read
// from left to right: {3, 1, 4, 1, 3} -> 1. No repeat: std::nullopt.
std::optional<int> first_repeat(const std::vector<int>& v);

// [task 5] Group the words by their length. Keep the input order in a group.
std::map<std::size_t, std::vector<std::string>> group_by_length(
    const std::vector<std::string>& words);

// [task 6] The average of each window of k consecutive values:
// {1, 2, 3, 4}, k = 2 -> {1.5, 2.5, 3.5}. k > size: empty result. k >= 1.
std::vector<double> moving_average(const std::vector<int>& v, std::size_t k);

// [task 7] The k smallest values, in ascending order. Use a std::priority_queue.
std::vector<int> k_smallest(const std::vector<int>& v, std::size_t k);

// [task 8] True if each key is in the map. Do not change the map.
bool has_all(std::map<std::string, int>& m, const std::vector<std::string>& keys);

// [task 9] Add the double of each element to the end: {1, 2} -> {1, 2, 2, 4}.
void append_doubles(std::vector<int>& v);

// [task 10] A point, and a hash for it, for std::unordered_set<Point, PointHash>.
struct Point {
    int x;
    int y;
    bool operator==(const Point&) const = default;
};

struct PointHash {
    std::size_t operator()(const Point& p) const {
        std::size_t h1 = std::hash<int>{}(p.x);
        std::size_t h2 = std::hash<int>{}(p.y);
        return h1 ^ (h2 + 0x9e3779b97f4a7c15ULL + (h1 << 6) + (h1 >> 2));
    }
};

// The number of different points.
std::size_t count_unique(const std::vector<Point>& points);

// [task 11] How often each letter a-z occurs (case-insensitive). Index 0 is 'a'.
std::array<int, 26> letter_counts(std::string_view text);

// [task 12] All phone numbers of name, in the order of the multimap.
// Use equal_range.
std::vector<std::string> phones_of(const std::multimap<std::string, std::string>& book,
                                   const std::string& name);

// [task 13] The words without duplicates, ordered by length, and for the
// same length alphabetically. Use a std::set with your own comparator.
std::vector<std::string> unique_by_length(const std::vector<std::string>& words);

// [task 14] The largest sum of k consecutive values. k is between 1 and size.
int max_window_sum(std::span<const int> v, std::size_t k);
