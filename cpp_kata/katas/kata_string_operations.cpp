// Kata: String Operations - Compact version
// Concepts: std::string, std::string_view, std::ranges, C++23 string features

#include <iostream>
#include <string>
#include <string_view>
#include <algorithm>
#include <cctype>
#include <sstream>
#include <vector>
#include <ranges>

int main() {
    std::string text = "  Hello World  ";
    
    // Basic operations with C++23 features
    std::cout << "Original: '" << text << "'\n";
    
    // C++23 contains
    std::cout << std::boolalpha;
    std::cout << "Contains 'World': " << text.contains("World") << "\n";
    std::cout << "Starts with '  ': " << text.starts_with("  ") << "\n";
    std::cout << "Ends with '  ': " << text.ends_with("  ") << "\n";
    
    // Trim using ranges
    auto is_space = [](unsigned char c) { return std::isspace(c); };
    auto trim_view = text | std::views::drop_while(is_space) 
                          | std::views::reverse 
                          | std::views::drop_while(is_space)
                          | std::views::reverse;
    std::string trimmed(trim_view.begin(), trim_view.end());
    std::cout << "Trimmed: '" << trimmed << "'\n";
    
    // Case conversion with ranges
    auto to_upper = [](unsigned char c) { return static_cast<char>(std::toupper(c)); };
    auto upper_view = text | std::views::transform(to_upper);
    std::string upper(upper_view.begin(), upper_view.end());
    std::cout << "Upper: '" << upper << "'\n";
    
    // String view (no copy)
    std::string_view view(text);
    std::cout << "String view: " << view << "\n";
    
    // Splitting with ranges (C++20)
    std::string csv = "apple,banana,cherry";
    auto split_view = csv | std::views::split(',');
    std::vector<std::string> fruits;
    for (auto range : split_view) {
        fruits.emplace_back(range.begin(), range.end());
    }
    
    std::cout << "Split result: ";
    for (const auto& f : fruits) std::cout << f << " ";
    std::cout << "\n";
    
    // Joining with ranges
    auto joined_view = fruits | std::views::join_with('|');
    std::string joined(joined_view.begin(), joined_view.end());
    std::cout << "Joined: " << joined << "\n";
    
    // String view operations
    std::string_view text_view(text);
    auto sub_view = text_view | std::views::drop(2) | std::views::take(5);
    std::cout << "Substring view: " << std::string(sub_view.begin(), sub_view.end()) << "\n";
    
    return 0;
}