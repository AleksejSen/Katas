# Kata: Python Basics - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ (match statement is shown in kata_pattern_matching)
# - No external dependencies
#
# IMPORTS:
# - None (everything here is built in)
#
# START HERE. This kata covers the core syntax you need before any other kata:
# variables, built-in types, operators, control flow and printing.
#
# Key concepts:
# - Python is dynamically typed: names refer to objects, objects have types
# - Indentation defines blocks (4 spaces, no braces)
# - Core types: int, float, bool, str, None
# - Operators: arithmetic, comparison, logical (and/or/not), membership (in)
# - Truthiness: empty/zero values are False
# - Control flow: if/elif/else, for, while, break/continue, for-else
# - f-strings for formatting output
#
# Run it:  python3 kata_basics.py   (or: make run NAME=kata_basics)
# Explore: python3 -i kata_basics.py  drops you into a REPL afterwards


def main() -> None:
    print("=== Python Basics Kata ===\n")

    # === Variables and Types ===
    # No declarations: assignment creates the name. A name can later point
    # to an object of a different type (but don't do that in real code).
    # type() tells you the type of the OBJECT the name refers to.
    age = 30  # int - arbitrary precision, never overflows
    price = 19.99  # float - 64-bit IEEE double
    name = "Alice"  # str - immutable Unicode text
    is_admin = False  # bool - True/False (capitalized!)
    nothing = None  # NoneType - "no value", like nullptr
    for value in (age, price, name, is_admin, nothing):
        print(f"{value!r:>8} is {type(value).__name__}")
    print(f"Big int: {2**100}\n")

    # Type hints are optional annotations; Python does NOT enforce them at
    # runtime. Tools like mypy check them (see kata_type_hints).
    count: int = 0
    count += 1

    # === Arithmetic ===
    a, b = 17, 5  # Multiple assignment
    print(f"{a} + {b} = {a + b}")
    print(f"{a} / {b} = {a / b}   (true division, always float)")
    print(f"{a} // {b} = {a // b}   (floor division)")
    print(f"{a} % {b} = {a % b}    (remainder)")
    print(f"{a} ** 2 = {a**2}  (power)")
    print(f"-17 // 5 = {-17 // 5}  (floors toward -infinity, unlike C++)")
    print(f"divmod(17, 5) = {divmod(17, 5)}")
    print(f"round(2.675, 2) = {round(2.675, 2)}  (floats are binary!)")
    print(f"0.1 + 0.2 == 0.3? {0.1 + 0.2 == 0.3}\n")

    # === Conversions ===
    print(f"int('42') + 1 = {int('42') + 1}")
    print(f"float('3.5') = {float('3.5')}, int(3.9) = {int(3.9)} (truncates)")
    print(f"str(42) + '!' = {str(42) + '!'}")
    print(f"int('ff', 16) = {int('ff', 16)}, bin(10) = {bin(10)}, hex(255) = {hex(255)}\n")

    # === Comparison and Logic ===
    # Comparisons chain: 0 < x < 10 means (0 < x) and (x < 10)
    x = 7
    print(f"0 < x < 10: {0 < x < 10}")
    print(f"x == 7 and x != 8: {x == 7 and x != 8}")
    print(f"not True: {not True}")
    # 'and'/'or' short-circuit and return one of their OPERANDS, not just a bool
    print(f"'' or 'default' -> {'' or 'default'!r}")
    print(f"'a' and 'b' -> {'a' and 'b'!r}")
    # == compares values; 'is' compares identity (same object). Use 'is' only
    # for singletons like None.
    print(f"nothing is None: {nothing is None}")
    print(f"'li' in 'Alice': {'li' in name}\n")

    # === Truthiness ===
    # False, None, 0, 0.0, '', [], {}, set(), () are all "falsy".
    # Everything else is truthy. Write `if items:` not `if len(items) > 0:`.
    for v in (0, 1, "", "x", [], [0], None):
        print(f"bool({v!r}) = {bool(v)}")
    print()

    # === if / elif / else ===
    temperature = 22
    if temperature < 0:
        print("Freezing")
    elif temperature < 20:
        print("Cold")
    else:
        print("Warm")
    # Conditional expression (ternary): value_if_true if cond else value_if_false
    label = "adult" if age >= 18 else "minor"
    print(f"Label: {label}\n")

    # === for loops ===
    # for iterates over ANY iterable (list, str, range, dict, file...).
    # range(start, stop, step) - stop is exclusive.
    print("range(0, 10, 3):", list(range(0, 10, 3)))
    for i, ch in enumerate("abc"):  # enumerate gives index + item
        print(f"  index {i}: {ch}")

    # === while, break, continue ===
    n = 0
    while True:
        n += 1
        if n % 2 == 0:
            continue  # Skip even numbers
        if n > 7:
            break  # Exit the loop
        print(f"  odd: {n}")

    # === for-else ===
    # The else block runs only if the loop finished WITHOUT break.
    # Handy for searches.
    for candidate in (4, 6, 9, 10):
        if candidate % 2 == 1:
            print(f"Found odd: {candidate}")
            break
    else:
        print("No odd number found")

    # === pass ===
    # A no-op placeholder where a statement is syntactically required.
    if False:
        pass

    # === Printing ===
    print("\nprint options:", "a", "b", sep="|", end="!\n")
    pi = 3.14159265
    print(f"{pi:.2f} | {pi:10.3f} | {1234567:,} | {0.25:.0%} | {42:05d} | {'hi':^6}|")
    print(f"Debug format: {pi=}, {age=}")  # Prints name=value


if __name__ == "__main__":
    main()
