#include "kata_test.hpp"
#include "task.hpp"

#include <type_traits>

TEST("1 Celsius") {
    CHECK((std::is_constructible_v<Celsius, double>));
    CHECK((!std::is_convertible_v<double, Celsius>));   // explicit
    const Celsius c(21.5);
    CHECK_EQ(c.value(), 21.5);
    CHECK_EQ(Celsius(-273.15).value(), -273.15);
    CHECK_THROWS(Celsius(-300.0));
    bool right_type = false;
    try { Celsius bad(-274.0); } catch (const std::invalid_argument&) { right_type = true; }
    CHECK(right_type);
}
TEST("2 Celsius::from_fahrenheit") {
    CHECK_EQ(Celsius::from_fahrenheit(212.0).value(), 100.0);
    CHECK_EQ(Celsius::from_fahrenheit(32.0).value(), 0.0);
    CHECK_EQ(Celsius::from_fahrenheit(-40.0).value(), -40.0);
    CHECK_THROWS(Celsius::from_fahrenheit(-500.0));
}
TEST("3 Range") {
    const Range r(1.0, 5.0);
    CHECK(r.contains(1.0));
    CHECK(r.contains(3.0));
    CHECK(r.contains(5.0));
    CHECK(!r.contains(5.5));
    CHECK(!r.contains(0.5));
    CHECK_EQ(r.width(), 4.0);
    CHECK_THROWS(Range(2.0, 1.0));
}
TEST("3 Range(hi) delegates") {
    const Range r(10.0);
    CHECK_EQ(r.width(), 10.0);
    CHECK(r.contains(0.0));
    CHECK(!r.contains(-0.1));
    CHECK_THROWS(Range(-1.0));   // [0, -1] is not a range
    CHECK((!std::is_convertible_v<double, Range>));   // explicit
}
TEST("4 Sensor") {
    const Sensor s("roof", Range(-30.0, 50.0));
    CHECK_EQ(s.name(), std::string("roof"));
    CHECK((std::is_same_v<decltype(s.name()), const std::string&>));
    CHECK(s.accepts(Celsius(20.0)));
    CHECK(s.accepts(Celsius(-30.0)));
    CHECK(!s.accepts(Celsius(60.0)));
}
TEST("5 Sensor ids and live()") {
    CHECK_EQ(Sensor::live(), 0);
    {
        Sensor a("a", Range(1.0));
        const Sensor b("b", Range(1.0));
        CHECK_EQ(a.id(), 1);
        CHECK_EQ(b.id(), 2);
        CHECK_EQ(Sensor::live(), 2);
    }
    CHECK_EQ(Sensor::live(), 0);
    Sensor c("c", Range(1.0));
    CHECK_EQ(c.id(), 3);   // an id is never used again
    CHECK_EQ(Sensor::live(), 1);
}
TEST("6 Stats caches the mean") {
    Stats s;
    const Stats& view = s;   // only const functions on view
    CHECK_EQ(view.mean(), 0.0);
    s.add(2.0);
    s.add(4.0);
    CHECK_EQ(view.mean(), 3.0);
    CHECK_EQ(view.mean(), 3.0);
    CHECK_EQ(view.mean(), 3.0);
    CHECK_EQ(view.recomputes(), 2);   // one for {}, one for {2, 4}
    s.add(9.0);
    CHECK_EQ(view.mean(), 5.0);
    CHECK_EQ(view.recomputes(), 3);
}
TEST("7 Settings") {
    const Settings d;
    CHECK_EQ(d.interval(), 60);
    CHECK_EQ(d.unit(), std::string("C"));
    CHECK(d.enabled());
    const Settings s(5);
    CHECK_EQ(s.interval(), 5);
    CHECK_EQ(s.unit(), std::string("C"));
    CHECK(s.enabled());
    CHECK((!std::is_convertible_v<int, Settings>));
}
