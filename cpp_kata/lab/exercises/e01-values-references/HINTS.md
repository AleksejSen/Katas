# Hints: values and references

1. A function that only reads an expensive object takes `const Doc&`.
2. A function that changes the caller's object takes `Doc&`.
3. Two parameters `int&`.
4. `auto d` is a copy. Use `const auto& d`.
5. `d` is a local object. You do not need it after `push_back`. Use
   `std::move(d)`.
6. Move the vector out and leave an empty vector: `std::exchange(docs_, {})`
   from `<utility>`.
7. The parameter type must be a view itself: `std::string_view path`. Then the
   result points into the caller's string. `std::string::npos` becomes
   `std::string_view::npos`.
8. Return `int&`.
9. Add `const` after the parameter list: `int value() const`.
10. Add a second function `std::string kind(Doc&&)` that returns `"rvalue"`.
    Declare it in `task.hpp` also.
11. Loop with `const auto& d`, and return `&d` when
    `d.text.find(word) != std::string::npos`.
12. `auto [key, value]` copies each pair. Use `auto& [key, value]`.
13. Loop over the vector, or use `std::ranges::minmax_element(v)` from
    `<algorithm>`. It returns two iterators.
