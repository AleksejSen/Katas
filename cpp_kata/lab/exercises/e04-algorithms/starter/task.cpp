// e04: each function works, but it uses a raw loop.
// Replace each loop with algorithms from <algorithm> or <numeric>.
// The check does not permit "for", "while" or "do" in a task.
#include "task.hpp"

// [task 1] The sum of all elements.
int sum(const std::vector<int>& v) {
    int total = 0;
    for (int x : v) total += x;
    return total;
}

// [task 2] The number of negative elements.
long count_negatives(const std::vector<int>& v) {
    long n = 0;
    for (int x : v)
        if (x < 0) ++n;
    return n;
}

// [task 3] True if all elements are > 0 (also true for an empty vector).
bool all_positive(const std::vector<int>& v) {
    for (int x : v)
        if (x <= 0) return false;
    return true;
}

// [task 4] True if x is in v.
bool contains(const std::vector<int>& v, int x) {
    for (int y : v)
        if (y == x) return true;
    return false;
}

// [task 5] The square of each element.
std::vector<int> squares(const std::vector<int>& v) {
    std::vector<int> out;
    for (int x : v) out.push_back(x * x);
    return out;
}

// [task 6] The first word with at least min_len characters.
std::optional<std::string> first_long_word(const std::vector<std::string>& words,
                                           std::size_t min_len) {
    for (const auto& w : words)
        if (w.size() >= min_len) return w;
    return std::nullopt;
}

// [task 7] Sort by age, youngest first. The same age: by name.
void sort_people(std::vector<Person>& people) {
    for (std::size_t i = 0; i < people.size(); ++i)
        for (std::size_t j = i + 1; j < people.size(); ++j) {
            auto& a = people[i];
            auto& b = people[j];
            if (b.age < a.age || (b.age == a.age && b.name < a.name)) std::swap(a, b);
        }
}

// [task 8] The oldest person (the first one, if there are more). Not empty.
Person oldest(const std::vector<Person>& people) {
    std::size_t best = 0;
    for (std::size_t i = 1; i < people.size(); ++i)
        if (people[i].age > people[best].age) best = i;
    return people[best];
}

// [task 9] The values sorted, without duplicates.
std::vector<int> unique_sorted(std::vector<int> v) {
    std::vector<int> out;
    for (int x : v) {
        bool seen = false;
        for (int y : out)
            if (y == x) seen = true;
        if (!seen) out.push_back(x);
    }
    for (std::size_t i = 0; i < out.size(); ++i)
        for (std::size_t j = i + 1; j < out.size(); ++j)
            if (out[j] < out[i]) std::swap(out[i], out[j]);
    return out;
}

// [task 10] Put the even numbers before the odd numbers. Keep the order in
// each group: {1, 2, 3, 4} -> {2, 4, 1, 3}.
void evens_first(std::vector<int>& v) {
    std::vector<int> even, odd;
    for (int x : v) (x % 2 == 0 ? even : odd).push_back(x);
    v = even;
    for (int x : odd) v.push_back(x);
}

// [task 11] count consecutive numbers that start at first: (5, 3) -> {5, 6, 7}.
std::vector<int> range_vec(int first, int count) {
    std::vector<int> out;
    for (int i = 0; i < count; ++i) out.push_back(first + i);
    return out;
}

// [task 12] The difference of each element to the element before it:
// {1, 4, 9, 16} -> {3, 5, 7}. Fewer than 2 elements: empty.
std::vector<int> diffs(const std::vector<int>& v) {
    std::vector<int> out;
    for (std::size_t i = 1; i < v.size(); ++i) out.push_back(v[i] - v[i - 1]);
    return out;
}

// [task 13] The dot product: a[0]*b[0] + a[1]*b[1] + ... Same size.
long dot(const std::vector<int>& a, const std::vector<int>& b) {
    long total = 0;
    for (std::size_t i = 0; i < a.size(); ++i) total += static_cast<long>(a[i]) * b[i];
    return total;
}

// [task 14] The 3 largest values, largest first (fewer if v is smaller).
std::vector<int> top3(std::vector<int> v) {
    std::vector<int> out;
    while (out.size() < 3 && !v.empty()) {
        std::size_t best = 0;
        for (std::size_t i = 1; i < v.size(); ++i)
            if (v[i] > v[best]) best = i;
        out.push_back(v[best]);
        v.erase(v.begin() + static_cast<long>(best));
    }
    return out;
}

// [task 15] Move the first k elements to the end: {1,2,3,4,5}, 2 -> {3,4,5,1,2}.
// k <= size.
void rotate_left(std::vector<int>& v, std::size_t k) {
    std::vector<int> out;
    for (std::size_t i = k; i < v.size(); ++i) out.push_back(v[i]);
    for (std::size_t i = 0; i < k; ++i) out.push_back(v[i]);
    v = out;
}

// [task 16] Merge two sorted vectors into one sorted vector.
std::vector<int> merge_sorted(const std::vector<int>& a, const std::vector<int>& b) {
    std::vector<int> out;
    std::size_t i = 0, j = 0;
    while (i < a.size() && j < b.size()) out.push_back(a[i] <= b[j] ? a[i++] : b[j++]);
    while (i < a.size()) out.push_back(a[i++]);
    while (j < b.size()) out.push_back(b[j++]);
    return out;
}

// [task 17] The index of the first element >= x in a sorted vector
// (sorted.size() if there is none). It must be O(log n).
std::size_t insert_position(const std::vector<int>& sorted, int x) {
    std::size_t i = 0;
    while (i < sorted.size() && sorted[i] < x) ++i;
    return i;
}

// [task 18] True if b has the same letters as a, in any order.
bool is_anagram(std::string a, std::string b) {
    if (a.size() != b.size()) return false;
    for (char c : a) {
        auto pos = b.find(c);
        if (pos == std::string::npos) return false;
        b.erase(pos, 1);
    }
    return true;
}
