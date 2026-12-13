# Values and references: parameters, const, lifetime

**Scenario:** A document library works, but it is slow and it has bugs. It
copies large objects when it is not necessary. Some functions change a copy
and not the caller's object. One function returns a view to memory that is
already free.

Work directory: `kata path e1` · Files: `task.hpp`, `task.cpp`

The `Doc` type has a `kata::Counted` member. It counts each copy and each
move of a `Doc`. The tests use it to make sure that your code does not copy.

When you change a signature, change it in `task.hpp` **and** in `task.cpp`.

---

## Tasks

### Parameters

1. `word_count` copies the `Doc` on each call. Change the parameter so that
   there is no copy. The function only reads the `Doc`.
2. `append_line` changes a copy. Make it change the caller's `Doc`.
3. `swap_ints` does not swap the caller's variables. Fix it.
4. `total_chars` copies each `Doc` in the loop. Fix the loop.

### Moving into and out of a class

5. `Library::add` takes a `Doc` by value. That is correct for a "sink"
   parameter. But the function copies it again into the vector. Fix it, so
   that a temporary `Doc` is never copied.
6. `Library::take_all` copies all documents. Change it so that it gives the
   documents to the caller without copies. After the call, the library must
   be empty.

### Lifetime

7. `extension` returns a `std::string_view` into its parameter. The parameter
   is destroyed when the function returns, so the view is dangling. Fix it
   with a change of the parameter type only.

### Return a reference

8. `max_ref` returns a copy of the largest element. Change it so that
   `max_ref(v) = 0;` changes the element in the vector.

### const

9. `Counter::value` does not change the object, but you cannot call it on a
   `const Counter`. Fix it.

### lvalues and rvalues

10. `kind(d)` must return `"lvalue"` for a named `Doc`, and `"rvalue"` for a
    temporary (`kind(Doc{"x"})`) or a moved object (`kind(std::move(d))`).
    Add an overload.

### Pointers, structured bindings

11. Write `find_doc`. Return a pointer to the first `Doc` whose text contains
    `word`. If there is no such `Doc`, return `nullptr`.
12. `double_all` must multiply each value in the map by 2. It does not change
    the map. Fix the loop.
13. Write `min_max`. Return the smallest and the largest element as a
    `std::pair`. The caller uses `auto [lo, hi] = min_max(v);`.

---

Check your work: `kata check e1`
