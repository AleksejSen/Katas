// Tiny C++23 program for the multi-stage build kata.
#include <print>
#include <ranges>
#include <vector>

int main() {
    std::vector<int> nums{1, 2, 3, 4, 5};
    std::print("Hello from a multi-stage build! squares =");
    for (int sq : nums | std::views::transform([](int n) { return n * n; }))
        std::print(" {}", sq);
    std::println();
}
