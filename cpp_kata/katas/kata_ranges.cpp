// Kata: Ranges - C++20 Ranges Library
// Concepts: std::ranges, views, algorithms, functional programming style
// Compile: g++ -std=c++23 kata_ranges.cpp -o kata_ranges

#include <algorithm>
#include <cctype>
#include <iostream>
#include <ranges>
#include <string>
#include <vector>
#include <array>
#include <map>

// ============================================================================
// BASIC RANGE VIEWS - Transforming Data
// ============================================================================

void demonstrate_basic_views() {
  std::cout << "=== Basic Range Views ===\n";

  std::vector<int> data = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  // Filter: select even numbers
  auto even_numbers =
      data | std::views::filter([](int n) { return n % 2 == 0; });
  std::cout << "Even numbers: ";
  for (int n : even_numbers)
    std::cout << n << " ";
  std::cout << "\n";

  // Transform: square each element
  auto squared = data | std::views::transform([](int n) { return n * n; });
  std::cout << "Squared: ";
  for (int n : squared)
    std::cout << n << " ";
  std::cout << "\n";

  // Chain operations: filter then transform
  auto processed = data | std::views::filter([](int n) { return n % 2 == 0; }) |
                   std::views::transform([](int n) { return n * n; });

  std::cout << "Even squares: ";
  for (int n : processed)
    std::cout << n << " ";
  std::cout << "\n\n";
}

// ============================================================================
// SLICING VIEWS - Take, Drop, and More
// ============================================================================

void demonstrate_slicing_views() {
  std::cout << "=== Slicing Views ===\n";

  std::vector<int> data = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  // Take: first N elements
  auto first_five = data | std::views::take(5);
  std::cout << "First five: ";
  for (int n : first_five)
    std::cout << n << " ";
  std::cout << "\n";

  // Drop: skip first N elements
  auto skip_three = data | std::views::drop(3);
  std::cout << "Skip three: ";
  for (int n : skip_three)
    std::cout << n << " ";
  std::cout << "\n";

  // Take while condition is true
  auto take_while = data | std::views::take_while([](int n) { return n < 6; });
  std::cout << "Take while < 6: ";
  for (int n : take_while)
    std::cout << n << " ";
  std::cout << "\n";

  // Drop while condition is true
  auto drop_while = data | std::views::drop_while([](int n) { return n < 5; });
  std::cout << "Drop while < 5: ";
  for (int n : drop_while)
    std::cout << n << " ";
  std::cout << "\n";

  // Reverse
  auto reversed = data | std::views::reverse;
  std::cout << "Reversed: ";
  for (int n : reversed)
    std::cout << n << " ";
  std::cout << "\n\n";
}

// ============================================================================
// COMBINING VIEWS - Complex Transformations
// ============================================================================

void demonstrate_combining_views() {
  std::cout << "=== Combining Views ===\n";

  std::vector<int> data = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  // Complex pipeline: take, filter, transform, reverse
  auto complex_pipeline = data
      | std::views::take(8)                    // [1, 2, 3, 4, 5, 6, 7, 8]
      | std::views::filter([](int n) { return n % 2 != 0; })  // [1, 3, 5, 7]
      | std::views::transform([](int n) { return n * 10; })   // [10, 30, 50, 70]
      | std::views::reverse;                                        // [70, 50, 30, 10]

  std::cout << "Complex pipeline (take 8, filter odd, *10, reverse): ";
  for (int n : complex_pipeline)
    std::cout << n << " ";
  std::cout << "\n\n";
}

// ============================================================================
// RANGE ALGORITHMS - Functional Algorithms
// ============================================================================

void demonstrate_range_algorithms() {
  std::cout << "=== Range Algorithms ===\n";

  std::vector<int> data = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  // any_of
  auto is_even = [](int n) { return n % 2 == 0; };
  bool has_even = std::ranges::any_of(data, is_even);
  std::cout << "Has even numbers: " << (has_even ? "yes" : "no") << "\n";

  // all_of
  auto all_positive = std::ranges::all_of(data, [](int n) { return n > 0; });
  std::cout << "All positive: " << (all_positive ? "yes" : "no") << "\n";

  // none_of
  auto all_less_than_20 = std::ranges::none_of(data, [](int n) { return n >= 20; });
  std::cout << "None >= 20: " << (all_less_than_20 ? "yes" : "no") << "\n";

  // count
  auto count_even = std::ranges::count_if(data, is_even);
  std::cout << "Count of even numbers: " << count_even << "\n";

  // find
  auto found = std::ranges::find(data, 5);
  if (found != data.end()) {
    std::cout << "Found 5 at position: " << std::distance(data.begin(), found) << "\n";
  }

  // min/max
  auto [min_val, max_val] = std::ranges::minmax(data);
  std::cout << "Min: " << min_val << ", Max: " << max_val << "\n";

  // fold_left (C++23) - reduce operation
  auto sum = std::ranges::fold_left(data, 0, std::plus{});
  std::cout << "Sum: " << sum << "\n";

  // fold_left with different operation
  auto product = std::ranges::fold_left(data, 1, std::multiplies{});
  std::cout << "Product: " << product << "\n\n";
}

// ============================================================================
// STRING RANGES - Processing Strings
// ============================================================================

