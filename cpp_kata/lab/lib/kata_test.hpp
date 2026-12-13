// kata_test.hpp - a very small test framework for the C++ kata lab.
//
//   TEST("3 split on a comma") { CHECK_EQ(split("a,b", ','), want); }
//
// The name starts with the task number. check.sh runs each test in its own
// process (--run <name>), so a crash or a sanitizer error fails only that test.
#pragma once

#include <exception>
#include <functional>
#include <iostream>
#include <sstream>
#include <string>
#include <string_view>
#include <vector>

namespace kata {

struct failure : std::exception {
    std::string msg;
    explicit failure(std::string m) : msg(std::move(m)) {}
    const char* what() const noexcept override { return msg.c_str(); }
};

struct test_case {
    std::string name;
    std::function<void()> fn;
};

inline std::vector<test_case>& registry() {
    static std::vector<test_case> tests;
    return tests;
}

struct registrar {
    registrar(std::string name, std::function<void()> fn) {
        registry().push_back({std::move(name), std::move(fn)});
    }
};

// Show a value in a failure message, if it can go to an ostream
template <typename T>
std::string show(const T& v) {
    if constexpr (requires(std::ostream& os) { os << v; }) {
        std::ostringstream os;
        if constexpr (std::is_convertible_v<const T&, std::string_view>) {
            os << '"';
            for (char c : std::string_view(v)) {
                if (c == '\n') os << "\\n";
                else if (c == '\t') os << "\\t";
                else os << c;
            }
            os << '"';
        } else
            os << v;
        return os.str();
    } else if constexpr (requires { v.begin(); v.end(); }) {
        std::string out = "{";
        bool first = true;
        for (const auto& e : v) {
            if (!first) out += ", ";
            out += show(e);
            first = false;
        }
        return out + "}";
    } else {
        return "<value>";
    }
}

template <typename A, typename B>
void check_eq(const A& a, const B& b, const char* ea, const char* eb, const char* file, int line) {
    if (!(a == b)) {
        std::ostringstream os;
        os << "CHECK_EQ(" << ea << ", " << eb << ") at " << file << ':' << line
           << "\n      got:      " << show(a) << "\n      expected: " << show(b);
        throw failure(os.str());
    }
}

// Runs one test. Returns 0 on pass, 1 on fail.
inline int run_one(const test_case& t) {
    try {
        t.fn();
        std::cout << "PASS " << t.name << '\n';
        return 0;
    } catch (const failure& f) {
        std::cout << "FAIL " << t.name << "\n      " << f.what() << '\n';
    } catch (const std::exception& e) {
        std::cout << "FAIL " << t.name << "\n      exception: " << e.what() << '\n';
    } catch (...) {
        std::cout << "FAIL " << t.name << "\n      unknown exception\n";
    }
    return 1;
}

}  // namespace kata

#define KATA_CAT2(a, b) a##b
#define KATA_CAT(a, b) KATA_CAT2(a, b)

#define TEST(name)                                                              \
    static void KATA_CAT(kata_test_, __LINE__)();                               \
    static kata::registrar KATA_CAT(kata_reg_, __LINE__){name, KATA_CAT(kata_test_, __LINE__)}; \
    static void KATA_CAT(kata_test_, __LINE__)()

#define CHECK(expr)                                                             \
    do {                                                                        \
        if (!(expr))                                                            \
            throw kata::failure(std::string("CHECK(") + #expr + ") at " +       \
                                __FILE__ + ":" + std::to_string(__LINE__));     \
    } while (0)

#define CHECK_EQ(a, b) kata::check_eq((a), (b), #a, #b, __FILE__, __LINE__)

#define CHECK_THROWS(expr)                                                      \
    do {                                                                        \
        bool thrown_ = false;                                                   \
        try { (void)(expr); } catch (...) { thrown_ = true; }                   \
        if (!thrown_)                                                           \
            throw kata::failure(std::string("CHECK_THROWS(") + #expr +          \
                                ") did not throw");                             \
    } while (0)

// Fail with a message (for checks that a requires-expression does)
#define FAIL(msg) throw kata::failure(msg)

int main(int argc, char** argv) {
    auto& tests = kata::registry();
    std::string_view mode = argc > 1 ? argv[1] : "";
    if (mode == "--list") {
        for (const auto& t : tests) std::cout << t.name << '\n';
        return 0;
    }
    if (mode == "--run" && argc > 2) {
        for (const auto& t : tests)
            if (t.name == argv[2]) return kata::run_one(t);
        std::cout << "FAIL " << argv[2] << "\n      no such test\n";
        return 1;
    }
    int failed = 0;
    for (const auto& t : tests) failed += kata::run_one(t);
    return failed ? 1 : 0;
}
