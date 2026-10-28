# Kata: Lambdas & Closures - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+
# - No external dependencies
#
# IMPORTS:
# - functools: partial for argument binding
# - operator: itemgetter / attrgetter as ready-made "lambdas"
#
# Lambdas are anonymous single-expression functions. Closures are functions
# that remember variables from the scope they were defined in. Together they
# are Python's equivalent of C++ lambdas with captures.
#
# Key concepts:
# - lambda syntax: lambda params: expression (single expression only)
# - Closures capture variables BY REFERENCE (late binding), not by value
# - nonlocal: rebinding a captured variable (like a C++ mutable reference capture)
# - Default-argument trick: capture "by value" at definition time
# - Higher-order functions: map, filter, sorted(key=...)
# - functools.partial and operator module as lambda alternatives

from functools import partial
from operator import attrgetter, itemgetter


def make_counter():
    # === Closure with state ===
    # count lives in make_counter's frame; increment keeps it alive (a "cell").
    # nonlocal is required to REBIND it - without it, count += 1 would create
    # a new local and raise UnboundLocalError.
    count = 0

    def increment():
        nonlocal count
        count += 1
        return count

    return increment


def make_multiplier(factor):
    # Each call creates a new closure with its own captured factor
    return lambda x: x * factor


def main():
    print("=== Lambdas & Closures Kata ===\n")

    # === Basic Lambda Syntax ===
    # lambda params: expression - the expression's value is returned implicitly.
    # Use lambdas for short throwaway functions; use def for anything named or
    # longer than one expression (PEP 8 discourages assigning lambdas to names,
    # we do it here only for demonstration).
    greet = lambda: "Hello, Lambda!"  # noqa: E731
    add = lambda a, b: a + b  # noqa: E731
    divide = lambda a, b: 0 if b == 0 else a / b  # noqa: E731
    print(greet())
    print(f"3 + 4 = {add(3, 4)}")
    print(f"10 / 2 = {divide(10, 2)}\n")

    # === Late Binding (capture by reference) ===
    # Closures look up captured names when CALLED, not when defined.
    # This is like C++ [&x]: the lambda sees the current value of x.
    x = 10
    by_ref = lambda: x  # noqa: E731
    by_val = lambda x=x: x  # Default arg evaluated NOW -> like C++ [x]  # noqa: E731
    x = 20
    print(f"by reference: {by_ref()}")  # 20
    print(f"by value:     {by_val()}\n")  # 10

    # Classic pitfall: all lambdas in a loop share the same loop variable
    broken = [lambda: i for i in range(3)]
    fixed = [lambda i=i: i for i in range(3)]
    print(f"Loop pitfall: {[f() for f in broken]}")  # [2, 2, 2]
    print(f"Fixed:        {[f() for f in fixed]}\n")  # [0, 1, 2]

    # === Stateful Closure (like a C++ mutable lambda) ===
    counter = make_counter()
    counter()
    counter()
    print(f"Counter: {counter()}")  # 3
    # Inspect the captured cell - closures are real objects
    print(f"Captured cell: {counter.__closure__[0].cell_contents}\n")

    # === Closure Factories ===
    double, triple = make_multiplier(2), make_multiplier(3)
    print(f"double(5)={double(5)} triple(5)={triple(5)}\n")

    # === Lambdas with Higher-Order Functions ===
    # Pythonic code usually prefers comprehensions over map/filter,
    # but both are shown since they map directly onto C++ views.
    nums = list(range(1, 11))
    even = lambda n: n % 2 == 0  # noqa: E731
    print(f"Even (filter):       {list(filter(even, nums))}")
    print(f"Squared (map):       {list(map(lambda n: n * n, nums))}")
    print(f"Even squares (comp): {[n * n for n in nums if even(n)]}\n")

    # === Sorting with key= ===
    # key receives each element and returns the value to compare by.
    people = [("alice", 30), ("bob", 25), ("carol", 35)]
    print(f"By age (lambda):     {sorted(people, key=lambda p: p[1])}")
    print(f"By age (itemgetter): {sorted(people, key=itemgetter(1), reverse=True)}")

    # attrgetter works for objects: sorted(objs, key=attrgetter("name"))
    class P:
        def __init__(self, name):
            self.name = name

        def __repr__(self):
            return self.name

    print(f"By name (attrgetter): {sorted([P('z'), P('a')], key=attrgetter('name'))}\n")

    # === functools.partial ===
    # Bind some arguments now, the rest later (like std::bind_front)
    power = lambda base, exp: base**exp  # noqa: E731
    square = partial(power, exp=2)
    print(f"partial square(7) = {square(7)}\n")

    # === Immediately Invoked Lambda ===
    result = (lambda a, b: a + b)(3, 4)
    print(f"IIFE result: {result}")

    # === Unpacking arguments ===
    # Lambdas can't unpack tuples in their signature (removed in Py3),
    # so index or use *args instead.
    process_pair = lambda p: f"{p[0]}:{p[1]}"  # noqa: E731
    print(process_pair((10, 20)))


if __name__ == "__main__":
    main()
