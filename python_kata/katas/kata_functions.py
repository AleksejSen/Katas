# Kata: Functions - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.8+ (positional-only parameters)
# - No external dependencies
#
# IMPORTS:
# - None
#
# Functions are first-class objects: they can be stored in variables, passed
# as arguments and returned from other functions. Python's parameter system
# is much richer than C++: defaults, keyword arguments, *args, **kwargs, and
# positional-only / keyword-only markers.
#
# Key concepts:
# - def, return, docstrings, implicit None return
# - Positional vs keyword arguments, default values
# - The mutable default argument pitfall
# - *args and **kwargs; / and * markers in signatures
# - Multiple return values (tuples)
# - Scope: LEGB rule (Local, Enclosing, Global, Built-in), global keyword
# - Argument passing is "by object reference"
# - Recursion and functions as values


def greet(name: str, greeting: str = "Hello") -> str:
    """Return a greeting. The first string in a function body is its docstring."""
    return f"{greeting}, {name}!"


def no_return():
    x = 1  # noqa: F841 - functions without return give back None


def min_max(values: list[int]) -> tuple[int, int]:
    # "Multiple return values" are really one tuple
    return min(values), max(values)


# === *args and **kwargs ===
# *args collects extra positional arguments into a tuple.
# **kwargs collects extra keyword arguments into a dict.
def describe(*args: object, **kwargs: object) -> str:
    return f"args={args} kwargs={kwargs}"


# === Parameter kinds ===
# Everything before / is positional-only, everything after * is keyword-only.
# This lets you rename positional params freely and forces clarity for flags.
def connect(host: str, port: int = 80, /, *, timeout: float = 5.0, secure: bool = False) -> str:
    return f"{'https' if secure else 'http'}://{host}:{port} (timeout={timeout})"


# === Mutable default pitfall ===
# Defaults are evaluated ONCE at definition time, so a list default is shared.
def append_bad(item: int, bucket: list[int] = []) -> list[int]:  # noqa: B006
    bucket.append(item)
    return bucket


def append_good(item: int, bucket: list[int] | None = None) -> list[int]:
    if bucket is None:  # Idiomatic fix: use None as a sentinel
        bucket = []
    bucket.append(item)
    return bucket


# === Scope ===
counter = 0


def increment_global() -> None:
    global counter  # Needed to REBIND a module-level name
    counter += 1


def modify(items: list[int], number: int) -> None:
    # Arguments are references to objects. Mutating a mutable object is
    # visible to the caller; rebinding the parameter name is not.
    items.append(4)  # Caller sees this
    number += 1  # Rebinds local name only; caller's int unchanged


def factorial(n: int) -> int:
    # Recursion works, but Python has no tail-call optimization and a default
    # recursion limit of ~1000. Prefer loops for deep iteration.
    return 1 if n <= 1 else n * factorial(n - 1)


def apply_twice(func, value):
    return func(func(value))


def main() -> None:
    print("=== Functions Kata ===\n")

    print("--- Arguments ---")
    print(greet("Alice"))
    print(greet("Bob", "Hi"))  # Positional
    print(greet(greeting="Hey", name="Carol"))  # Keyword - order doesn't matter
    print(f"no_return() -> {no_return()}")
    lo, hi = min_max([4, 1, 9])
    print(f"min_max -> lo={lo}, hi={hi}\n")

    print("--- *args / **kwargs ---")
    print(describe(1, 2, mode="fast", debug=True))
    values = [1, 2, 3]
    options = {"sep": "-"}
    print(*values, **options)  # Unpack into a call: print(1, 2, 3, sep="-")
    print()

    print("--- Positional-only / keyword-only ---")
    print(connect("example.com", 443, secure=True))
    # connect(host="x")       -> TypeError: host is positional-only
    # connect("x", 80, 3.0)   -> TypeError: timeout is keyword-only
    print()

    print("--- Mutable default pitfall ---")
    print(f"bad:  {append_bad(1)} then {append_bad(2)}  <- shared list!")
    print(f"good: {append_good(1)} then {append_good(2)}\n")

    print("--- Scope and passing ---")
    increment_global()
    increment_global()
    print(f"global counter = {counter}")
    items, number = [1, 2, 3], 10
    modify(items, number)
    print(f"after modify: items={items}, number={number}\n")

    print("--- Functions are objects ---")
    print(f"factorial(10) = {factorial(10)}")
    print(f"apply_twice(str.upper, 'hi') = {apply_twice(str.upper, 'hi')}")
    ops = {"add": lambda a, b: a + b, "mul": lambda a, b: a * b}  # Dispatch table
    print(f"dispatch: add={ops['add'](2, 3)}, mul={ops['mul'](2, 3)}")
    print(f"introspection: {greet.__name__}, doc={greet.__doc__!r}")
    print(f"annotations: {greet.__annotations__}")
    print(f"defaults: {greet.__defaults__}")


if __name__ == "__main__":
    main()
