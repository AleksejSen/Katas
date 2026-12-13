#include "kata_test.hpp"
#include "task.hpp"

using VI = std::vector<int>;
using VS = std::vector<std::string>;

TEST("1 even_squares") {
    CHECK_EQ(even_squares({1, 2, 3, 4, 6}), (VI{4, 16, 36}));
    CHECK(even_squares({1, 3}).empty());
}
TEST("2 first_odds") {
    CHECK_EQ(first_odds({2, 3, 5, 6, 7}, 2), (VI{3, 5}));
    CHECK_EQ(first_odds({1, 2}, 5), (VI{1}));
}
TEST("3 squares_below") {
    CHECK_EQ(squares_below(20), (VI{1, 4, 9, 16}));
    CHECK_EQ(squares_below(17), (VI{1, 4, 9, 16}));
    CHECK(squares_below(1).empty());
}
TEST("4 chunk_sums") {
    CHECK_EQ(chunk_sums({1, 2, 3, 4, 5}, 2), (VI{3, 7, 5}));
    CHECK_EQ(chunk_sums({1, 2, 3}, 3), (VI{6}));
    CHECK(chunk_sums({}, 2).empty());
}
TEST("5 pairwise_sums") {
    CHECK_EQ(pairwise_sums({1, 2, 3}, {10, 20}), (VI{11, 22}));
    CHECK(pairwise_sums({}, {1}).empty());
}
TEST("6 numbered") {
    CHECK_EQ(numbered({"tea", "milk"}), (VS{"1. tea", "2. milk"}));
    CHECK(numbered({}).empty());
}
TEST("7 join") {
    CHECK_EQ(join({"a", "b", "c"}, ", "), std::string("a, b, c"));
    CHECK_EQ(join({"x"}, "-"), std::string("x"));
    CHECK_EQ(join({}, "-"), std::string(""));
}
TEST("8 split_csv") {
    CHECK_EQ(split_csv("a,,b"), (VS{"a", "", "b"}));
    CHECK_EQ(split_csv("one"), (VS{"one"}));
    CHECK_EQ(split_csv("x,y,"), (VS{"x", "y", ""}));
}
TEST("9 moving_average") {
    CHECK_EQ(moving_average({1, 2, 3, 4}, 2), (std::vector<double>{1.5, 2.5, 3.5}));
    CHECK_EQ(moving_average({3, 6, 9}, 3), (std::vector<double>{6.0}));
    CHECK(moving_average({1}, 2).empty());
}
TEST("10 count_increases") {
    CHECK_EQ(count_increases({1, 3, 2, 4, 5}), 3L);
    CHECK_EQ(count_increases({5}), 0L);
    CHECK_EQ(count_increases({}), 0L);
}
TEST("11 every_nth") {
    CHECK_EQ(every_nth({1, 2, 3, 4, 5}, 2), (VI{1, 3, 5}));
    CHECK_EQ(every_nth({1, 2, 3, 4, 5}, 3), (VI{1, 4}));
}
TEST("12 last_reversed") {
    CHECK_EQ(last_reversed({1, 2, 3, 4}, 2), (VI{4, 3}));
    CHECK_EQ(last_reversed({1, 2}, 5), (VI{2, 1}));
}
TEST("13 keys_at_least") {
    std::map<std::string, int> m{{"pear", 2}, {"apple", 5}, {"fig", 9}, {"kiwi", 1}};
    CHECK_EQ(keys_at_least(m, 2), (VS{"apple", "fig", "pear"}));
    CHECK(keys_at_least(m, 10).empty());
}
TEST("14 all_pairs") {
    CHECK_EQ(all_pairs({"a", "b"}, {1, 2}), (VS{"a-1", "a-2", "b-1", "b-2"}));
    CHECK(all_pairs({"a"}, {}).empty());
}
