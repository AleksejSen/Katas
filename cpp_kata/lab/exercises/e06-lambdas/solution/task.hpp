// e06: lambdas. All tasks are in this file. Do not change the signatures.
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
inline auto make_adder(int n) {
    return [n](int x) { return x + n; };
}

// [task 2] A counter. Each call returns the next number: 1, 2, 3, ...
//          Two counters do not share their state.
inline auto make_counter() {
    return [count = 0]() mutable { return ++count; };
}

// [task 3] Sort by length, shortest first. The same length: alphabetical.
inline void sort_by_length(std::vector<std::string>& words) {
    std::ranges::sort(words, [](const std::string& a, const std::string& b) {
        if (a.size() != b.size()) return a.size() < b.size();
        return a < b;
    });
}

// [task 4] How many values are in [lo, hi] (lo and hi included).
inline long count_in_range(const std::vector<int>& v, int lo, int hi) {
    return std::ranges::count_if(v, [lo, hi](int x) { return lo <= x && x <= hi; });
}

// [task 5] A function that calls g, then f on the result: f(g(x)).
template <typename F, typename G>
auto compose(F f, G g) {
    return [f, g](auto x) { return f(g(x)); };
}

// [task 6] A generic lambda: x + x for each type that has +.
//          twice(4) == 8, twice(std::string("ab")) == "abab"
inline constexpr auto twice = [](auto x) { return x + x; };

// [task 7] The default port of a scheme: http 80, https 443, ssh 22.
//          Other scheme: throw std::invalid_argument.
//          Rule: set a const variable with an immediately invoked lambda (IIFE).
inline int default_port(std::string_view scheme) {
    const int port = [scheme] {
        if (scheme == "http") return 80;
        if (scheme == "https") return 443;
        if (scheme == "ssh") return 22;
        throw std::invalid_argument("unknown scheme");
    }();
    return port;
}

// [task 8] A table of operations: "+", "-", "*" and "max".
inline std::map<std::string, std::function<int(int, int)>> make_ops() {
    return {
        {"+", std::plus{}},
        {"-", std::minus{}},
        {"*", [](int a, int b) { return a * b; }},
        {"max", [](int a, int b) { return std::max(a, b); }},
    };
}

// [task 9] A function that returns "Hello, <name>!". The lambda owns the name.
//          Rule: move the unique_ptr into the lambda (init capture).
inline auto make_greeter(std::unique_ptr<std::string> name) {
    return [name = std::move(name)] { return "Hello, " + *name + "!"; };
}

// [task 10] click_handler() returns a function that adds 1 to clicks of this button.
struct Button {
    int clicks = 0;
    std::function<void()> click_handler() {
        return [this] { ++clicks; };
    }
};

// [task 11] This code has a bug. Fix it. make_label("x")() == "[x]"
inline std::function<std::string()> make_label(std::string text) {
    return [text] { return "[" + text + "]"; };
}

// [task 12] The n-th Fibonacci number: fib(0) == 0, fib(1) == 1, fib(10) == 55.
//           Rule: use a recursive lambda with "this auto" (C++23).
inline long fib(int n) {
    auto f = [](this auto self, int k) -> long {
        return k < 2 ? k : self(k - 1) + self(k - 2);
    };
    return f(n);
}

// [task 13] The running total: {1,2,3} -> {1,3,6}.
//           Rule: std::ranges::transform and a mutable lambda. No raw loop.
inline std::vector<int> running_total(const std::vector<int>& v) {
    std::vector<int> out(v.size());
    std::ranges::transform(v, out.begin(), [sum = 0](int x) mutable { return sum += x; });
    return out;
}

// [task 14] The last element, or fallback if the vector is empty.
//           Rule: a lambda with a template parameter list: []<typename T>(...)
inline constexpr auto last_or = []<typename T>(const std::vector<T>& v, T fallback) {
    return v.empty() ? fallback : v.back();
};
