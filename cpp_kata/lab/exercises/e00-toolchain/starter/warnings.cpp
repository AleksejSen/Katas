// Task 2: this file compiles, but -Wall -Wextra shows warnings.
// Fix the code so that there are no warnings and the output is correct.
#include <iostream>
#include <vector>

// Count the values that are greater than limit
int count_above(const std::vector<int>& v, int limit, int base) {
    int count;
    for (int i = 0; i < v.size(); ++i)
        if (v[i] > limit) ++count;
    return count;
}

// 90 and more: "A", 50 and more: "B", less than 50: "C"
const char* grade(int score) {
    if (score >= 90) return "A";
    if (score >= 50) return "B";
}

int main() {
    std::vector<int> v{3, 8, 1, 9, 4};
    int total = 0;
    int mode = 2;
    if (mode = 1) std::cout << "mode one\n";
    std::cout << count_above(v, 3, 0) << '\n';
    std::cout << grade(95) << grade(60) << grade(10) << '\n';
}
