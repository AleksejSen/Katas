// e01: values, references, const. Change the signatures here AND in task.cpp.
#pragma once

#include <cstddef>
#include <map>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "kata_counted.hpp"

// A document. The counter member counts each copy and each move of a Doc.
struct Doc {
    std::string text;
    kata::Counted counter{};
};

// [task 1] Count the words (separated by spaces). Do not copy the Doc.
std::size_t word_count(const Doc& d);

// [task 2] Add line + '\n' to the end of the text of the caller's Doc.
void append_line(Doc& d, std::string_view line);

// [task 3] Swap the values of the caller's two variables.
void swap_ints(int& a, int& b);

// [task 4] The sum of the text lengths. Do not copy a Doc.
std::size_t total_chars(const std::vector<Doc>& docs);

// [task 7] The text after the last '.', or "" if there is no '.'.
std::string_view extension(std::string_view path);

// [task 8] Return the largest element so that the caller can change it.
// v is not empty.
int& max_ref(std::vector<int>& v);

// [task 10] Return "lvalue" for a named Doc and "rvalue" for a temporary.
std::string kind(const Doc& d);
std::string kind(Doc&& d);

// [task 11] Return a pointer to the first Doc whose text contains word,
// or nullptr if there is no such Doc.
const Doc* find_doc(const std::vector<Doc>& docs, std::string_view word);

// [task 12] Multiply each value in the caller's map by 2.
void double_all(std::map<std::string, int>& m);

// [task 13] Return the smallest and the largest element. v is not empty.
std::pair<int, int> min_max(const std::vector<int>& v);

class Library {
public:
    // [task 5] Store d. A temporary Doc must not be copied.
    void add(Doc d) { docs_.push_back(std::move(d)); }

    // [task 6] Give all documents to the caller, without copies.
    // After the call, the library is empty.
    std::vector<Doc> take_all() { return std::exchange(docs_, {}); }

    std::size_t size() const { return docs_.size(); }

private:
    std::vector<Doc> docs_;
};

class Counter {
public:
    void add(int n) { total_ += n; }
    // [task 9] It must be possible to read the value of a const Counter.
    int value() const { return total_; }

private:
    int total_ = 0;
};
