# Kata: Python Basics - Brief code, verbose comments
#
# START HERE: variables, types, operators, control flow and printing.
# Explore: python3 -i kata_01_basics.py  drops you into a REPL afterwards
#
# Key concepts:
# - No declarations: assignment creates a name; objects have types, names don't
# - Indentation (4 spaces) defines blocks
# - Core types: int, float, bool, str, None
# - Falsy values: 0, "", [], {}, None, False - everything else is truthy
# - if/elif/else, for, while, break/continue
# - f-strings for formatting
#
# THEORY
#
# Names point to objects
#   Every value is an object with an identity (id()), a type and a value. A
#   variable is only a NAME bound to an object. `b = a` binds a second name to
#   the same object; it never copies. When no name or container refers to an
#   object any more, CPython frees it (reference counting).
#
# Mutable vs immutable
#   int, float, bool, str, tuple and None can't change. `x += 1` builds a NEW
#   int and rebinds x to it. list, dict and set change in place, so every name
#   that points at them sees the change (more in kata 03 and 04).
#
# Dynamic but strong typing
#   Names have no type, but objects never change type silently: "1" + 1 raises
#   TypeError (JavaScript would give "11"). Convert on purpose with int(),
#   float() and str().
#
# == vs is
#
# compares values (it calls __eq__). `is` compares identity: the same
#   object. CPython caches small ints and some strings, so `is` sometimes
#   "works" for them by accident. Use `is` only for None, True and False.
#
# Numbers
#   int has unlimited precision: 2 ** 1000 just works. float is a 64-bit IEEE
#   754 double with about 15-17 significant digits, and 0.1 has no exact binary
#   form. Compare floats with math.isclose(); use decimal.Decimal for money. //
#   and % round towards minus infinity: -7 // 2 == -4 and -7 % 2 == 1.
#
# and / or return operands
#   `a or b` returns a if a is truthy, else b; `a and b` returns a if a is
#   falsy, else b. The result need not be a bool, and evaluation stops as soon
#   as the answer is known (short-circuit).
#
# How a file runs
#   Python compiles the file to bytecode (cached in __pycache__/*.pyc for
#   imported modules) and the CPython virtual machine runs it top to bottom.
#   `def` and `class` are statements too: they create objects when reached.
#
# Loops
#   `for` walks any iterable (list, str, range, file, dict...). There is no C
#   style for(i = 0; ...). A loop can have an `else:` that runs only when the
#   loop finished without `break`, handy for "search, else not found".

print("=== Python Basics Kata ===\n")

# === Variables and types ===
age = 30          # int (never overflows)
price = 19.99     # float
name = "Alice"    # str
is_admin = False  # bool: True/False, capitalized
nothing = None    # "no value"
for value in (age, price, name, is_admin, nothing):
    print(f"{value!r:>8} is {type(value).__name__}")

# === Arithmetic ===
a, b = 17, 5  # Two assignments at once
print(f"\n{a} / {b} = {a / b}  (always float)")
print(f"{a} // {b} = {a // b}  (floor division)")
print(f"{a} % {b} = {a % b}   (remainder)")
print(f"{a} ** 2 = {a ** 2}")
print(f"0.1 + 0.2 == 0.3? {0.1 + 0.2 == 0.3}  (floats are binary)")
print(f"int('42') + 1 = {int('42') + 1}, str(42) + '!' = {str(42) + '!'}")

# === Comparison and logic ===
x = 7
print(f"\n0 < x < 10: {0 < x < 10}")  # Comparisons chain
print(f"x == 7 and not x == 8: {x == 7 and not x == 8}")
print(f"'' or 'default' -> {'' or 'default'!r}")  # or returns the first truthy value
print(f"nothing is None: {nothing is None}")  # Use 'is' only for None
print(f"'li' in 'Alice': {'li' in name}")

# === Truthiness: write `if items:` not `if len(items) > 0:` ===
for v in (0, 1, "", "x", [], None):
    print(f"bool({v!r}) = {bool(v)}")

# === if / elif / else ===
temperature = 22
if temperature < 0:
    print("\nFreezing")
elif temperature < 20:
    print("\nCold")
else:
    print("\nWarm")
label = "adult" if age >= 18 else "minor"  # One-line if/else
print(f"Label: {label}")

# === Loops ===
print("range(0, 10, 3):", list(range(0, 10, 3)))  # stop is exclusive
for i, ch in enumerate("abc"):  # Index + item
    print(f"  {i}: {ch}")

n = 0
while n < 10:
    n += 1
    if n % 2 == 0:
        continue  # Skip to the next round
    if n > 7:
        break     # Leave the loop
    print(f"  odd: {n}")

# === Printing ===
pi = 3.14159265
print(f"\n{pi:.2f} | {1234567:,} | {0.25:.0%} | {42:05d} | {'hi':^6}|")
print(f"{pi=}, {age=}")  # Debug format: name=value
print("a", "b", sep="|", end="!\n")
