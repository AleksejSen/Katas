# Learn: strings in modern C++

---

## 1. std::string and std::string_view

| | `std::string` | `std::string_view` |
|---|---|---|
| Owns the characters | Yes (often on the heap) | No, it only points to them |
| Can change the text | Yes | No |
| Cost of a copy | Can allocate memory | Two words (pointer + length), no allocation |
| Has `'\0'` at the end | Yes (`c_str()`) | Not always |
| Use for | Store text, build text | Read text, function parameters |

```cpp
#include <string>
#include <string_view>
using namespace std::literals;      // for "..."s and "..."sv

std::string s = "hello";
std::string_view v = s;             // a view of s
auto a = "text"s;                   // std::string
auto b = "text"sv;                  // std::string_view
std::string back{v};                // make a std::string from a view (a copy)
```

A view is valid only while the characters live. (See e01, section 6.)

## 2. Common operations

These work on `std::string` and `std::string_view`:

```cpp
s.size();  s.empty();
s[0];  s.front();  s.back();
s.substr(pos, count);            // string: a new string. string_view: a new view (cheap)
s.find("ab");                    // first position, or npos
s.find('x', start);              // search from start
s.rfind('.');                    // last position
s.find_first_of(" \t");          // first char that is one of these
s.find_first_not_of(" \t");      // first char that is NOT one of these
s.find_last_not_of(" \t");
s.starts_with("http");  s.ends_with(".txt");   // C++20
s.contains("ab");                              // C++23
s.compare(other);                // <0, 0, >0
```

`npos` is the "not found" value: `std::string::npos` or
`std::string_view::npos`. It is the largest `std::size_t` value.

Only `std::string_view`:

```cpp
v.remove_prefix(2);              // the view starts 2 characters later
v.remove_suffix(1);              // the view ends 1 character earlier
```

Only `std::string`:

```cpp
s += "more";   s.push_back('x');   s.append(v);
s.insert(0, "pre");   s.erase(pos, count);   s.replace(pos, count, "new");
s.clear();   s.reserve(100);   s.resize(5);
```

## 3. Patterns: split and trim with find

```cpp
// The "find in a loop" pattern
std::size_t start = 0, pos;
while ((pos = s.find(sep, start)) != std::string_view::npos) {
    use(s.substr(start, pos - start));   // the part before sep
    start = pos + 1;                     // continue after sep
}
use(s.substr(start));                    // the last part
```

```cpp
// Trim with find_first_not_of / find_last_not_of
auto first = s.find_first_not_of(" \t");
if (first == std::string_view::npos) return {};      // only blanks
auto last = s.find_last_not_of(" \t");
return s.substr(first, last - first + 1);
```

You can also split with ranges (more in e05):

```cpp
for (auto part : std::views::split(s, ','))
    std::string_view sv(part.begin(), part.end());
```

## 4. Characters and <cctype>

```cpp
#include <cctype>
std::isalpha(c)  std::isdigit(c)  std::isalnum(c)  std::isspace(c)
std::isupper(c)  std::tolower(c)  std::toupper(c)
```

**Caution:** these functions take an `int` that must be a valid
`unsigned char` value or `EOF`. A `char` with a negative value (for example
UTF-8 bytes) is undefined behaviour. Cast first:

```cpp
for (char& c : s)
    c = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
// or loop with: for (unsigned char c : s)
```

Arithmetic on letters: `'a' + 3` is `'d'`. `c - 'a'` is the position in the
alphabet (0 to 25). For a modulo that is always positive, use
`((k % 26) + 26) % 26`. In C++, `-1 % 26` is `-1`, not `25`.

## 5. Numbers to text and text to numbers

| Function | Header | Notes |
|----------|--------|-------|
| `std::to_string(42)` | `<string>` | Simple. No format control |
| `std::stoi("42")` | `<string>` | Throws on bad input. Accepts `" 42abc"` (!) |
| `std::from_chars(first, last, value)` | `<charconv>` | Fast, no exceptions, no locale, strict |
| `std::to_chars(first, last, value)` | `<charconv>` | The opposite of `from_chars` |
| `std::format("{}", x)` | `<format>` | Full format control |

```cpp
#include <charconv>
int value = 0;
auto [ptr, ec] = std::from_chars(s.data(), s.data() + s.size(), value);
if (ec == std::errc::invalid_argument)     { /* no number at the start */ }
if (ec == std::errc::result_out_of_range)  { /* too large for int */ }
if (ptr != s.data() + s.size())            { /* text after the number */ }
```

`from_chars` does not skip whitespace and does not accept `+`. It stops at
the first character that is not part of the number. `ptr` points to that
character.

## 6. std::format (C++20) and std::print (C++23)

```cpp
#include <format>
std::format("{} + {} = {}", 1, 2, 3);       // "1 + 2 = 3"
std::format("{1} {0}", "a", "b");           // "b a"   (positions)
std::format("{:>8}", "x");                  // "       x"  right, width 8
std::format("{:<8}|", "x");                 // "x       |" left
std::format("{:^8}", "x");                  // "   x    "  center
std::format("{:*^8}", "x");                 // "***x****"  fill character *
std::format("{:.2f}", 3.14159);             // "3.14"
std::format("{:8.2f}", 3.14159);            // "    3.14"
std::format("{:05}", 42);                   // "00042"
std::format("{:x} {:X} {:b} {:o}", 255, 255, 5, 8);   // "ff FF 101 10"
std::format("{:02x}", 10);                  // "0a"
std::format("{:#x}", 255);                  // "0xff"
std::format("{:+}", 5);                     // "+5"
std::format("{:%Y-%m-%d}", std::chrono::system_clock::now());   // dates

#include <print>
std::println("x = {}", x);                  // C++23: format and print, with '\n'
```

The format string is checked when you compile: a wrong format is a compile error.

## 7. String streams

```cpp
#include <sstream>

std::istringstream in("  the quick\tfox ");
std::string w;
while (in >> w) { ... }            // >> skips all whitespace, reads one word

std::istringstream lines(text);
for (std::string line; std::getline(lines, line); ) { ... }      // line by line
std::getline(in, field, ',');      // read up to ','

std::ostringstream out;
out << "x = " << 42 << '\n';
std::string result = out.str();
```

`std::istringstream` copies its input into a `std::string`. For simple
parsing, `string_view` with `find` is faster. (C++23 adds `std::ispanstream`,
which does not copy.)

## 8. Performance notes

- `s1 + s2 + s3` can make temporary strings. With `+=` on one string, there
  is less work. Call `reserve()` if you know the final size.
- Pass `std::string_view` to functions that only read text.
- Return `std::string` when you build new text. Return `std::string_view`
  only if it points into a parameter or a member that lives longer.
- A short `std::string` (approximately 15 characters with libstdc++) has no
  heap allocation: the "small string optimization" (SSO).
