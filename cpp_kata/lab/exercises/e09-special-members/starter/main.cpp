// main.cpp: your own program for e09. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 9   compile only: you see all compiler errors and warnings
//   make run 9     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <utility>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("copy and move a Buffer", [] {
        Buffer a(3);
        a.set(0, 42);
        Buffer::allocations = 0;
        Buffer b = a;               // copy constructor
        Buffer c = std::move(a);    // move constructor
        std::println("b[0] = {}, c[0] = {}, a.size() = {}", b.get(0), c.get(0), a.size());
        std::println("allocations: {} (a copy allocates, a move does not)", Buffer::allocations);
    });
    kata::step("move a Record", [] {
        Record r1("first", 1000);
        Buffer::allocations = 0;
        Record r2 = std::move(r1);
        std::println("allocations for the move: {}", Buffer::allocations);
    });
}
