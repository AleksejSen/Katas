// main.cpp: your own program for e02. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 2   compile only: you see all compiler errors and warnings
//   make run 2     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("split and trim", [] {
        for (auto part : split("a, b ,c", ',')) std::println("[{}] -> [{}]", part, trim(part));
    });
    kata::step("parse_int", [] {
        for (const char* s : {"42", "-7", "x1", ""}) std::println("{} -> {}", kata::str(s), kata::str(parse_int(s)));
    });
    kata::step("format_row", [] {
        std::println("{}", format_row("tea", 3, 4.5));
        std::println("{}", format_row("coffee", 12, 10.25));
    });
    kata::step("parse_config", [] {
        std::println("{}", kata::str(parse_config("# comment\nname = lab\n port=8080\n")));
    });
}
