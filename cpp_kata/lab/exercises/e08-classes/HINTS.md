# Hints: classes

1. Add a private member `double v_;`. Write `explicit Celsius(double v) : v_(v)`.
   Then test the value in the body.
2. A static member function has no `this`. Return `Celsius((f - 32.0) * 5.0 / 9.0)`.
   The constructor of `Celsius` does the range test for you.
3. `Range(double lo, double hi) : lo_(lo), hi_(hi) { ... }`. A delegating
   constructor has only the other constructor in its list:
   `explicit Range(double hi) : Range(0.0, hi) {}`.
4. `const std::string name_;` and `const Range range_;`. You cannot assign a
   `const` member in the body. Set it in the list: `name_(std::move(name))`.
5. `static inline int live_ = 0;` counts the objects. The constructor adds 1
   and the destructor removes 1. For the id, use a second static counter
   `next_id_` and a member `const int id_ = next_id_++;`.
6. Add `mutable double cache_` and `mutable bool valid_`. A `const` function
   can change a `mutable` member. `add()` sets `valid_ = false`.
7. Write the defaults in the member declarations: `int interval_ = 60;`.
   Then `Settings() = default;` uses them. `Settings(int interval)` sets
   only `interval_(interval)` in its list.
