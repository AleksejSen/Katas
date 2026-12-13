// e06: lambdas. All tasks are in this file. Do not change the signatures.
// Each starter returns a lambda that throws. Replace it with your lambda.
#pragma once

#include <algorithm>
#include <functional>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

// [task 1] A function that adds n to its argument.     make_adder(5)(2) == 7
inline auto make_adder(int /*n*/) {
    return [](int x) { throw std::logic_error("TODO: task 1"); return x; };
}

// [task 2] A counter. Each call returns the next number: 1, 2, 3, ...
//          Two counters do not share their state.
inline auto make_counter() {
    return [] { throw std::logic_error("TODO: task 2"); return 0; };
}

// [task 3] Sort by length, shortest first. The same length: alphabetical.
inline void sort_by_length(std::vector<std::string>& /*words*/) {
    throw std::logic_error("TODO: task 3");
}

// [task 4] How many values are in [lo, hi] (lo and hi included).
inline long count_in_range(const std::vector<int>& /*v*/, int /*lo*/, int /*hi*/) {
    throw std::logic_error("TODO: task 4");
}

// [task 5] A function that calls g, then f on the result: f(g(x)).
template <typename F, typename G>
auto compose(F /*f*/, G /*g*/) {
    return [](auto x) { throw std::logic_error("TODO: task 5"); return x; };
}

// [task 6] A generic lambda: x + x for each type that has +.
//          twice(4) == 8, twice(std::string("ab")) == "abab"
inline constexpr auto twice = [](auto x) { throw std::logic_error("TODO: task 6"); return x; };

// [task 7] The default port of a scheme: http 80, https 443, ssh 22.
//          Other scheme: throw std::invalid_argument.
//          Rule: set a const variable with an immediately invoked lambda (IIFE).
inline int default_port(std::string_view /*scheme*/) {
    throw std::logic_error("TODO: task 7");
}

// [task 8] A table of operations: "+", "-", "*" and "max".
inline std::map<std::string, std::function<int(int, int)>> make_ops() {
    throw std::logic_error("TODO: task 8");
}

// [task 9] A function that returns "Hello, <name>!". The lambda owns the name.
//          Rule: move the unique_ptr into the lambda (init capture).
inline auto make_greeter(std::unique_ptr<std::string> /*name*/) {
    return [] { throw std::logic_error("TODO: task 9"); return std::string(); };
}

// [task 10] click_handler() returns a function that adds 1 to clicks of this button.
struct Button {
    int clicks = 0;
    std::function<void()> click_handler() {
        throw std::logic_error("TODO: task 10");
    }
};

// [task 11] This code has a bug. Fix it. make_label("x")() == "[x]"
inline std::function<std::string()> make_label(std::string text) {
    return [&text] { return "[" + text + "]"; };
}

// [task 12] The n-th Fibonacci number: fib(0) == 0, fib(1) == 1, fib(10) == 55.
//           Rule: use a recursive lambda with "this auto" (C++23).
inline long fib(int /*n*/) {
    throw std::logic_error("TODO: task 12");
}

// [task 13] The running total: {1,2,3} -> {1,3,6}.
//           Rule: std::ranges::transform and a mutable lambda. No raw loop.
inline std::vector<int> running_total(const std::vector<int>& /*v*/) {
    throw std::logic_error("TODO: task 13");
}

// [task 14] The last element, or fallback if the vector is empty.
//           Rule: a lambda with a template parameter list: []<typename T>(...)
inline constexpr auto last_or = []<typename T>(const std::vector<T>& /*v*/, T fallback) {
    throw std::logic_error("TODO: task 14");
    return fallback;
};
