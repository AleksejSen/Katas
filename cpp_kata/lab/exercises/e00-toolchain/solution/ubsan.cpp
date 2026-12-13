#include <cstdint>
#include <iostream>

std::uint64_t factorial(int n) {
    std::uint64_t result = 1;
    for (int i = 2; i <= n; ++i) result *= i;
    return result;
}

int main() {
    for (int n : {5, 13, 20})
        std::cout << n << "! = " << factorial(n) << '\n';
}
