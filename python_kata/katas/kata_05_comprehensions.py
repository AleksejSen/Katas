# Kata: Comprehensions & Unpacking - Brief code, verbose comments
#
# A comprehension builds a list/set/dict in one expression instead of a loop
# with append(). Unpacking pulls values out of sequences into names.
#
# Key concepts:
# - [expr for item in items if condition]
# - `a if cond else b` BEFORE `for` maps; `if` AFTER `for` filters
# - {...} for sets and dicts, (...) for a lazy generator
# - Nested loops read left to right
# - Unpacking: x, y = point; first, *rest = items; f(*args, **kwargs)
# - zip walks several lists side by side, enumerate adds an index
#
# THEORY
#
# What a comprehension really is
#   [f(x) for x in xs if p(x)] is a loop with append, written as one
#   expression. It runs in its own scope, so x doesn't leak out, and it is
#   usually faster than the same loop because the append is a single bytecode
#   instruction.
#
# Lazy generator expressions
#   (f(x) for x in xs) computes nothing up front. Each value is made when asked
#   for, so memory stays constant however long the input is. It can be consumed
#   only once (kata 14). As the only argument the brackets can go: sum(x * x
#   for x in xs).
#
# When not to use one
#   More than two for/if clauses, or a body with side effects, reads better as
#   a plain loop. Never build a list only for side effects: [print(x) for x in
#   xs] makes a useless list of Nones.
#
# Unpacking works on any iterable
#   The number of names must match the number of values (else ValueError),
#   unless one name has a *. Unpacking can nest: for i, (name, age) in ... `a,
#   b = b, a` swaps because the right side becomes a tuple before anything is
#   assigned.
#
# zip and enumerate are lazy too
#   zip stops at the shortest input; zip(a, b, strict=True) (3.10+) raises if
#   lengths differ. zip(*rows) transposes a matrix. enumerate(xs, start=1)
#   yields (index, item) pairs.
#
# Merging dicts
#   {**a, **b} and a | b (3.9+) build a new dict; for duplicate keys the LATER
#   value wins. a |= b updates a in place.
#
# The walrus operator
#   := assigns inside an expression, which avoids computing something twice: [y
#   for x in xs if (y := slow(x)) > 0].

print("=== Comprehensions & Unpacking Kata ===\n")
nums = list(range(1, 11))

print(f"squares:      {[n * n for n in nums]}")
print(f"even squares: {[n * n for n in nums if n % 2 == 0]}")
print(f"parity:       {['even' if n % 2 == 0 else 'odd' for n in nums[:4]]}")

words = ["apple", "banana", "avocado", "cherry"]
print(f"\nset:  {sorted({w[0] for w in words})}")
print(f"dict: { {w: len(w) for w in words} }")
print(f"generator into sum(): {sum(len(w) for w in words)}")  # No list is built

matrix = [[1, 2, 3], [4, 5, 6]]
print(f"\nflatten:   {[x for row in matrix for x in row]}")  # for row ... for x ...
print(f"transpose: {[[row[i] for row in matrix] for i in range(3)]}")

# === Unpacking ===
x, y = (3, 4)
x, y = y, x  # Swap
print(f"\nswapped: x={x}, y={y}")
first, *middle, last = nums  # * collects the rest into a list
print(f"first={first}, middle={middle}, last={last}")


def area(w: int, h: int) -> int:
    return w * h


print(f"area(*(3, 5)) = {area(*(3, 5))}, area(**{{'w': 2, 'h': 8}}) = {area(**{'w': 2, 'h': 8})}")
print(f"merged dicts: { {**{'color': 'red', 'size': 10}, 'size': 12} }")

# === zip and enumerate ===
names = ["alice", "bob"]
ages = [30, 25]
for i, (name, age) in enumerate(zip(names, ages), start=1):
    print(f"{i}. {name} is {age}")
print(f"dict(zip(...)): {dict(zip(names, ages))}")
