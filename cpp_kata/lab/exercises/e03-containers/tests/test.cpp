#include "kata_test.hpp"
#include "task.hpp"

#include <chrono>

using namespace std::literals;
using VS = std::vector<std::string>;
using VI = std::vector<int>;

TEST("1 word_freq") {
    auto f = word_freq("the cat and the hat and the bat");
    CHECK_EQ(f.size(), 5u);
    CHECK_EQ(f["the"], 3);
    CHECK_EQ(f["and"], 2);
    CHECK_EQ(f["bat"], 1);
    CHECK(word_freq("   ").empty());
}

TEST("2 top_n") {
    std::map<std::string, int> f{{"a", 1}, {"b", 5}, {"c", 3}, {"d", 5}, {"e", 3}};
    using R = std::vector<std::pair<std::string, int>>;
    CHECK(top_n(f, 3) == (R{{"b", 5}, {"d", 5}, {"c", 3}}));
    CHECK(top_n(f, 10).size() == 5);
    CHECK(top_n(f, 0).empty());
}

TEST("3 erase_evens") {
    VI v{2, 4, 1, 6, 6, 3, 8, 5};
    erase_evens(v);
    CHECK_EQ(v, (VI{1, 3, 5}));
    VI w{1, 3};
    erase_evens(w);
    CHECK_EQ(w, (VI{1, 3}));
}

TEST("3 erase_evens: an even number at the end") {
    VI v{1, 2, 3, 4};
    erase_evens(v);
    CHECK_EQ(v, (VI{1, 3}));
}

TEST("4 first_repeat") {
    CHECK(first_repeat({3, 1, 4, 1, 3}) == 1);
    CHECK(first_repeat({5, 6, 7, 6, 5}) == 6);
    CHECK(!first_repeat({1, 2, 3}));
    CHECK(!first_repeat({}));
}

TEST("4 first_repeat is fast for 200000 values") {
    VI v(200000);
    for (int i = 0; i < 200000; ++i) v[i] = i;
    v.back() = 199998;
    auto t0 = std::chrono::steady_clock::now();
    CHECK(first_repeat(v) == 199998);
    CHECK(std::chrono::steady_clock::now() - t0 < 1s);
}

TEST("5 group_by_length") {
    auto g = group_by_length({"bb", "a", "cc", "ddd", "e", "aa"});
    CHECK_EQ(g.size(), 3u);
    CHECK_EQ(g[1], (VS{"a", "e"}));
    CHECK_EQ(g[2], (VS{"bb", "cc", "aa"}));
    CHECK_EQ(g[3], (VS{"ddd"}));
}

TEST("6 moving_average") {
    CHECK_EQ(moving_average({1, 2, 3, 4}, 2), (std::vector<double>{1.5, 2.5, 3.5}));
    CHECK_EQ(moving_average({5, 1, 3}, 3), (std::vector<double>{3.0}));
    CHECK_EQ(moving_average({5, 1, 3}, 1), (std::vector<double>{5, 1, 3}));
    CHECK(moving_average({1, 2}, 3).empty());
}

TEST("7 k_smallest") {
    CHECK_EQ(k_smallest({9, 4, 7, 1, 8, 2}, 3), (VI{1, 2, 4}));
    CHECK_EQ(k_smallest({5, 5, 1}, 2), (VI{1, 5}));
    CHECK_EQ(k_smallest({3, 1}, 5), (VI{1, 3}));
    CHECK(k_smallest({3, 1}, 0).empty());
}

TEST("8 has_all") {
    std::map<std::string, int> m{{"a", 1}, {"b", 0}};
    CHECK(has_all(m, {"a", "b"}));
    CHECK(!has_all(m, {"a", "x"}));
    CHECK(has_all(m, {}));
}

TEST("8 has_all does not change the map") {
    std::map<std::string, int> m{{"a", 1}};
    has_all(m, {"x", "y", "a"});
    CHECK_EQ(m.size(), 1u);
}

TEST("9 append_doubles") {
    VI v{1, 2, 3};
    append_doubles(v);
    CHECK_EQ(v, (VI{1, 2, 3, 2, 4, 6}));
    VI big(100, 1);
    append_doubles(big);
    CHECK_EQ(big.size(), 200u);
    CHECK_EQ(big.back(), 2);
}

TEST("10 count_unique") {
    CHECK_EQ(count_unique({{1, 2}, {2, 1}, {1, 2}, {0, 0}}), 3u);
}

TEST("10 PointHash spreads the points over the buckets") {
    std::unordered_set<std::size_t> hashes;
    for (int x = 0; x < 40; ++x)
        for (int y = 0; y < 40; ++y) hashes.insert(PointHash{}(Point{x, y}));
    if (hashes.size() < 1500)
        FAIL("only " + std::to_string(hashes.size()) + " different hash values for 1600 points");
    CHECK(PointHash{}(Point{1, 2}) != PointHash{}(Point{2, 1}));
}

TEST("11 letter_counts") {
    auto c = letter_counts("Hello, World! zz");
    CHECK_EQ(c[0], 0);
    CHECK_EQ(c['l' - 'a'], 3);
    CHECK_EQ(c['h' - 'a'], 1);
    CHECK_EQ(c['z' - 'a'], 2);
    CHECK_EQ(c['o' - 'a'], 2);
}

TEST("12 phones_of") {
    std::multimap<std::string, std::string> book{
        {"ann", "111"}, {"bob", "222"}, {"ann", "333"}, {"cid", "444"}, {"ann", "555"}};
    CHECK_EQ(phones_of(book, "ann"), (VS{"111", "333", "555"}));
    CHECK_EQ(phones_of(book, "bob"), (VS{"222"}));
    CHECK(phones_of(book, "zed").empty());
}

TEST("13 unique_by_length") {
    CHECK_EQ(unique_by_length({"pear", "fig", "apple", "kiwi", "fig", "date"}),
             (VS{"fig", "date", "kiwi", "pear", "apple"}));
    CHECK(unique_by_length({}).empty());
}

TEST("14 max_window_sum") {
    std::array<int, 6> a{1, -2, 3, 10, -4, 7};
    CHECK_EQ(max_window_sum(a, 2), 13);
    CHECK_EQ(max_window_sum(a, 6), 15);
    VI v{-5, -1, -3};
    CHECK_EQ(max_window_sum(v, 1), -1);
    int c[] = {4, 4, 4};
    CHECK_EQ(max_window_sum(c, 3), 12);
}
