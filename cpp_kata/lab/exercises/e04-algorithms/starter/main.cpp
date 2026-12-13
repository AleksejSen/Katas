// main.cpp: your own program for e04. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 4   compile only: you see all compiler errors and warnings
//   make run 4     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    const std::vector<int> v{4, -2, 7, 0, -5, 3};
    kata::step("sum, count_negatives, squares", [&] {
        std::println("sum       = {}", sum(v));
        std::println("negatives = {}", count_negatives(v));
        std::println("squares   = {}", kata::str(squares(v)));
    });
    kata::step("sort_people and oldest", [] {
        std::vector<Person> people{{"Cy", 30}, {"Al", 41}, {"Bo", 30}};
        sort_people(people);
        for (const auto& p : people) std::println("{} {}", p.name, p.age);
        std::println("oldest: {}", oldest(people).name);
    });
    kata::step("top3 and merge_sorted", [&] {
        std::println("top3   = {}", kata::str(top3(v)));
        std::println("merged = {}", kata::str(merge_sorted({1, 4, 9}, {2, 3, 10})));
    });
}
