// Task 1: this file does not compile. Fix the errors.
// Do not change what the program prints (see README.md).
#include <iostream>
#include <string>
#include <vector>

int sum(const std::vector<int>& v) {
    int total = 0
    for (int x : v) total += x;
    return total;
}

int largest(const std::vector<int>& v) {
    int best = v[0];
    for (int x : v)
        if (x > best) best = x;
    return bset;
}

void add_one(const std::vector<int>& v) {
    for (int& x : v) x += 1;
}

int main() {
    vector<int> numbers{1, 2, 3, 4, 5};
    add_one(numbers);
    print_line("sum", sum(numbers));
    print_line("max", largest(numbers));
}

void print_line(const std::string& label, int value) {
    std::cout << label << " = " << value << '\n';
}
