// kata_run.hpp - helpers for main.cpp, your own program in each exercise.
//
//   kata::step("split", [] {
//       std::println("{}", kata::str(split("a,b", ',')));
//   });
//
// step() prints a title and runs the code. If the code throws (for example
// "TODO: task 3"), step() prints the exception and the program continues.
// kata::str() makes text from a value: a number, a string, a container, a
// pair or an optional. (std::println cannot print a container with g++ 14.)
#pragma once

#include <exception>
#include <optional>
#include <print>
#include <sstream>
#include <string>
#include <string_view>
#include <type_traits>
#include <utility>

namespace kata {

template <typename T>
std::string str(const T& v);

namespace detail {
template <typename T> struct is_pair : std::false_type {};
template <typename A, typename B> struct is_pair<std::pair<A, B>> : std::true_type {};
template <typename T> struct is_optional : std::false_type {};
template <typename T> struct is_optional<std::optional<T>> : std::true_type {};
}  // namespace detail

template <typename T>
std::string str(const T& v) {
    if constexpr (std::is_convertible_v<const T&, std::string_view>) {
        return '"' + std::string(std::string_view(v)) + '"';
    } else if constexpr (std::is_same_v<T, bool>) {
        return v ? "true" : "false";
    } else if constexpr (detail::is_pair<T>::value) {
        return "(" + str(v.first) + ", " + str(v.second) + ")";
    } else if constexpr (detail::is_optional<T>::value) {
        return v ? str(*v) : std::string("nullopt");
    } else if constexpr (requires(std::ostream& os) { os << v; }) {
        std::ostringstream os;
        os << v;
        return os.str();
    } else if constexpr (requires { v.begin(); v.end(); }) {
        std::string out = "{";
        bool first = true;
        for (const auto& e : v) {
            if (!first) out += ", ";
            out += str(e);
            first = false;
        }
        return out + "}";
    } else {
        return "<value>";
    }
}

template <typename F>
void step(std::string_view title, F f) {
    std::println("--- {}", title);
    try {
        f();
    } catch (const std::exception& e) {
        std::println("    exception: {}", e.what());
    }
}

}  // namespace kata
