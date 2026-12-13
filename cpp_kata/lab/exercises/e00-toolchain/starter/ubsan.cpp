// Task 4: the results are wrong for large n. Build it with
// -fsanitize=undefined and run it. Fix the bug.
#include <iostream>

int factorial(int n) {
    int result = 1;
    for (int i = 2; i <= n; ++i) result *= i;
    return result;
}

int main() {
    for (int n : {5, 13, 20})
        std::cout << n << "! = " << factorial(n) << '\n';
}
