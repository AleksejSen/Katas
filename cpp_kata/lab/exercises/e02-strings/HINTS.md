# Hints: strings

1. Use the "find in a loop" pattern from LEARN.md section 3. After the loop,
   add the last part `s.substr(start)`. Thus `""` gives `{""}`.
2. `find_first_not_of(" \t\r\n")` and `find_last_not_of(...)`. If the first
   is `npos`, return an empty view.
3. Add `sep` before each part except the first (`if (i > 0)`).
4. `s` is already a copy. Change each `char& c` with `std::toupper`. Cast to
   `unsigned char` first.
5. Make a clean string: only `std::isalnum` characters, in lower case. Then
   compare it with its reverse: `std::ranges::equal(clean, clean | std::views::reverse)`.
   Or compare `clean[i]` and `clean[n - 1 - i]`.
6. Find `from` from position `start`. Add the text before it and `to`. Then
   continue at `pos + from.size()`. This prevents a loop when `to` contains
   `from`.
7. `std::from_chars(s.data(), s.data() + s.size(), value)`. Accept only
   `ec == std::errc{}` and `ptr == s.data() + s.size()`.
8. `split(text, '\n')`, then `trim` each line. Skip empty lines and lines
   that `starts_with('#')`. Use the **first** `=` (`find`, not `rfind`). Make
   `std::string` keys and values for the map.
9. `std::format("{:<10}|{:>5}|{:>8.2f}", name, qty, price)`.
10. `std::istringstream in{std::string(s)}` and `while (in >> w)`.
11. Use `words`, then `std::ranges::reverse`, then `join(w, " ")`.
12. Normalize the shift first: `((shift % 26) + 26) % 26`. For a lower-case
    letter: `'a' + (c - 'a' + k) % 26`. The same for upper case.
13. `rfind('/')` for the name, then `rfind('.')` in the name. A dot at
    position 0 is not an extension.
14. `std::format("{:02x}", b)` with `unsigned char b`. A `char` with a negative
    value prints wrong.
