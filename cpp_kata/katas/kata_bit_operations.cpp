// Kata: Bit Operations - Brief code, verbose comments
// Compile: g++ -std=c++23 kata_bit_operations.cpp -o kata_bit_operations
//
// BUILD REQUIREMENTS:
// - C++20 standard (std::popcount, std::rotl, std::endian); C++23 for std::byteswap
// - No special CMake args needed
// - No external dependencies
// - Compiler flags: -std=c++23 or higher
//
// IMPORTS:
// - <iostream>: Console output
// - <bitset>: std::bitset for fixed-size bit sequences
// - <cstdint>: Fixed-width integer types (uint8_t, uint32_t)
// - <bit>: C++20 bit utilities (std::popcount, std::rotl, std::byteswap, etc.)
//
// Bit manipulation is essential for systems programming, optimization, and
// working with hardware interfaces. This kata covers the most important
// bit operations and patterns used in real-world C++ programming.
//
// Key concepts:
// - Bitwise operators: AND, OR, XOR, NOT, shifts
// - Bitmasks: Using bits as compact boolean flags
// - Common patterns: Setting, clearing, toggling individual bits
// - std::bitset: Fixed-size bit sequence with helper methods
// - C++20 bit utilities: Modern, efficient bit manipulation functions

#include <iostream>
#include <bitset>
#include <cstdint>
#include <bit>

int main() {
    std::cout << "=== Bit Operations Kata ===\n\n";

    // === Basic Bitwise Operators ===
    // These operators work on individual bits of integers:
    // - AND (&): 1 only if both bits are 1 (used for masking)
    // - OR (|): 1 if either bit is 1 (used for combining)
    // - XOR (^): 1 if bits are different (used for toggling)
    // - NOT (~): Flips all bits (used for inversion)
    // - Left shift (<<): Moves bits left, fills with 0 (multiplies by 2^n)
    // - Right shift (>>): Moves bits right (divides by 2^n)
    uint8_t a = 0b11001100; // Binary literal (C++14)
    uint8_t b = 0b10101010;
    
    std::cout << "a: " << std::bitset<8>(a) << "\n";
    std::cout << "a & b: " << std::bitset<8>(a & b) << " (AND)\n";
    std::cout << "a | b: " << std::bitset<8>(a | b) << " (OR)\n";
    std::cout << "a ^ b: " << std::bitset<8>(a ^ b) << " (XOR)\n";
    std::cout << "~a:    " << std::bitset<8>(~a) << " (NOT)\n";
    std::cout << "a << 2: " << std::bitset<8>(a << 2) << " (left shift)\n";
    std::cout << "a >> 2: " << std::bitset<8>(a >> 2) << " (right shift)\n\n";

    // === Bitmasks and Flags ===
    // Using individual bits as boolean flags provides compact storage.
    // Each bit represents a different permission or state.
    // Common pattern: enum with bit positions, combine with OR, check with AND.
    enum Flags { READ = 0b0001, WRITE = 0b0010, EXEC = 0b0100, APPEND = 0b1000 };
    
    uint8_t perms = READ | WRITE; // Combine flags with OR
    std::cout << "Permissions: " << std::bitset<4>(perms) << "\n";
    
    // Check flag: (value & FLAG) evaluates to non-zero if set
    std::cout << "Can read: " << ((perms & READ) ? "yes" : "no") << "\n";
    std::cout << "Can exec: " << ((perms & EXEC) ? "yes" : "no") << "\n";
    
    // Add flag: value |= FLAG
    perms |= EXEC;
    std::cout << "After add EXEC: " << std::bitset<4>(perms) << "\n";
    
    // Remove flag: value &= ~FLAG (AND with complement)
    perms &= ~WRITE;
    std::cout << "After remove WRITE: " << std::bitset<4>(perms) << "\n";
    
    // Toggle flag: value ^= FLAG
    perms ^= APPEND;
    std::cout << "After toggle APPEND: " << std::bitset<4>(perms) << "\n\n";

    // === Common Bit Manipulation Patterns ===
    // These are the most frequently used bit operations:
    // - Check bit N: (value >> N) & 1
    // - Set bit N: value |= (1 << N)
    // - Clear bit N: value &= ~(1 << N)
    // - Toggle bit N: value ^= (1 << N)
    // - Get lowest set bit: value & -value
    // - Clear lowest set bit: value &= (value - 1)
    uint32_t val = 0b10101010101010101010101010101010;
    int pos = 5;
    
    std::cout << "Original: " << std::bitset<32>(val) << "\n";
    val |= (1u << pos); // Set bit
    std::cout << "After set bit " << pos << ": " << std::bitset<32>(val) << "\n";
    val &= ~(1u << pos); // Clear bit
    std::cout << "After clear bit " << pos << ": " << std::bitset<32>(val) << "\n";
    val ^= (1u << pos); // Toggle bit
    std::cout << "After toggle bit " << pos << ": " << std::bitset<32>(val) << "\n";
    val &= (val - 1); // Clear lowest set bit
    std::cout << "After clear lowest: " << std::bitset<32>(val) << "\n\n";

    // === std::bitset ===
    // Fixed-size bit sequence with helpful methods for:
    // - Setting, resetting, flipping individual bits
    // - Counting set bits
    // - Testing individual bits
    // Use when you need a fixed number of bits with rich API.
    std::bitset<16> bits(0b1101011010101010);
    std::cout << "Bitset: " << bits << "\n";
    std::cout << "Set bits: " << bits.count() << "\n";
    bits.set(10); bits.reset(5); bits.flip();
    std::cout << "After mods: " << bits << "\n\n";

    // === C++20 Bit Utilities ===
    // Modern, compiler-optimized bit manipulation functions:
    // - popcount: Count set bits (population count)
    // - countl_zero/countr_zero: Count leading/trailing zeros
    // - has_single_bit: Check if exactly one bit is set (power of 2)
    // - rotl/rotr: Bit rotation (circular shift)
    // - byteswap: Change endianness
    uint32_t num = 42;
    
    std::cout << "C++20 utilities:\n";
    std::cout << "popcount(42): " << std::popcount(num) << "\n";
    std::cout << "leading zeros: " << std::countl_zero(num) << "\n";
    std::cout << "trailing zeros: " << std::countr_zero(num) << "\n";
    std::cout << "is power of 2: " << (std::has_single_bit(num) ? "yes" : "no") << "\n";
    std::cout << "rotate left 2: " << std::rotl(num, 2) << "\n";
    std::cout << "rotate right 2: " << std::rotr(num, 2) << "\n";
    
    uint16_t val16 = 0x1234;
    std::cout << "byteswap 0x1234: 0x" << std::hex << std::byteswap(val16) << std::dec << "\n\n";

    // === Endianness ===
    // Byte order in memory: little-endian (LSB first) vs big-endian (MSB first)
    // Important for network programming and file formats.
    std::cout << "Native endianness: "
              << (std::endian::native == std::endian::little ? "little" : "big") << "\n";

    return 0;
}