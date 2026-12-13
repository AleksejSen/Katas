// e05: ranges and views. Do not change the signatures.
#pragma once

#include <cstddef>
#include <map>
#include <string>
#include <string_view>
#include <vector>

// [1] The squares of the even values, in order.        {1,2,3,4} -> {4,16}
std::vector<int> even_squares(const std::vector<int>& v);

// [2] The first n odd values.                       {2,3,5,6,7}, 2 -> {3,5}
std::vector<int> first_odds(const std::vector<int>& v, std::size_t n);

// [3] The squares 1, 4, 9, ... that are less than limit.     20 -> {1,4,9,16}
std::vector<int> squares_below(int limit);

// [4] The sum of each group of k values. The last group can be shorter.
//     {1,2,3,4,5}, 2 -> {3,7,5}
std::vector<int> chunk_sums(const std::vector<int>& v, std::size_t k);

// [5] a[i] + b[i]. Stop at the end of the shorter vector.
//     {1,2,3}, {10,20} -> {11,22}
std::vector<int> pairwise_sums(const std::vector<int>& a, const std::vector<int>& b);

// [6] Numbered lines, from 1.          {"tea","milk"} -> {"1. tea","2. milk"}
std::vector<std::string> numbered(const std::vector<std::string>& items);

// [7] The words, with sep between them.    {"a","b","c"}, ", " -> "a, b, c"
std::string join(const std::vector<std::string>& words, std::string_view sep);

// [8] The fields of a comma-separated line. Empty fields stay.
//     "a,,b" -> {"a","","b"}
std::vector<std::string> split_csv(std::string_view line);

// [9] The average of each window of k values that follow each other.
//     {1,2,3,4}, 2 -> {1.5,2.5,3.5}. Fewer than k values -> {}
std::vector<double> moving_average(const std::vector<int>& v, std::size_t k);

// [10] How many times a value is larger than the value before it.
//      {1,3,2,4,5} -> 3
long count_increases(const std::vector<int>& v);

// [11] Every n-th value, from the first.          {1,2,3,4,5}, 2 -> {1,3,5}
std::vector<int> every_nth(const std::vector<int>& v, std::size_t n);

// [12] The last n values, in reverse order.        {1,2,3,4}, 2 -> {4,3}
std::vector<int> last_reversed(const std::vector<int>& v, std::size_t n);

// [13] The keys of the map whose value is at least min, in key order.
std::vector<std::string> keys_at_least(const std::map<std::string, int>& m, int min);

// [14] All pairs (x, y) with x from xs and y from ys, as "x-y".
//      {"a","b"}, {1,2} -> {"a-1","a-2","b-1","b-2"}
std::vector<std::string> all_pairs(const std::vector<std::string>& xs,
                                   const std::vector<int>& ys);
