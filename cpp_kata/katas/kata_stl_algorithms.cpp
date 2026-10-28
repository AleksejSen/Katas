// Kata: STL Algorithms - Compact version
// Concepts: std::ranges, functional programming, C++23 algorithms

#include <iostream>
#include <vector>
#include <algorithm>
#include <numeric>
#include <functional>
#include <ranges>

int main() {
    std::cout << "=== STL Algorithms Kata ===\n\n";
    
    std::vector<int> numbers = {5, 2, 8, 1, 9, 3, 7, 4, 6};
    
    // Non-modifying algorithms with ranges
    std::cout << "=== Non-modifying Algorithms (Ranges) ===\n";
    std::cout << "Original: ";
    for (int n : numbers) std::cout << n << " ";
    std::cout << "\n";
    
    // Find with ranges
    auto it = std::ranges::find(numbers, 7);
    std::cout << "Find 7: " << (it != numbers.end() ? "found" : "not found") << "\n";
    
    // Count with ranges
    int count_fives = std::ranges::count(numbers, 5);
    std::cout << "Count 5s: " << count_fives << "\n";
    
    // Find if with ranges
    auto even = [](int n) { return n % 2 == 0; };
    auto even_it = std::ranges::find_if(numbers, even);
    if (even_it != numbers.end()) {
        std::cout << "First even: " << *even_it << "\n";
    }
    
    // All of, any of, none of with ranges
    bool all_positive = std::ranges::all_of(numbers, [](int n) { return n > 0; });
    std::cout << "All positive: " << (all_positive ? "yes" : "no") << "\n";
    
    bool any_even = std::ranges::any_of(numbers, even);
    std::cout << "Any even: " << (any_even ? "yes" : "no") << "\n";
    
    // Modifying algorithms with ranges
    std::cout << "\n=== Modifying Algorithms (Ranges) ===\n";
    
    // Sort with ranges
    std::vector<int> sorted = numbers;
    std::ranges::sort(sorted);
    std::cout << "Sorted: ";
    for (int n : sorted) std::cout << n << " ";
    std::cout << "\n";
    
    // Reverse with ranges
    std::vector<int> reversed = numbers;
    std::ranges::reverse(reversed);
    std::cout << "Reversed: ";
    for (int n : reversed) std::cout << n << " ";
    std::cout << "\n";
    
    // Transform with ranges
    auto squared_view = numbers | std::views::transform([](int n) { return n * n; });
    std::vector<int> squared(squared_view.begin(), squared_view.end());
    std::cout << "Squared: ";
    for (int n : squared) std::cout << n << " ";
    std::cout << "\n";
    
    // Remove with ranges
    auto without_5_view = numbers | std::views::filter([](int n) { return n != 5; });
    std::vector<int> without_5(without_5_view.begin(), without_5_view.end());
    std::cout << "Without 5: ";
    for (int n : without_5) std::cout << n << " ";
    std::cout << "\n";
    
    // Numeric algorithms with ranges
    std::cout << "\n=== Numeric Algorithms (Ranges) ===\n";
    
    // Fold (C++23 replacement for accumulate)
    auto sum = std::ranges::fold_left(numbers, 0, std::plus{});
    std::cout << "Sum: " << sum << "\n";
    
    auto product = std::ranges::fold_left(numbers, 1, std::multiplies{});
    std::cout << "Product: " << product << "\n";
    
    // Min/Max with ranges
    auto min_result = std::ranges::min_element(numbers);
    auto max_result = std::ranges::max_element(numbers);
    std::cout << "Min: " << *min_result << ", Max: " << *max_result << "\n";
    
    // Partition with ranges
    std::vector<int> partitioned = numbers;
    auto pivot = std::ranges::partition(partitioned, even);
    std::cout << "Partitioned (evens first): ";
    for (int n : partitioned) std::cout << n << " ";
    std::cout << "\n";
    std::cout << "Partition boundary index: "
              << std::ranges::distance(partitioned.begin(), pivot.begin()) << "\n";
    
    // Contains (C++23)
    std::cout << "\n=== C++23 Algorithms ===\n";
    std::cout << "Contains 7: " << std::boolalpha << std::ranges::contains(numbers, 7) << "\n";
    std::cout << "Contains 42: " << std::ranges::contains(numbers, 42) << "\n";
    
    return 0;
}