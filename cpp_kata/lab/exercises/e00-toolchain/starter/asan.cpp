// Task 3: this program compiles without warnings, but it has two memory bugs.
// Build it with -fsanitize=address and run it. Fix the bugs.
#include <iostream>
#include <vector>

double average(const std::vector<int>& v) {
    int total = 0;
    for (std::size_t i = 0; i <= v.size(); ++i) total += v[i];
    return static_cast<double>(total) / v.size();
}

int main() {
    std::vector<int> scores{70, 85, 90, 65};
    const int& first = scores[0];
    scores.push_back(100);
    std::cout << "first = " << first << '\n';
    std::cout << "average = " << average(scores) << '\n';
}
