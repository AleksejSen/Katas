# Hints: lambdas

1. `return [n](int x) { return x + n; };`
2. An init capture makes a member of the lambda: `[count = 0]`. A lambda
   cannot change its members without `mutable`. Each call of
   `make_counter()` makes a new lambda with its own `count`.
3. The comparator returns `true` if `a` must come before `b`. Compare the
   sizes first. For equal sizes, compare the strings.
4. `std::ranges::count_if(v, [lo, hi](int x) { ... })`.
5. Capture `f` and `g` by value: `[f, g](auto x) { return f(g(x)); }`.
6. `[](auto x) { return x + x; }`. The compiler makes one `operator()` for
   each argument type.
7. Write `const int port = [scheme] { ... }();`. The `()` at the end calls
   the lambda. Each `return` must return `int`. A `throw` is permitted.
8. Return a braced list of pairs: `{{"+", std::plus{}}, {"max", [](int a, int b) { ... }}}`.
   A `std::function` can hold a function object or a lambda.
9. You cannot copy a `unique_ptr` into the lambda. Move it:
   `[name = std::move(name)] { ... }`. The lambda is move-only now.
10. `[this] { ++clicks; }`. The lambda must not live longer than the button.
11. The lambda captures `text` by reference. `text` is a parameter. It is
    destroyed after the call of `make_label`. Capture it by value.
12. `auto f = [](this auto self, int k) -> long { ... self(k - 1) ... };`
    The return type must be explicit, because the body calls itself.
13. Make `out(v.size())`. The lambda `[sum = 0](int x) mutable { return sum += x; }`
    keeps the sum between calls.
14. `[]<typename T>(const std::vector<T>& v, T fallback) { ... }`. Both
    arguments must give the same `T`.
