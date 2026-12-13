// main.cpp: your own program for e10. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 10   compile only: you see all compiler errors and warnings
//   make run 10     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <utility>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("Person: copies and moves", [] {
        Person a("Ada", "ada@example.com");
        kata::Counted::reset();
        Person b = a;
        Person c = std::move(a);
        std::println("copies = {}, moves = {}", kata::Counted::copies, kata::Counted::moves);
        std::println("{} <{}>", c.name(), c.email());
    });
    kata::step("Circle: move", [] {
        Circle a(1.0);
        kata::Counted::reset();
        Circle b = std::move(a);
        std::println("area = {:.3f}, copies = {}, moves = {}", b.area(), kata::Counted::copies,
                     kata::Counted::moves);
    });
    kata::step("Socket", [] {
        std::vector<Socket> all;
        for (int port = 8000; port < 8003; ++port) all.emplace_back(port);
        std::println("open connections: {}", live_conns());
    });
    std::println("open connections at the end: {}", live_conns());
}
