#include "kata_test.hpp"
#include "task.hpp"

#include <type_traits>
#include <vector>

static Buffer make_buffer(std::size_t n, int first) {
    Buffer b(n);
    for (std::size_t i = 0; i < n; ++i) b.set(i, first + static_cast<int>(i));
    return b;
}

TEST("1 constructor and destructor") {
    Buffer::allocations = 0;
    {
        Buffer b(4);
        CHECK_EQ(b.size(), 4u);
        CHECK_EQ(b.get(0), 0);
        CHECK_EQ(b.get(3), 0);
        b.set(2, 7);
        CHECK_EQ(b.get(2), 7);
        CHECK_EQ(Buffer::allocations, 1);
    }   // no delete[] here is a leak under ASan
    Buffer empty(0);
    CHECK_EQ(empty.size(), 0u);
    CHECK(empty.data() == nullptr);
    CHECK_EQ(Buffer::allocations, 1);   // no allocation for size 0
    CHECK((!std::is_convertible_v<std::size_t, Buffer>));
}
TEST("2 copy constructor makes a deep copy") {
    Buffer a = make_buffer(3, 10);
    Buffer::allocations = 0;
    Buffer b(a);
    CHECK_EQ(Buffer::allocations, 1);
    CHECK(b.data() != a.data());
    CHECK_EQ(b.size(), 3u);
    CHECK_EQ(b.get(2), 12);
    b.set(0, 99);
    CHECK_EQ(a.get(0), 10);   // a does not change
    Buffer e0(0);
    Buffer e1(e0);
    CHECK(e1.data() == nullptr);
}
TEST("3 copy assignment") {
    Buffer a = make_buffer(3, 1);
    Buffer b = make_buffer(5, 100);
    b = a;   // the old memory of b is freed (ASan finds a leak)
    CHECK_EQ(b.size(), 3u);
    CHECK_EQ(b.get(1), 2);
    CHECK(b.data() != a.data());
    Buffer& same = b;
    b = same;   // self-assignment
    CHECK_EQ(b.size(), 3u);
    CHECK_EQ(b.get(2), 3);
}
TEST("3 copy assignment has the strong guarantee") {
    Buffer a = make_buffer(3, 1);
    Buffer b = make_buffer(2, 50);
    Buffer::fail_next_alloc = true;
    bool thrown = false;
    try { b = a; } catch (const std::bad_alloc&) { thrown = true; }
    CHECK(thrown);
    CHECK_EQ(b.size(), 2u);   // b did not change
    CHECK_EQ(b.get(0), 50);
    CHECK_EQ(b.get(1), 51);
}
TEST("3 swap") {
    Buffer a = make_buffer(1, 1);
    Buffer b = make_buffer(2, 2);
    const int* pa = a.data();
    Buffer::allocations = 0;
    swap(a, b);
    CHECK_EQ(Buffer::allocations, 0);
    CHECK_EQ(a.size(), 2u);
    CHECK(b.data() == pa);
    CHECK(noexcept(swap(a, b)));
}
TEST("4 move constructor") {
    CHECK(std::is_nothrow_move_constructible_v<Buffer>);
    Buffer a = make_buffer(3, 5);
    const int* p = a.data();
    Buffer::allocations = 0;
    Buffer b(std::move(a));
    CHECK_EQ(Buffer::allocations, 0);
    CHECK(b.data() == p);
    CHECK_EQ(b.get(2), 7);
    CHECK_EQ(a.size(), 0u);
    CHECK(a.data() == nullptr);
}
TEST("4 vector moves the elements when it grows") {
    std::vector<Buffer> v;
    v.push_back(Buffer(100));
    Buffer::allocations = 0;
    for (int i = 0; i < 20; ++i) v.push_back(Buffer(0));   // the vector grows
    CHECK_EQ(Buffer::allocations, 0);   // a copy of Buffer(100) allocates
}
TEST("5 move assignment") {
    CHECK(std::is_nothrow_move_assignable_v<Buffer>);
    Buffer a = make_buffer(3, 5);
    Buffer b = make_buffer(4, 0);   // the old memory of b is freed (ASan finds a leak)
    const int* p = a.data();
    Buffer::allocations = 0;
    b = std::move(a);
    CHECK_EQ(Buffer::allocations, 0);
    CHECK(b.data() == p);
    CHECK_EQ(b.size(), 3u);
    CHECK_EQ(a.size(), 0u);
    Buffer& same = b;
    b = std::move(same);   // self-move
    CHECK_EQ(b.size(), 3u);
    CHECK_EQ(b.get(0), 5);
}
TEST("6 Record moves its members") {
    Record r1("first", 8);
    r1.buf.set(0, 42);
    Buffer::allocations = 0;
    Record r2(std::move(r1));
    CHECK_EQ(Buffer::allocations, 0);
    CHECK_EQ(r2.name, std::string("first"));
    CHECK_EQ(r2.buf.get(0), 42);
    CHECK_EQ(r1.buf.size(), 0u);
    Record r3("third", 2);
    Buffer::allocations = 0;
    r3 = std::move(r2);
    CHECK_EQ(Buffer::allocations, 0);
    CHECK_EQ(r3.name, std::string("first"));
    CHECK_EQ(r3.buf.size(), 8u);
    CHECK_EQ(r2.buf.size(), 0u);
    CHECK(std::is_nothrow_move_constructible_v<Record>);
}
TEST("6 Record copies still work") {
    Record a("a", 2);
    Record b(a);
    CHECK_EQ(b.name, std::string("a"));
    CHECK(b.buf.data() != a.buf.data());
    Record::destroyed = 0;
    {
        Record c("c", 1);
        Record d(std::move(c));
    }
    CHECK_EQ(Record::destroyed, 2);   // a moved-from object is destroyed too
}