void demonstrate_string_ranges() {
  std::cout << "=== String Ranges ===\n";

  std::string text = "Hello World";

  // Transform to lowercase
  auto lowercase =
      text | std::views::transform([](unsigned char c) { return static_cast<char>(std::tolower(c)); });
  std::cout << "Lowercase: ";
  for (char c : lowercase)
    std::cout << c;
  std::cout << "\n";

  // Transform to uppercase
  auto uppercase =
      text | std::views::transform([](unsigned char c) { return static_cast<char>(std::toupper(c)); });
  std::cout << "Uppercase: ";
  for (char c : uppercase)
    std::cout << c;
  std::cout << "\n";

  // Split string (C++20)
  auto words = text | std::views::split(' ');
  std::cout << "Words: ";
  for (auto word : words) {
    std::string w(word.begin(), word.end());
    std::cout << w << " ";
  }
  std::cout << "\n";

  // Filter vowels
  auto is_vowel = [](char c) {
    return c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u' ||
           c == 'A' || c == 'E' || c == 'I' || c == 'O' || c == 'U';
  };
  auto vowels = text | std::views::filter(is_vowel);
  std::cout << "Vowels: ";
  for (char c : vowels)
    std::cout << c;
  std::cout << "\n\n";
}

// ============================================================================
// CONTAINER ADAPTORS - Different Container Types
// ============================================================================

void demonstrate_container_adaptors() {
  std::cout << "=== Container Adaptors ===\n";

  // Array
  std::array<int, 5> arr = {1, 2, 3, 4, 5};
  auto arr_squared = arr | std::views::transform([](int n) { return n * n; });
  std::cout << "Array squared: ";
  for (int n : arr_squared)
    std::cout << n << " ";
  std::cout << "\n";

  // Map (transform values)
  std::map<std::string, int> scores = {
    {"Alice", 100},
    {"Bob", 85},
    {"Charlie", 95}
  };

  auto values = scores | std::views::values;
  std::cout << "Map values: ";
  for (int score : values)
    std::cout << score << " ";
  std::cout << "\n";

  auto keys = scores | std::views::keys;
  std::cout << "Map keys: ";
  for (const auto &key : keys)
    std::cout << key << " ";
  std::cout << "\n";

  // Transform map values
  auto boosted_scores = scores | std::views::values |
                        std::views::transform([](int score) { return score + 10; });
  std::cout << "Boosted scores: ";
  for (int score : boosted_scores)
    std::cout << score << " ";
  std::cout << "\n\n";
}

// ============================================================================
// GENERATOR VIEWS - Creating Ranges on the Fly
// ============================================================================

void demonstrate_generator_views() {
  std::cout << "=== Generator Views ===\n";

  // iota: generate a sequence of numbers
  auto numbers = std::views::iota(1, 11);
  std::cout << "iota(1, 11): ";
  for (int n : numbers)
    std::cout << n << " ";
  std::cout << "\n";

  // iota with transformation
  auto squares = std::views::iota(1, 6) | std::views::transform([](int n) {
    return n * n;
  });
  std::cout << "Squares of 1-5: ";
  for (int n : squares)
    std::cout << n << " ";
  std::cout << "\n";

  // repeat: repeat a value
  auto repeated = std::views::repeat(42, 5);
  std::cout << "repeat(42, 5): ";
  for (int n : repeated)
    std::cout << n << " ";
  std::cout << "\n\n";
}

// ============================================================================
// PRACTICAL EXAMPLES - Real-World Use Cases
// ============================================================================

void demonstrate_practical_examples() {
  std::cout << "=== Practical Examples ===\n";

  // Example 1: Filter and process a list of numbers
  std::vector<int> grades = {85, 92, 78, 95, 88, 72, 90, 65, 98, 82};

  auto passing_grades = grades
      | std::views::filter([](int g) { return g >= 70; })
      | std::views::transform([](int g) { return std::string(g >= 90 ? "A" : g >= 80 ? "B" : "C"); });

  std::cout << "Grade letters (passing only): ";
  for (const auto &letter : passing_grades)
    std::cout << letter << " ";
  std::cout << "\n";

  // Example 2: Extract and transform data from a structure
  struct Person {
    std::string name;
    int age;
  };

  std::vector<Person> people = {
    {"Alice", 30},
    {"Bob", 25},
    {"Charlie", 35},
    {"Diana", 28}
  };

  auto adult_names = people
      | std::views::filter([](const Person &p) { return p.age >= 30; })
      | std::views::transform([](const Person &p) { return p.name; });

  std::cout << "Adults (age >= 30): ";
  for (const auto &name : adult_names)
    std::cout << name << " ";
  std::cout << "\n";

  // Example 3: Sliding window (C++23 views::slide)
  std::vector<int> sequence = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  std::cout << "Sliding windows of 3: ";
  for (auto window : sequence | std::views::slide(3)) {
    std::cout << "[ ";
    for (int n : window)
      std::cout << n << " ";
    std::cout << "] ";
  }
  std::cout << "\n\n";
}

// ============================================================================
// MAIN FUNCTION
// ============================================================================

int main() {
  std::cout << "=== Ranges Kata - C++20 Ranges Library ===\n\n";

  demonstrate_basic_views();
  demonstrate_slicing_views();
  demonstrate_combining_views();
  demonstrate_range_algorithms();
  demonstrate_string_ranges();
  demonstrate_container_adaptors();
  demonstrate_generator_views();
  demonstrate_practical_examples();

  std::cout << "=== Ranges are lazy and composable! ===\n";
  std::cout << "They provide a functional programming style in C++.\n";

  return 0;
}
