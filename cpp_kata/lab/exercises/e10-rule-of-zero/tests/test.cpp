#include "kata_test.hpp"
#include "task.hpp"

#include <type_traits>

TEST("1 Person copies all members") {
    Person a("Ada", "ada@old.example");
    Person b("Bob", "bob@example.com");
    b = a;
    CHECK_EQ(b.name(), std::string("Ada"));
    CHECK_EQ(b.email(), std::string("ada@old.example"));
    a.set_email("ada@new.example");
    Person c(a);
    CHECK_EQ(c.email(), std::string("ada@new.example"));
}
TEST("1 Person moves") {
    CHECK(std::is_nothrow_move_constructible_v<Person>);
    CHECK(std::is_nothrow_move_assignable_v<Person>);
    Person a("Ada", "ada@example.com");
    kata::Counted::reset();
    Person b(std::move(a));
    a = std::move(b);
    CHECK_EQ(kata::Counted::copies, 0);
    CHECK_EQ(kata::Counted::moves, 2);
    CHECK_EQ(a.name(), std::string("Ada"));
}
TEST("2 Image copy is deep") {
    Image a(3, 2);
    a.set(2, 1, 7);
    Image b(a);
    CHECK_EQ(b.at(2, 1), 7);
    CHECK(b.data() != a.data());
    b.set(0, 0, 1);
    CHECK_EQ(a.at(0, 0), 0);
    Image c(1, 1);
    c = a;
    CHECK_EQ(c.width(), 3);
    CHECK_EQ(c.at(2, 1), 7);
}
TEST("2 Image moves") {
    CHECK(std::is_nothrow_move_constructible_v<Image>);
    CHECK(std::is_nothrow_move_assignable_v<Image>);
    Image a(100, 100);
    a.set(5, 5, 9);
    const int* p = a.data();
    Image b(std::move(a));
    CHECK(b.data() == p);   // no copy of the pixels
    Image c(1, 1);
    c = std::move(b);
    CHECK(c.data() == p);
    CHECK_EQ(c.at(5, 5), 9);
}
TEST("3 Shape has a virtual destructor") {
    CHECK(std::has_virtual_destructor_v<Shape>);
    CHECK(std::is_abstract_v<Shape>);
    std::unique_ptr<Shape> s = std::make_unique<Circle>(1.0);
    CHECK_EQ(s->name(), std::string("circle"));
}
TEST("3 Circle moves") {
    CHECK(std::is_nothrow_move_constructible_v<Circle>);
    Circle a(2.0);
    kata::Counted::reset();
    Circle b(std::move(a));
    Circle c(1.0);
    c = std::move(b);
    CHECK_EQ(kata::Counted::copies, 0);
    CHECK_EQ(kata::Counted::moves, 2);
    CHECK_EQ(c.name(), std::string("circle"));
}
TEST("3 Circle copies") {
    Circle a(2.0);
    kata::Counted::reset();
    Circle b(a);
    b = a;
    CHECK_EQ(kata::Counted::copies, 2);
    CHECK_EQ(b.area(), a.area());
}
TEST("4 Token cannot be copied or moved") {
    CHECK(!std::is_copy_constructible_v<Token>);
    CHECK(!std::is_copy_assignable_v<Token>);
    CHECK(!std::is_move_constructible_v<Token>);
    CHECK(!std::is_move_assignable_v<Token>);
    const Token t(5);
    CHECK_EQ(t.id(), 5);
}
TEST("5 Socket is move-only") {
    CHECK(!std::is_copy_constructible_v<Socket>);
    CHECK(!std::is_copy_assignable_v<Socket>);
    CHECK(std::is_nothrow_move_constructible_v<Socket>);
    CHECK(std::is_nothrow_move_assignable_v<Socket>);
}
TEST("5 Socket closes each connection one time") {
    CHECK_EQ(live_conns(), 0);
    {
        Socket a(80);
        Socket b(std::move(a));
        CHECK(!a.is_open());
        CHECK_EQ(b.port(), 80);
        Socket c(443);
        c = std::move(b);   // closes port 443
        CHECK_EQ(live_conns(), 1);
        std::vector<Socket> all;
        for (int i = 0; i < 10; ++i) all.emplace_back(1000 + i);   // the vector grows
        CHECK_EQ(live_conns(), 11);
        CHECK_EQ(all[9].port(), 1009);
    }
    CHECK_EQ(live_conns(), 0);
}
