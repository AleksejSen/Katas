// main.cpp: your own program for e06. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 6   compile only: you see all compiler errors and warnings
//   make run 6     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("make_adder", [] {
        auto add5 = make_adder(5);
        std::println("add5(2) = {}", add5(2));
    });
    kata::step("make_counter", [] {
        auto next = make_counter();
        next();
        next();
        std::println("third call = {}", next());
    });
    kata::step("compose", [] {
        auto inc_then_double = compose([](int x) { return x * 2; }, [](int x) { return x + 1; });
        std::println("compose(...)(3) = {}", inc_then_double(3));
    });
    kata::step("fib and running_total", [] {
        std::println("fib(10) = {}", fib(10));
        std::println("running_total = {}", kata::str(running_total({1, 2, 3, 4})));
    });
}
