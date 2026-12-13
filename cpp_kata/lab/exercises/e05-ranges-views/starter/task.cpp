// e05: ranges and views. Write each function as a pipeline of views.
// The check does not permit "for", "while" or "do" in a task.
// Each task must use std::views (or the alias rv::).
#include "task.hpp"

#include <algorithm>
#include <format>
#include <functional>
#include <ranges>
#include <stdexcept>

namespace rv = std::views;
// [task 1]
std::vector<int> even_squares(const std::vector<int>& /*v*/) {
    throw std::logic_error("TODO: task 1");
}

// [task 2]
std::vector<int> first_odds(const std::vector<int>& /*v*/, std::size_t /*n*/) {
    throw std::logic_error("TODO: task 2");
}

// [task 3]
std::vector<int> squares_below(int /*limit*/) {
    throw std::logic_error("TODO: task 3");
}

// [task 4]
std::vector<int> chunk_sums(const std::vector<int>& /*v*/, std::size_t /*k*/) {
    throw std::logic_error("TODO: task 4");
}

// [task 5]
std::vector<int> pairwise_sums(const std::vector<int>& /*a*/, const std::vector<int>& /*b*/) {
    throw std::logic_error("TODO: task 5");
}

// [task 6]
std::vector<std::string> numbered(const std::vector<std::string>& /*items*/) {
    throw std::logic_error("TODO: task 6");
}

// [task 7]
std::string join(const std::vector<std::string>& /*words*/, std::string_view /*sep*/) {
    throw std::logic_error("TODO: task 7");
}

// [task 8]
std::vector<std::string> split_csv(std::string_view /*line*/) {
    throw std::logic_error("TODO: task 8");
}

// [task 9]
std::vector<double> moving_average(const std::vector<int>& /*v*/, std::size_t /*k*/) {
    throw std::logic_error("TODO: task 9");
}

// [task 10]
long count_increases(const std::vector<int>& /*v*/) {
    throw std::logic_error("TODO: task 10");
}

// [task 11]
std::vector<int> every_nth(const std::vector<int>& /*v*/, std::size_t /*n*/) {
    throw std::logic_error("TODO: task 11");
}

// [task 12]
std::vector<int> last_reversed(const std::vector<int>& /*v*/, std::size_t /*n*/) {
    throw std::logic_error("TODO: task 12");
}

// [task 13]
std::vector<std::string> keys_at_least(const std::map<std::string, int>& /*m*/, int /*min*/) {
    throw std::logic_error("TODO: task 13");
}

// [task 14]
std::vector<std::string> all_pairs(const std::vector<std::string>& /*xs*/,
                                   const std::vector<int>& /*ys*/) {
    throw std::logic_error("TODO: task 14");
}
