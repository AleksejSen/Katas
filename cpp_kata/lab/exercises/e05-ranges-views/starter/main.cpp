// main.cpp: your own program for e05. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 5   compile only: you see all compiler errors and warnings
//   make run 5     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    const std::vector<int> v{1, 2, 3, 4, 5, 6, 7};
    kata::step("even_squares and chunk_sums", [&] {
        std::println("even_squares = {}", kata::str(even_squares(v)));
        std::println("chunk_sums 3 = {}", kata::str(chunk_sums(v, 3)));
    });
    kata::step("numbered", [] {
        for (const auto& line : numbered({"apple", "pear", "plum"})) std::println("{}", line);
    });
    kata::step("split_csv and join", [] {
        const auto cells = split_csv("a,b,,c");
        std::println("{}", kata::str(cells));
        std::println("{}", join({"x", "y", "z"}, "-"));
    });
}
