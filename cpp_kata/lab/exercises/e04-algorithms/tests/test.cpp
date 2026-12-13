#include "kata_test.hpp"
#include "task.hpp"

using VI = std::vector<int>;

TEST("1 sum") {
    CHECK_EQ(sum({1, 2, 3, 4}), 10);
    CHECK_EQ(sum({}), 0);
}
TEST("2 count_negatives") {
    CHECK_EQ(count_negatives({-1, 2, -3, 0}), 2L);
}
TEST("3 all_positive") {
    CHECK(all_positive({1, 2, 3}));
    CHECK(!all_positive({1, 0, 3}));
    CHECK(all_positive({}));
}
TEST("4 contains") {
    CHECK(contains({4, 5, 6}, 5));
    CHECK(!contains({4, 5, 6}, 7));
}
TEST("5 squares") {
    CHECK_EQ(squares({1, -2, 3}), (VI{1, 4, 9}));
    CHECK(squares({}).empty());
}
TEST("6 first_long_word") {
    CHECK(first_long_word({"a", "tree", "house", "garden"}, 5) == "house");
    CHECK(!first_long_word({"a", "bc"}, 3));
}
TEST("7 sort_people") {
    std::vector<Person> p{{"eve", 30}, {"bob", 25}, {"amy", 30}, {"dan", 20}};
    sort_people(p);
    CHECK((p == std::vector<Person>{{"dan", 20}, {"bob", 25}, {"amy", 30}, {"eve", 30}}));
}
TEST("8 oldest") {
    std::vector<Person> p{{"eve", 30}, {"bob", 41}, {"amy", 41}};
    CHECK(oldest(p) == (Person{"bob", 41}));
}
TEST("9 unique_sorted") {
    CHECK_EQ(unique_sorted({5, 1, 3, 1, 5, 2}), (VI{1, 2, 3, 5}));
    CHECK(unique_sorted({}).empty());
}
TEST("10 evens_first") {
    VI v{1, 2, 3, 4, 5, 6, 8};
    evens_first(v);
    CHECK_EQ(v, (VI{2, 4, 6, 8, 1, 3, 5}));
}
TEST("11 range_vec") {
    CHECK_EQ(range_vec(5, 3), (VI{5, 6, 7}));
    CHECK(range_vec(1, 0).empty());
}
TEST("12 diffs") {
    CHECK_EQ(diffs({1, 4, 9, 16}), (VI{3, 5, 7}));
    CHECK(diffs({7}).empty());
    CHECK(diffs({}).empty());
}
TEST("13 dot") {
    CHECK_EQ(dot({1, 2, 3}, {4, 5, 6}), 32L);
    CHECK_EQ(dot({100000}, {100000}), 10000000000L);
}
TEST("14 top3") {
    CHECK_EQ(top3({5, 1, 9, 3, 7}), (VI{9, 7, 5}));
    CHECK_EQ(top3({2, 8}), (VI{8, 2}));
}
TEST("15 rotate_left") {
    VI v{1, 2, 3, 4, 5};
    rotate_left(v, 2);
    CHECK_EQ(v, (VI{3, 4, 5, 1, 2}));
    rotate_left(v, 0);
    CHECK_EQ(v, (VI{3, 4, 5, 1, 2}));
}
TEST("16 merge_sorted") {
    CHECK_EQ(merge_sorted({1, 4, 6}, {2, 3, 7, 8}), (VI{1, 2, 3, 4, 6, 7, 8}));
    CHECK_EQ(merge_sorted({}, {1}), (VI{1}));
}
TEST("17 insert_position") {
    VI s{1, 3, 3, 7, 9};
    CHECK_EQ(insert_position(s, 3), 1u);
    CHECK_EQ(insert_position(s, 4), 3u);
    CHECK_EQ(insert_position(s, 0), 0u);
    CHECK_EQ(insert_position(s, 10), 5u);
}
TEST("18 is_anagram") {
    CHECK(is_anagram("listen", "silent"));
    CHECK(!is_anagram("abc", "abd"));
    CHECK(!is_anagram("aab", "abb"));
}
