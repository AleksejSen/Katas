// Kata: Lambdas - Brief code, verbose comments
//
// BUILD REQUIREMENTS:
// - C++20 standard (std::views::filter/transform, std::integral concept)
// - No special CMake args needed
// - No external dependencies
// - Compiler flags: -std=c++20 or higher
//
// IMPORTS:
// - <iostream>: Console output
// - <vector>: Dynamic array for range examples
// - <ranges>: std::views::filter, std::views::transform (C++20)
// - <concepts>: std::integral concept (implicitly included by <ranges>)
//
// Lambdas are anonymous functions that can capture variables from their scope.
// They're essential for functional programming patterns, callbacks, and
// working with STL algorithms and ranges.
//
// Key concepts:
// - Lambda syntax: [capture](params) -> return_type { body }
// - Capture by value vs reference: Copies vs references to outer variables
// - Mutable lambdas: Allow modification of captured-by-value variables
// - Lambdas with ranges: Functional-style data processing
// - Generic lambdas: Using auto for type deduction (C++14)
// - Constrained lambdas: Using concepts (C++20)

#include <iostream>
#include <vector>
#include <ranges>

int main() {
    std::cout << "=== Lambda Kata ===\n\n";
    
    // === Basic Lambda Syntax ===
    // Lambdas are anonymous functions defined inline.
    // Syntax: [capture](parameters) -> return_type { body }
    // - Capture clause: How to access outer variables
    // - Parameters: Function parameters (optional)
    // - Return type: Deduced automatically (or explicit with ->)
    // - Body: Function body
    
    auto greet = []() { std::cout << "Hello, Lambda!\n"; };
    auto add = [](int a, int b) { return a + b; };
    auto divide = [](double a, double b) -> double { // Explicit return type
        return b == 0 ? 0 : a / b;
    };
    
    greet();
    std::cout << "3 + 4 = " << add(3, 4) << "\n";
    std::cout << "10.0 / 2.0 = " << divide(10.0, 2.0) << "\n\n";
    
    // === Capture by Value vs Reference ===
    // Capture by value [x]: Creates a copy, changes to original don't affect lambda
    // Capture by reference [&x]: Creates a reference, changes to original affect lambda
    // Use value for small data that shouldn't change
    // Use reference for large data or when you need to observe changes
    
    int x = 10;
    auto capture_val = [x]() { std::cout << "Value: " << x << "\n"; };
    auto capture_ref = [&x]() { std::cout << "Ref: " << x << "\n"; };
    
    capture_val(); // Prints 10
    capture_ref(); // Prints 10
    x = 20;
    capture_val(); // Still prints 10 (captured by value)
    capture_ref(); // Prints 20 (captured by reference)
    
    // Mixed capture: [a, &b] = a by value, b by reference
    int a = 1, b = 2;
    auto mixed = [a, &b]() { std::cout << a << ":" << b << "\n"; };
    mixed(); // 1:2
    a = 10; b = 20;
    mixed(); // 1:20 (a copied, b referenced)
    
    // Capture all: [=] all by value, [&] all by reference
    auto capture_all = [=]() { std::cout << a << ":" << b << "\n"; };
    auto capture_all_ref = [&]() { std::cout << a << ":" << b << "\n"; };
    capture_all();     // 10:20 (captured current values)
    capture_all_ref(); // 10:20 (references to current values)
    std::cout << "\n";
    
    // === Mutable Lambda ===
    // By default, lambdas are const - can't modify captured-by-value variables.
    // mutable keyword allows modification (but only the local copy).
    int counter = 0;
    auto increment = [counter]() mutable {
        counter++; // Modifies the copy, not original
        std::cout << "Counter: " << counter << "\n";
    };
    increment(); // Counter: 1
    increment(); // Counter: 2
    std::cout << "Original: " << counter << "\n"; // Still 0
    std::cout << "\n";
    
    // === Lambdas with Ranges ===
    // Lambdas are perfect for functional-style data processing with ranges.
    // Common patterns: filter (predicate), transform (mapping), reduce (aggregation)
    std::vector<int> nums = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    
    auto even = [](int n) { return n % 2 == 0; };
    auto even_nums = nums | std::views::filter(even);
    std::cout << "Even: ";
    for (int n : even_nums) std::cout << n << " ";
    std::cout << "\n";
    
    auto squared = nums | std::views::transform([](int n) { return n * n; });
    std::cout << "Squared: ";
    for (int n : squared) std::cout << n << " ";
    std::cout << "\n";
    
    // Chained operations: filter even numbers, then square them
    auto processed = nums | std::views::filter(even) | std::views::transform([](int n) { return n * n; });
    std::cout << "Even squares: ";
    for (int n : processed) std::cout << n << " ";
    std::cout << "\n\n";
    
    // === Generic Lambda ===
    // Using auto for parameter types makes lambdas generic (C++14).
    // The compiler generates separate instantiations for different types.
    auto print = [](auto x) { std::cout << x << " "; };
    print(42); print(3.14); print("hello");
    std::cout << "\n\n";
    
    // === Constrained Lambda (C++20) ===
    // Concepts can constrain generic lambdas to accept only specific types.
    // This provides better error messages and type safety.
    auto print_integral = []<std::integral T>(T n) {
        std::cout << "Integral: " << n << "\n";
    };
    print_integral(42);
    // print_integral(3.14); // Compile error: not integral
    std::cout << "\n";
    
    // === Immediately Invoked Lambda ===
    // Define and call a lambda immediately. Useful for:
    // - Complex initialization
    // - Local scope for variables
    // - Computed constants
    auto result = [](int x, int y) { return x + y; }(3, 4);
    std::cout << "IIFE result: " << result << "\n";
    
    // === Lambda with Structured Binding ===
    // Lambdas can use structured binding to unpack tuples/pairs.
    auto process_pair = [](const auto& p) {
        auto [first, second] = p;
        std::cout << first << ":" << second << "\n";
    };
    process_pair(std::pair{10, 20});
    
    return 0;
}