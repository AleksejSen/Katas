// Kata: Move Semantics - Compact version
// Concepts: Move constructor, move assignment, rvalue references, std::move, C++20/23 features

#include <iostream>
#include <vector>
#include <string>
#include <utility>
#include <memory>
#include <optional>

class Buffer {
public:
    // Constructor with std::vector (modern approach)
    explicit Buffer(size_t size) : size_(size), data_(size) {
        std::cout << "Constructor: allocated " << size_ << " elements\n";
    }
    
    // Destructor (automatic with std::vector)
    ~Buffer() {
        std::cout << "Destructor: freed " << size_ << " elements\n";
    }
    
    // Copy constructor (deep copy)
    Buffer(const Buffer& other) : size_(other.size_), data_(other.data_) {
        std::cout << "Copy constructor: copied " << size_ << " elements\n";
    }
    
    // Move constructor (steal resources)
    Buffer(Buffer&& other) noexcept : size_(other.size_), data_(std::move(other.data_)) {
        other.size_ = 0;
        std::cout << "Move constructor: stole " << size_ << " elements\n";
    }
    
    // Copy assignment
    Buffer& operator=(const Buffer& other) {
        if (this != &other) {
            size_ = other.size_;
            data_ = other.data_;
            std::cout << "Copy assignment: copied " << size_ << " elements\n";
        }
        return *this;
    }
    
    // Move assignment
    Buffer& operator=(Buffer&& other) noexcept {
        if (this != &other) {
            size_ = other.size_;
            data_ = std::move(other.data_);
            other.size_ = 0;
            std::cout << "Move assignment: stole " << size_ << " elements\n";
        }
        return *this;
    }
    
    size_t size() const { return size_; }
    
private:
    size_t size_;
    std::vector<int> data_;
};

int main() {
    std::cout << "=== Move Semantics Kata ===\n\n";
    
    // Basic move semantics with std::string
    std::cout << "=== std::string Move ===\n";
    std::string str1 = "Hello";
    std::string str2 = std::move(str1); // str1 is valid but unspecified (empty in practice)
    std::cout << "str2: " << str2 << "\n";
    std::cout << "str1 after move: " << (str1.empty() ? "empty" : str1) << "\n\n";
    
    // Move with std::vector
    std::cout << "=== std::vector Move ===\n";
    std::vector<int> vec1 = {1, 2, 3, 4, 5};
    std::vector<int> vec2 = std::move(vec1); // vec1 is valid but unspecified (empty in practice)
    std::cout << "vec2 size: " << vec2.size() << "\n";
    std::cout << "vec1 size after move: " << vec1.size() << "\n\n";
    
    // Custom class with move semantics
    std::cout << "=== Custom Class Move ===\n";
    Buffer buf1(1000);
    Buffer buf2 = buf1; // Copy constructor
    // Move constructor. Moved-from objects are "valid but unspecified" in
    // general; buf1 is empty here only because our move ctor resets it
    Buffer buf3 = std::move(buf1);
    
    std::cout << "\n=== Move Assignment ===\n";
    Buffer buf4(500);
    buf4 = Buffer(2000); // Move assignment
    
    std::cout << "\n=== Return Value Optimization ===\n";
    auto create_buffer = []() {
        return Buffer(3000); // Guaranteed copy elision (C++17): prvalue, no move/copy
    };
    Buffer buf5 = create_buffer();
    
    // std::move with smart pointers
    std::cout << "\n=== Smart Pointer Move ===\n";
    auto ptr1 = std::make_unique<int>(42);
    auto ptr2 = std::move(ptr1);
    std::cout << "ptr2 value: " << *ptr2 << "\n";
    std::cout << "ptr1 is null: " << (ptr1 == nullptr) << "\n";
    
    // Move with std::optional (C++17/20)
    std::cout << "\n=== std::optional Move ===\n";
    std::optional<std::string> opt1 = "Hello";
    std::optional<std::string> opt2 = std::move(opt1);
    std::cout << "opt2: " << opt2.value() << "\n";
    // Moving an optional moves the contained value, but opt1 stays engaged
    // (holds a moved-from string), so has_value() is still true
    std::cout << "opt1 has value: " << opt1.has_value() << "\n";
    
    return 0;
}