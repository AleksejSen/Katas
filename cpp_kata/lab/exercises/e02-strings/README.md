# Strings: std::string, string_view, parsing and formatting

**Scenario:** You write the text helpers for a small tool. It reads
configuration files, splits records, parses numbers, and prints tables.

Work directory: `kata path e2` · Files: `task.hpp`, `task.cpp`

Each function in `task.cpp` throws `"TODO"`. Replace the body. Do not change
the signatures. `task.hpp` describes each function and gives examples.

---

## Tasks

### Views

1. `split(s, sep)`: split at each `sep`, keep empty fields. Return views into
   `s`. Do not make `std::string` objects.
2. `trim(s)`: remove spaces, tabs, `\r` and `\n` at both ends. Return a view
   into `s`.

### Build strings

3. `join(parts, sep)`: put `sep` between the parts.
4. `to_upper(s)`: return `s` in upper case.
5. `is_palindrome(s)`: ignore the case and all characters that are not
   letters or digits.
6. `replace_all(s, from, to)`: replace each occurrence of `from`.

### Parse

7. `parse_int(s)`: return the number, or `std::nullopt` if `s` is not exactly
   one `int`. Use `std::from_chars`.
8. `parse_config(text)`: parse `key = value` lines into a `std::map`. Ignore
   empty lines and `#` comments. A value can contain `=`. Use your `split`
   and `trim`.

### Format

9. `format_row(name, qty, price)`: make a table row with `std::format`:
   `"tea       |    3|    4.50"`.

### Words and characters

10. `words(s)`: the words, separated by any whitespace. Use
    `std::istringstream`.
11. `reverse_words(s)`: the words in the opposite order, one space between.
12. `caesar(s, shift)`: shift each letter, keep the case. `shift` can be
    negative or larger than 26.
13. `file_stem(path)`: the file name without directories and without the last
    extension. A leading dot is not an extension.
14. `to_hex(bytes)`: each byte as two lower-case hex digits.

---

Check your work: `kata check e2`
