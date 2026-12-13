#include <iostream>
#include <vector>

int count_above(const std::vector<int>& v, int limit) {
    int count = 0;
    for (std::size_t i = 0; i < v.size(); ++i)
        if (v[i] > limit) ++count;
    return count;
}

const char* grade(int score) {
    if (score >= 90) return "A";
    if (score >= 50) return "B";
    return "C";
}

int main() {
    std::vector<int> v{3, 8, 1, 9, 4};
    int mode = 2;
    if (mode == 1) std::cout << "mode one\n";
    std::cout << count_above(v, 3) << '\n';
    std::cout << grade(95) << grade(60) << grade(10) << '\n';
}
