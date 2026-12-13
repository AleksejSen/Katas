// e02: strings. Do not change the signatures.
#pragma once

#include <cstddef>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

// [task 1] Split s at each sep. Keep empty fields: "a,,b" -> {"a", "", "b"}.
// The views point into s. Do not make std::string objects.
std::vector<std::string_view> split(std::string_view s, char sep);

// [task 2] Remove spaces, tabs, '\r' and '\n' at the start and at the end.
std::string_view trim(std::string_view s);

// [task 3] Join the parts with sep between them: {"a","b"}, ", " -> "a, b".
std::string join(const std::vector<std::string>& parts, std::string_view sep);

// [task 4] Return s in upper case.
std::string to_upper(std::string s);

// [task 5] True if s reads the same in both directions. Ignore the case and
// all characters that are not letters or digits.
bool is_palindrome(std::string_view s);

// [task 6] Replace each "from" in s with "to". from is not empty.
std::string replace_all(std::string_view s, std::string_view from, std::string_view to);

// [task 7] The int value of s, or std::nullopt if s is not exactly one
// number ("12" -> 12, "-5" -> -5, "12a", " 12", "", "99999999999" -> nullopt).
std::optional<int> parse_int(std::string_view s);

// [task 8] Parse lines of the form "key = value". Trim keys and values.
// Ignore empty lines and lines that start with '#' (after a trim).
std::map<std::string, std::string> parse_config(std::string_view text);

// [task 9] One table row: name left-aligned in 10 columns, qty right-aligned
// in 5 columns, price right-aligned in 8 columns with 2 decimals, '|' between.
// ("tea", 3, 4.5) -> "tea       |    3|    4.50"
std::string format_row(std::string_view name, int qty, double price);

// [task 10] The words of s. Words are separated by one or more spaces,
// tabs or newlines.
std::vector<std::string> words(std::string_view s);

// [task 11] The words in the opposite order, with one space between them:
// "  the quick   fox " -> "fox quick the".
std::string reverse_words(std::string_view s);

// [task 12] Move each letter shift positions in the alphabet. Keep the
// case. Other characters do not change. shift can be negative or > 26.
// ("Hello, World!", 3) -> "Khoor, Zruog!"
std::string caesar(std::string_view s, int shift);

// [task 13] The file name without the directories and without the last
// extension: "src/lib/a.tar.gz" -> "a.tar", "README" -> "README",
// "dir/.bashrc" -> ".bashrc" (a leading dot is not an extension).
std::string_view file_stem(std::string_view path);

// [task 14] Each byte as two lower-case hex digits: "AZ\n" -> "415a0a".
std::string to_hex(std::string_view bytes);
