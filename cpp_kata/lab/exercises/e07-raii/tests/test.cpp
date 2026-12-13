#include "kata_test.hpp"
#include "task.hpp"

#include <fstream>
#include <sstream>

static std::string slurp(const std::string& path) {
    std::ifstream in(path);
    std::stringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

TEST("1 FileHandle opens and closes") {
    {
        FileHandle f("e07_a.txt", "w");
        CHECK(f.get() != nullptr);
        std::fputs("data", f.get());
    }   // the destructor closes the file: the data is on the disk now
    CHECK_EQ(slurp("e07_a.txt"), std::string("data"));
    std::remove("e07_a.txt");
}
TEST("1 FileHandle throws if open fails") {
    bool thrown = false;
    try { FileHandle f("no/such/dir/x.txt", "r"); } catch (const std::runtime_error&) { thrown = true; }
    CHECK(thrown);
}
TEST("2 FileHandle is move-only") {
    CHECK(!std::is_copy_constructible_v<FileHandle>);
    CHECK(!std::is_copy_assignable_v<FileHandle>);
    CHECK(std::is_nothrow_move_constructible_v<FileHandle>);
    CHECK(std::is_nothrow_move_assignable_v<FileHandle>);
}
TEST("2 FileHandle move") {
    {
        FileHandle a("e07_b.txt", "w");
        FileHandle b(std::move(a));
        CHECK(!a);
        CHECK(b);
        std::fputs("one", b.get());
        FileHandle c("e07_c.txt", "w");
        c = std::move(b);   // closes e07_c.txt, takes e07_b.txt
        CHECK(!b);
        std::fputs("two", c.get());
        FileHandle& same = c;
        c = std::move(same);   // self-move: nothing breaks
    }   // a double fclose here is a heap error under ASan
    CHECK_EQ(slurp("e07_b.txt"), std::string("onetwo"));
    std::remove("e07_b.txt");
    std::remove("e07_c.txt");
}
TEST("3 write and read_file") {
    {
        FileHandle f("e07_d.txt", "w");
        f.write("hello ");
        f.write(std::string(600, 'x'));
    }
    CHECK_EQ(read_file("e07_d.txt"), "hello " + std::string(600, 'x'));
    CHECK_THROWS(read_file("e07_missing.txt"));
    std::remove("e07_d.txt");
}
TEST("4 ScopeGuard") {
    int calls = 0;
    {
        ScopeGuard g([&] { ++calls; });
        CHECK_EQ(calls, 0);
    }
    CHECK_EQ(calls, 1);
    {
        ScopeGuard g([&] { ++calls; });
        g.dismiss();
    }
    CHECK_EQ(calls, 1);
    try {
        ScopeGuard g([&] { ++calls; });
        throw std::runtime_error("x");
    } catch (...) {}
    CHECK_EQ(calls, 2);
    {
        ScopeGuard g1([&] { ++calls; });
        ScopeGuard g2(std::move(g1));
    }
    CHECK_EQ(calls, 3);
}
TEST("5 ResourcePtr") {
    CHECK_EQ(live_resources(), 0);
    {
        ResourcePtr r = make_resource(7);
        CHECK_EQ(r->id, 7);
        CHECK_EQ(live_resources(), 1);
        ResourcePtr r2 = std::move(r);
        CHECK_EQ(live_resources(), 1);
    }
    CHECK_EQ(live_resources(), 0);
    CHECK_THROWS(make_resource(-1));
    CHECK_EQ(live_resources(), 0);
}
TEST("6 acquire_all") {
    {
        auto all = acquire_all({1, 2, 3});
        CHECK_EQ(all.size(), 3u);
        CHECK_EQ(all[2]->id, 3);
        CHECK_EQ(live_resources(), 3);
    }
    CHECK_EQ(live_resources(), 0);
    CHECK_THROWS(acquire_all({1, 2, -1, 4}));
    CHECK_EQ(live_resources(), 0);
}
TEST("7 Transaction") {
    std::vector<int> data{1};
    {
        Transaction tx(data);
        tx.push(2);
        tx.push(3);
        CHECK_EQ(data.size(), 3u);
    }   // no commit: roll back
    CHECK_EQ(data, (std::vector<int>{1}));
    {
        Transaction tx(data);
        tx.push(4);
        tx.commit();
    }
    CHECK_EQ(data, (std::vector<int>{1, 4}));
}
TEST("8 add_all") {
    std::vector<int> data{9};
    add_all(data, {1, 2});
    CHECK_EQ(data, (std::vector<int>{9, 1, 2}));
    bool thrown = false;
    try { add_all(data, {5, 6, -1, 7}); } catch (const std::invalid_argument&) { thrown = true; }
    CHECK(thrown);
    CHECK_EQ(data, (std::vector<int>{9, 1, 2}));
}
