// Tasks 6, 7 and 8: use gdb. Do not change this file.
// Build: g++ -std=c++23 -g -O0 mystery.cpp -o mystery
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

std::uint32_t step(std::uint32_t state, int i) {
    state ^= state << 13;
    state ^= state >> 17;
    state ^= state << 5;
    return state + static_cast<std::uint32_t>(i);
}

void fail_hard(int code) {
    std::cerr << "fatal error " << code << '\n';
    std::abort();
}

void check_value(std::uint32_t v) {
    if (v % 1000 == 123) fail_hard(static_cast<int>(v % 100));
}

void validate(const std::vector<std::uint32_t>& values) {
    for (std::size_t i = 0; i < values.size(); ++i) check_value(values[i]);
}

void normalize(std::vector<std::uint32_t>& values) {
    for (auto& v : values) v = v % 100000;
    validate(values);
}

int main() {
    std::uint32_t state = 2463534242u;
    std::vector<std::uint32_t> values;
    for (int i = 0; i < 1000; ++i) {
        state = step(state, i);
        values.push_back(state);
    }
    normalize(values);
    std::cout << "done\n";
}
