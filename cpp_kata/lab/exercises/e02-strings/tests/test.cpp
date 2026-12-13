#include "kata_test.hpp"
#include "task.hpp"

using namespace std::literals;
using SV = std::vector<std::string_view>;
using VS = std::vector<std::string>;

TEST("1 split keeps empty fields") {
    CHECK_EQ(split("a,b,c", ','), (SV{"a", "b", "c"}));
    CHECK_EQ(split("a,,b,", ','), (SV{"a", "", "b", ""}));
    CHECK_EQ(split("", ','), (SV{""}));
    CHECK_EQ(split("no-sep", ','), (SV{"no-sep"}));
}

TEST("1 split returns views into the input") {
    std::string s = "key=value";
    auto parts = split(s, '=');
    CHECK(parts.size() == 2);
    CHECK(parts[1].data() == s.data() + 4);
}

TEST("2 trim") {
    CHECK_EQ(trim("  hello world \t\r\n"), "hello world"sv);
    CHECK_EQ(trim("x"), "x"sv);
    CHECK_EQ(trim("   "), ""sv);
    CHECK_EQ(trim(""), ""sv);
    std::string s = "  ab  ";
    CHECK(trim(s).data() == s.data() + 2);
}

TEST("3 join") {
    CHECK_EQ(join({"a", "b", "c"}, ", "), "a, b, c"s);
    CHECK_EQ(join({"one"}, "-"), "one"s);
    CHECK_EQ(join({}, "-"), ""s);
    CHECK_EQ(join({"", ""}, "+"), "+"s);
}

TEST("4 to_upper") {
    CHECK_EQ(to_upper("Hello, World 42!"), "HELLO, WORLD 42!"s);
    CHECK_EQ(to_upper(""), ""s);
}

TEST("5 is_palindrome") {
    CHECK(is_palindrome("A man, a plan, a canal: Panama"));
    CHECK(is_palindrome("No 'x' in Nixon"));
    CHECK(is_palindrome(""));
    CHECK(is_palindrome("12321"));
    CHECK(!is_palindrome("hello"));
    CHECK(!is_palindrome("ab"));
}

TEST("6 replace_all") {
    CHECK_EQ(replace_all("a-b-c", "-", "+"), "a+b+c"s);
    CHECK_EQ(replace_all("aaa", "a", "aa"), "aaaaaa"s);
    CHECK_EQ(replace_all("hello world", "o", ""), "hell wrld"s);
    CHECK_EQ(replace_all("abcabc", "bc", "X"), "aXaX"s);
    CHECK_EQ(replace_all("nothing", "zz", "y"), "nothing"s);
}

TEST("7 parse_int accepts numbers") {
    CHECK(parse_int("12") == 12);
    CHECK(parse_int("-5") == -5);
    CHECK(parse_int("0") == 0);
    CHECK(parse_int("2147483647") == 2147483647);
}

TEST("7 parse_int rejects bad input") {
    CHECK(!parse_int("12a"));
    CHECK(!parse_int(" 12"));
    CHECK(!parse_int(""));
    CHECK(!parse_int("abc"));
    CHECK(!parse_int("99999999999"));
    CHECK(!parse_int("1.5"));
}

TEST("8 parse_config") {
    auto cfg = parse_config(
        "# server config\n"
        "host = example.com\n"
        "\n"
        "  port=8080  \n"
        "   # indented comment\n"
        "name =  My Server \n");
    CHECK_EQ(cfg.size(), 3u);
    CHECK_EQ(cfg["host"], "example.com"s);
    CHECK_EQ(cfg["port"], "8080"s);
    CHECK_EQ(cfg["name"], "My Server"s);
}

TEST("8 parse_config: a value can contain '='") {
    auto cfg = parse_config("url = http://x/?a=1\n");
    CHECK_EQ(cfg["url"], "http://x/?a=1"s);
}

TEST("9 format_row") {
    CHECK_EQ(format_row("tea", 3, 4.5), "tea       |    3|    4.50"s);
    CHECK_EQ(format_row("coffee", 120, 12.345), "coffee    |  120|   12.35"s);
}

TEST("10 words") {
    CHECK_EQ(words("  the quick\tbrown\n\nfox "), (VS{"the", "quick", "brown", "fox"}));
    CHECK_EQ(words("   "), VS{});
}

TEST("11 reverse_words") {
    CHECK_EQ(reverse_words("  the quick   fox "), "fox quick the"s);
    CHECK_EQ(reverse_words("one"), "one"s);
    CHECK_EQ(reverse_words(""), ""s);
}

TEST("12 caesar") {
    CHECK_EQ(caesar("Hello, World!", 3), "Khoor, Zruog!"s);
    CHECK_EQ(caesar("xyz XYZ", 3), "abc ABC"s);
    CHECK_EQ(caesar("abc", -1), "zab"s);
    CHECK_EQ(caesar("abc", 27), "bcd"s);
    CHECK_EQ(caesar(caesar("Round trip 123", 11), -11), "Round trip 123"s);
}

TEST("13 file_stem") {
    CHECK_EQ(file_stem("src/lib/a.tar.gz"), "a.tar"sv);
    CHECK_EQ(file_stem("README"), "README"sv);
    CHECK_EQ(file_stem("dir/.bashrc"), ".bashrc"sv);
    CHECK_EQ(file_stem("/home/me/notes.txt"), "notes"sv);
    CHECK_EQ(file_stem("a.b/c"), "c"sv);
}

TEST("14 to_hex") {
    CHECK_EQ(to_hex("AZ\n"), "415a0a"s);
    CHECK_EQ(to_hex(""), ""s);
    CHECK_EQ(to_hex("\xff\x00"sv), "ff00"s);
}
