// main.cpp: your own program for e07. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 7   compile only: you see all compiler errors and warnings
//   make run 7     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <cstdio>
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("FileHandle: write, then read_file", [] {
        {
            FileHandle f("main_demo.txt", "w");
            f.write("hello from main.cpp\n");
        }   // the destructor closes the file here
        std::print("{}", read_file("main_demo.txt"));
        std::remove("main_demo.txt");
    });
    kata::step("ScopeGuard", [] {
        ScopeGuard g([] { std::println("the guard runs at the end of the scope"); });
        std::println("in the scope");
    });
    kata::step("acquire_all: one acquire fails", [] {
        auto all = acquire_all({1, 2, -1});
        std::println("acquired {}", all.size());
    });
    std::println("live resources at the end: {}", live_resources());
}
