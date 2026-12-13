#include "kata_test.hpp"
#include "task.hpp"

using kata::Counted;

TEST("1 word_count counts the words") {
    Doc d{"  the quick  brown fox "};
    CHECK_EQ(word_count(d), 4u);
    CHECK_EQ(word_count(Doc{""}), 0u);
}

TEST("1 word_count does not copy the Doc") {
    Doc d{"one two three"};
    Counted::reset();
    word_count(d);
    CHECK_EQ(Counted::copies, 0);
}

TEST("2 append_line changes the caller's Doc") {
    Doc d{"a\n"};
    append_line(d, "b");
    append_line(d, "c");
    CHECK_EQ(d.text, std::string("a\nb\nc\n"));
}

TEST("3 swap_ints swaps the caller's variables") {
    int a = 1, b = 2;
    swap_ints(a, b);
    CHECK_EQ(a, 2);
    CHECK_EQ(b, 1);
}

TEST("4 total_chars does not copy a Doc") {
    std::vector<Doc> docs{Doc{"abc"}, Doc{"de"}, Doc{""}};
    Counted::reset();
    CHECK_EQ(total_chars(docs), 5u);
    CHECK_EQ(Counted::copies, 0);
}

TEST("5 Library::add does not copy a temporary") {
    Library lib;
    Counted::reset();
    lib.add(Doc{"x"});
    lib.add(Doc{"y"});
    CHECK_EQ(lib.size(), 2u);
    CHECK_EQ(Counted::copies, 0);
}

TEST("5 Library::add copies a named Doc one time only") {
    Library lib;
    Doc d{"keep me"};
    Counted::reset();
    lib.add(d);
    CHECK_EQ(Counted::copies, 1);
    CHECK_EQ(d.text, std::string("keep me"));
}

TEST("6 take_all gives the docs without copies and empties the library") {
    Library lib;
    lib.add(Doc{"a"});
    lib.add(Doc{"b"});
    Counted::reset();
    auto all = lib.take_all();
    CHECK_EQ(all.size(), 2u);
    CHECK_EQ(all[1].text, std::string("b"));
    CHECK_EQ(Counted::copies, 0);
    CHECK_EQ(lib.size(), 0u);
}

TEST("7 extension returns a valid view") {
    // Long strings: their characters are on the heap, so ASan sees a dangling view
    std::string p = "/home/student/projects/very_long_directory_name/report.final.txt";
    auto e = extension(p);
    CHECK_EQ(e, std::string_view("txt"));
    CHECK_EQ(extension("/a/long/path/without/a/dot/in/the/last/part/README"), std::string_view(""));
}

TEST("8 max_ref returns a reference that changes the vector") {
    // A template lambda: the compiler checks the branch only if it is used
    []<typename Vec = std::vector<int>>() {
        if constexpr (requires(Vec& v) { max_ref(v) = 0; }) {
            Vec v{4, 9, 2, 9, 1};
            max_ref(v) = -1;
            CHECK_EQ(v, (Vec{4, -1, 2, 9, 1}));
        } else {
            FAIL("max_ref returns a copy: the caller cannot change the element");
        }
    }();
}

TEST("9 Counter::value works on a const Counter") {
    []<typename C = Counter>() {
        if constexpr (requires(const C& c) { c.value(); }) {
            C c;
            c.add(5);
            c.add(7);
            const C& cr = c;
            CHECK_EQ(cr.value(), 12);
        } else {
            FAIL("cannot call value() on a const Counter");
        }
    }();
}

TEST("10 kind tells lvalue from rvalue") {
    Doc d{"x"};
    CHECK_EQ(kind(d), std::string("lvalue"));
    CHECK_EQ(kind(Doc{"y"}), std::string("rvalue"));
    CHECK_EQ(kind(std::move(d)), std::string("rvalue"));
    const Doc c{"z"};
    CHECK_EQ(kind(c), std::string("lvalue"));
}

TEST("11 find_doc returns a pointer or nullptr") {
    std::vector<Doc> docs{Doc{"red apple"}, Doc{"green pear"}, Doc{"red pear"}};
    CHECK(find_doc(docs, "pear") == &docs[1]);
    CHECK(find_doc(docs, "red") == &docs[0]);
    CHECK(find_doc(docs, "plum") == nullptr);
    CHECK(find_doc({}, "x") == nullptr);
}

TEST("12 double_all changes the caller's map") {
    std::map<std::string, int> m{{"a", 1}, {"b", 5}};
    double_all(m);
    CHECK_EQ(m["a"], 2);
    CHECK_EQ(m["b"], 10);
}

TEST("13 min_max returns both values") {
    auto [lo, hi] = min_max({5, -3, 8, 0});
    CHECK_EQ(lo, -3);
    CHECK_EQ(hi, 8);
    CHECK_EQ(min_max({7}), std::make_pair(7, 7));
}
