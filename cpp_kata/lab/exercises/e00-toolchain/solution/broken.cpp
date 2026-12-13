#include <iostream>
#include <string>
#include <vector>

void print_line(const std::string& label, int value);   // declare before use

int sum(const std::vector<int>& v) {
    int total = 0;                                       // missing ;
    for (int x : v) total += x;
    return total;
}

int largest(const std::vector<int>& v) {
    int best = v[0];
    for (int x : v)
        if (x > best) best = x;
    return best;                                         // typo
}

void add_one(std::vector<int>& v) {                      // not const: it changes v
    for (int& x : v) x += 1;
}

int main() {
    std::vector<int> numbers{1, 2, 3, 4, 5};             // std::
    add_one(numbers);
    print_line("sum", sum(numbers));
    print_line("max", largest(numbers));
}

void print_line(const std::string& label, int value) {
    std::cout << label << " = " << value << '\n';
}
