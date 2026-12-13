// main.cpp: your own program for e01. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 1   compile only: you see all compiler errors and warnings
//   make run 1     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("word_count: how many copies of the Doc?", [] {
        Doc d{"one two three"};
        kata::Counted::reset();
        const auto n = word_count(d);
        std::println("words = {}, copies = {}", n, kata::Counted::copies);
    });
    kata::step("append_line", [] {
        Doc d{"first"};
        append_line(d, "second");
        std::println("text = {}", kata::str(d.text));
    });
    kata::step("swap_ints", [] {
        int a = 1, b = 2;
        swap_ints(a, b);
        std::println("a = {}, b = {}", a, b);
    });
    kata::step("min_max", [] {
        const auto [lo, hi] = min_max({3, 1, 4, 1, 5});
        std::println("min = {}, max = {}", lo, hi);
    });
}
