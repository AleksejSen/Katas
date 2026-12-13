# Special member functions: copy, move, copy-and-swap

**Scenario:** An image library has its own `Buffer` class. It owns an array
of `int` with `new[]` and `delete[]`. The class has no copy or move
functions yet. Thus a copy shares the memory, and the program frees it two
times. Write the special member functions. The tests count each
allocation, so a copy where a move is possible fails.

Work directory: `kata path e9` · Files: `task.hpp`, `answers/q1` .. `answers/q6`

Do not change the public interface. Use the private `alloc()` for each
allocation. Remove the `TODO` lines when you do a task.

---

## Tasks

### Buffer

1. The constructor allocates `n` values with `alloc(n)`. For `n == 0` it
   does not allocate, and `data()` is `nullptr`. The destructor frees the
   memory.
2. The copy constructor makes a deep copy: the copy has its own memory with
   the same values.
3. Copy assignment uses copy-and-swap: copy `other` into a temporary
   `Buffer`, then swap `*this` with it. Write the `noexcept` friend
   `swap(a, b)` too. If the copy throws, `*this` does not change.
4. The move constructor takes the memory of `other`. It does not allocate.
   After the move, `other` is empty: size 0 and `data()` is `nullptr`. It is
   `noexcept`.
5. Move assignment frees the old memory, then takes the memory of `other`.
   It is `noexcept`. A self-move must not break the `Buffer`.

### Record

6. `Record` has a destructor. Thus the compiler does not make the move
   functions. The starter has a move constructor and a move assignment, but
   they copy the members. Fix them: move each member. Do not use
   `= default` here (that is for e10).

### Questions

7. Read this code. For each line, which special member function of `T`
   runs? Write one word in the file: `copy-ctor`, `copy-assign`,
   `move-ctor`, `move-assign` or `none`.

```cpp
struct T {
    T();
    T(const T&);
    T(T&&) noexcept;
    T& operator=(const T&);
    T& operator=(T&&) noexcept;
};
T make() { return T(); }
T a;
```

| File | Code | Question |
|------|------|----------|
| `answers/q1` | `T b = a;` | Which function runs? |
| `answers/q2` | `T c; c = a;` | Which function runs for `c = a`? |
| `answers/q3` | `T d = std::move(a);` | Which function runs? |
| `answers/q4` | `T e = make();` | Which copy or move function runs? |
| `answers/q5` | `const T k; T f = std::move(k);` | Which function runs for `f`? |
| `answers/q6` | `void g(T&& r) { T x = r; }` | Which function runs for `x`? |

---

Check your work: `kata check e9`
