# Learn: lambdas

---

## 1. The parts of a lambda

```cpp
auto add = [offset](int x) -> int { return x + offset; };
//         [capture] (params) -> return type { body }
```

- The capture list tells which local variables the lambda can use.
- The return type is optional. The compiler finds it from the `return` statements.
- A lambda without parameters can omit `()`: `[] { return 42; }`.

The compiler makes a class for each lambda. The captures are its members.
`operator()` is the body:

```cpp
struct __lambda { int offset; int operator()(int x) const { return x + offset; } };
```

## 2. Captures

| Capture | Meaning |
|---------|---------|
| `[]` | no capture |
| `[x]` | copy of `x` |
| `[&x]` | reference to `x` |
| `[=]` | copy of each variable that the body uses |
| `[&]` | reference to each variable that the body uses |
| `[this]` | the `this` pointer (members by reference) |
| `[*this]` | a copy of the object |
| `[y = expr]` | init capture: a new member `y`, set from `expr` |
| `[p = std::move(p)]` | move a value into the lambda |

Prefer explicit captures. `[=]` and `[&]` hide what the lambda uses.

### State: `mutable`

`operator()` is `const`. Thus a lambda cannot change a captured copy,
unless you write `mutable`:

```cpp
auto counter = [n = 0]() mutable { return ++n; };
counter();   // 1
counter();   // 2
auto other = counter;   // a copy: it has its own n (now 2)
```

### Dangling references

A reference capture does not keep the variable alive.

```cpp
std::function<int()> bad() {
    int local = 5;
    return [&local] { return local; };   // local is destroyed at the return
}
```

Rule: if the lambda lives longer than the scope, capture by value (or by move).
This rule also applies to `[this]`: the object must live longer than the lambda.

## 3. Generic lambdas

```cpp
auto print = [](const auto& x) { std::println("{}", x); };   // auto parameter
print(3);
print("text");

auto first = []<typename T>(const std::vector<T>& v) { return v.front(); };   // C++20
```

A template parameter list gives a name to the type. Use it when you need
`T` in the body, or when two parameters must have the same type.

## 4. Immediately invoked lambda (IIFE)

Use an IIFE to set a `const` variable with complex logic:

```cpp
const std::string level = [&] {
    if (verbose) return std::string("debug");
    if (quiet) return std::string("error");
    return std::string("info");
}();   // the () calls the lambda
```

The variable stays `const`. The logic stays in one place.

## 5. `std::function`

`std::function<R(Args...)>` can hold each callable object with that
signature: a lambda, a function pointer or a function object.

```cpp
std::map<std::string, std::function<int(int, int)>> ops{
    {"+", std::plus{}},
    {"*", [](int a, int b) { return a * b; }},
};
ops["+"](2, 3);   // 5
```

Costs: it can allocate memory, and each call is indirect. Use `auto` or a
template parameter if you do not need to store different lambdas in one type.
A `std::function` must be copyable. Thus it cannot hold a move-only lambda.
C++23 has `std::move_only_function` for that.

## 6. Pass a lambda to a function

```cpp
template <typename F>
void repeat(int n, F f) { for (int i = 0; i < n; ++i) f(i); }   // fast: inlined

void repeat2(int n, const std::function<void(int)>& f);          // flexible: not a template

void repeat3(int n, std::invocable<int> auto f);                 // C++20, with a concept
```

## 7. Recursive lambdas (C++23)

A lambda has no name, so it cannot call itself. C++23 gives an explicit
object parameter: `this auto self` is the lambda itself.

```cpp
auto fact = [](this auto self, int n) -> long {
    return n <= 1 ? 1 : n * self(n - 1);
};
fact(5);   // 120
```

## 8. Lambdas in algorithms

```cpp
std::ranges::sort(v, [](const auto& a, const auto& b) { return a.size() < b.size(); });
auto n = std::ranges::count_if(v, [limit](int x) { return x > limit; });

std::vector<int> totals(v.size());
std::ranges::transform(v, totals.begin(), [sum = 0](int x) mutable { return sum += x; });
```

Caution: an algorithm can copy its function object. A `mutable` lambda with
state works with `transform` and `for_each`. Do not use it as a predicate for
`remove_if` or `sort`.

## 9. Cheat sheet

| Need | Write |
|------|-------|
| Use a local value | `[x]` |
| Change a local variable | `[&x]` (only while `x` lives) |
| Own state | `[n = 0]() mutable` |
| Own a move-only value | `[p = std::move(p)]` |
| Call a member function | `[this]` |
| Any argument type | `[](auto x)` |
| Name the type | `[]<typename T>(T x)` |
| Const with logic | `const auto v = [&] { ... }();` |
| Store callables | `std::function<R(A)>` |
| Recursion | `[](this auto self, ...)` |
