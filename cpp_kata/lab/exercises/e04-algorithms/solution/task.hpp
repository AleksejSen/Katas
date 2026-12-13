// e04: algorithms. Do not change the signatures.
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <vector>

struct Person {
    std::string name;
    int age;
    bool operator==(const Person&) const = default;
};

int sum(const std::vector<int>& v);                                        // 1
long count_negatives(const std::vector<int>& v);                           // 2
bool all_positive(const std::vector<int>& v);                              // 3
bool contains(const std::vector<int>& v, int x);                           // 4
std::vector<int> squares(const std::vector<int>& v);                       // 5
std::optional<std::string> first_long_word(const std::vector<std::string>& words,
                                           std::size_t min_len);           // 6
void sort_people(std::vector<Person>& people);                             // 7
Person oldest(const std::vector<Person>& people);                          // 8
std::vector<int> unique_sorted(std::vector<int> v);                        // 9
void evens_first(std::vector<int>& v);                                     // 10
std::vector<int> range_vec(int first, int count);                          // 11
std::vector<int> diffs(const std::vector<int>& v);                         // 12
long dot(const std::vector<int>& a, const std::vector<int>& b);            // 13
std::vector<int> top3(std::vector<int> v);                                 // 14
void rotate_left(std::vector<int>& v, std::size_t k);                      // 15
std::vector<int> merge_sorted(const std::vector<int>& a, const std::vector<int>& b);  // 16
std::size_t insert_position(const std::vector<int>& sorted, int x);        // 17
bool is_anagram(std::string a, std::string b);                             // 18
