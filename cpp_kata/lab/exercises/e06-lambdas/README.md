# Lambdas: captures, generic lambdas, IIFE, std::function

**Scenario:** You write the small helper functions of an event system:
counters, callbacks, a table of operations and a few generic tools. Each
helper is a lambda. One helper from a colleague has a dangling capture.

Work directory: `kata path e6` · Files: `task.hpp`

All tasks are in `task.hpp`. A function that returns a lambda must have the
`auto` return type, so its body must be in the header. Each starter returns
a lambda that throws. Replace it with your lambda. Do not change the
signatures.

---

## Tasks

### Captures

1. `make_adder`: capture `n` by value.
2. `make_counter`: each call returns the next number. Use a `mutable`
   lambda with its own state.
3. `sort_by_length`: a comparator lambda for `std::ranges::sort`.
4. `count_in_range`: a predicate that captures `lo` and `hi`.

### Generic lambdas

5. `compose`: return a lambda that calls `f(g(x))`.
6. `twice`: a generic lambda (`auto` parameter).
14. `last_or`: a lambda with a template parameter list, `[]<typename T>(...)`.

### Patterns

7. `default_port`: set a `const` variable with an immediately invoked lambda (IIFE).
8. `make_ops`: a `std::map` of `std::function` objects.
9. `make_greeter`: move a `std::unique_ptr` into the lambda (init capture).
10. `Button::click_handler`: capture `this`.
12. `fib`: a recursive lambda with an explicit object parameter, `this auto self` (C++23).
13. `running_total`: a `mutable` lambda in `std::ranges::transform`. No raw loop.

### Fix the bug

11. `make_label` crashes under AddressSanitizer. Find the cause and fix it.

---

Check your work: `kata check e6`
