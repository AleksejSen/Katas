#include "geometry.hpp"
#include "report.hpp"
#include <iostream>

int main() {
    Rect r{3, 4};
    report(r);
    report(Rect{2, 5});
    std::cout << "big = " << area(Rect{10, 10}) << '\n';
    std::cout << "calls = " << area_calls << '\n';
}
