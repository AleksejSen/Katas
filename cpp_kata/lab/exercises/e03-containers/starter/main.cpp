// main.cpp: your own program for e03. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 3   compile only: you see all compiler errors and warnings
//   make run 3     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("word_freq and top_n", [] {
        const auto freq = word_freq("the cat and the dog and the bird");
        std::println("freq  = {}", kata::str(freq));
        std::println("top 2 = {}", kata::str(top_n(freq, 2)));
    });
    kata::step("erase_evens", [] {
        std::vector<int> v{1, 2, 3, 4, 5, 6};
        erase_evens(v);
        std::println("{}", kata::str(v));
    });
    kata::step("k_smallest", [] {
        std::println("{}", kata::str(k_smallest({9, 4, 7, 1, 8, 2}, 3)));
    });
    kata::step("count_unique", [] {
        std::println("{}", count_unique({{1, 2}, {3, 4}, {1, 2}}));
    });
}
