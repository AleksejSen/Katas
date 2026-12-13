#include "kata_test.hpp"
#include "task.hpp"

using VS = std::vector<std::string>;

TEST("1 make_adder") {
    auto add5 = make_adder(5);
    CHECK_EQ(add5(2), 7);
    CHECK_EQ(make_adder(-3)(3), 0);
}
TEST("2 make_counter") {
    auto a = make_counter();
    auto b = make_counter();
    CHECK_EQ(a(), 1);
    CHECK_EQ(a(), 2);
    CHECK_EQ(a(), 3);
    CHECK_EQ(b(), 1);
}
TEST("3 sort_by_length") {
    VS w{"pear", "fig", "apple", "kiwi", "ab"};
    sort_by_length(w);
    CHECK_EQ(w, (VS{"ab", "fig", "kiwi", "pear", "apple"}));
}
TEST("4 count_in_range") {
    CHECK_EQ(count_in_range({1, 5, 10, 11, -2, 7}, 5, 10), 3L);
    CHECK_EQ(count_in_range({}, 0, 1), 0L);
}
TEST("5 compose") {
    auto inc = [](int x) { return x + 1; };
    auto dbl = [](int x) { return x * 2; };
    CHECK_EQ(compose(inc, dbl)(5), 11);
    CHECK_EQ(compose(dbl, inc)(5), 12);
}
TEST("6 twice") {
    CHECK_EQ(twice(4), 8);
    CHECK_EQ(twice(1.5), 3.0);
    CHECK_EQ(twice(std::string("ab")), std::string("abab"));
}
TEST("7 default_port") {
    CHECK_EQ(default_port("http"), 80);
    CHECK_EQ(default_port("https"), 443);
    CHECK_EQ(default_port("ssh"), 22);
    bool invalid = false;
    try { default_port("gopher"); } catch (const std::invalid_argument&) { invalid = true; }
    CHECK(invalid);
}
TEST("8 make_ops") {
    auto ops = make_ops();
    CHECK_EQ(ops.size(), 4u);
    CHECK_EQ(ops.at("+")(2, 3), 5);
    CHECK_EQ(ops.at("-")(2, 3), -1);
    CHECK_EQ(ops.at("*")(4, 3), 12);
    CHECK_EQ(ops.at("max")(4, 9), 9);
}
TEST("9 make_greeter") {
    auto g = make_greeter(std::make_unique<std::string>("Ada"));
    CHECK_EQ(g(), std::string("Hello, Ada!"));
    CHECK_EQ(g(), std::string("Hello, Ada!"));
}
TEST("10 Button") {
    Button b;
    auto h = b.click_handler();
    h();
    h();
    CHECK_EQ(b.clicks, 2);
}
TEST("11 make_label") {
    auto f = make_label("a text that is longer than the small string buffer");
    CHECK_EQ(f(), std::string("[a text that is longer than the small string buffer]"));
}
TEST("12 fib") {
    CHECK_EQ(fib(0), 0L);
    CHECK_EQ(fib(1), 1L);
    CHECK_EQ(fib(10), 55L);
    CHECK_EQ(fib(20), 6765L);
}
TEST("13 running_total") {
    CHECK_EQ(running_total({1, 2, 3}), (std::vector<int>{1, 3, 6}));
    CHECK_EQ(running_total({5, -5, 2}), (std::vector<int>{5, 0, 2}));
    CHECK(running_total({}).empty());
}
TEST("14 last_or") {
    CHECK_EQ(last_or(std::vector<int>{1, 2, 3}, 0), 3);
    CHECK_EQ(last_or(std::vector<int>{}, -1), -1);
    CHECK_EQ(last_or(VS{"a", "b"}, std::string("none")), std::string("b"));
}
