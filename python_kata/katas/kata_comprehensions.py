# Kata: Comprehensions & Unpacking - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.8+ (walrus operator)
# - No external dependencies
#
# IMPORTS:
# - None
#
# Comprehensions build collections declaratively in one expression. They are
# faster and clearer than append-in-a-loop and are the idiomatic replacement
# for map/filter. Unpacking (the Python cousin of C++ structured bindings)
# destructures sequences and mappings.
#
# Key concepts:
# - List / set / dict comprehensions and generator expressions
# - Filtering (trailing if) vs conditional expression (a if c else b)
# - Nested comprehensions: loop order reads left-to-right like nested fors
# - Walrus operator := to reuse a computed value inside a comprehension
# - Tuple unpacking, starred unpacking, swapping
# - Dict / list merging with ** and *
# - zip and enumerate for parallel iteration


def main() -> None:
    print("=== Comprehensions & Unpacking Kata ===\n")
    nums = list(range(1, 11))

    # === List comprehension ===
    # [expression for item in iterable if condition]
    print(f"Squares:      {[n * n for n in nums]}")
    print(f"Even squares: {[n * n for n in nums if n % 2 == 0]}")
    # Conditional EXPRESSION goes before 'for' (it maps, doesn't filter)
    print(f"Parity:       {['even' if n % 2 == 0 else 'odd' for n in nums[:4]]}\n")

    # === Set and dict comprehensions ===
    words = ["apple", "banana", "avocado", "cherry", "blueberry"]
    print(f"First letters (set): {sorted({w[0] for w in words})}")
    print(f"Lengths (dict):      { {w: len(w) for w in words} }")
    # Invert a dict
    codes = {"a": 1, "b": 2}
    print(f"Inverted:            { {v: k for k, v in codes.items()} }\n")

    # === Nested comprehensions ===
    # Read like nested loops: for row in matrix: for x in row: ...
    matrix = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print(f"Flatten:   {[x for row in matrix for x in row]}")
    # Comprehension inside a comprehension -> builds nested structure
    print(f"Transpose: {[[row[i] for row in matrix] for i in range(3)]}")
    print(f"Pairs:     {[(a, b) for a in 'xy' for b in (1, 2)]}\n")

    # === Walrus operator := ===
    # Compute once, use in both the filter and the result.
    def expensive(n: int) -> int:
        return n * n - 10

    print(f"Positive results: {[y for n in nums if (y := expensive(n)) > 0]}\n")

    # === Generator expression ===
    # No brackets needed when it's the only argument.
    print(f"Total length: {sum(len(w) for w in words)}\n")

    # === Grouping with a dict comprehension + setdefault ===
    groups: dict[str, list[str]] = {}
    for w in words:
        groups.setdefault(w[0], []).append(w)
    print(f"Grouped: {groups}\n")

    # === Tuple unpacking ===
    point = (3, 4)
    x, y = point
    print(f"x={x}, y={y}")
    x, y = y, x  # Swap without temp (builds a tuple, then unpacks)
    print(f"swapped x={x}, y={y}")

    # Starred unpacking collects "the rest" into a list
    first, *middle, last = nums
    print(f"first={first} middle={middle} last={last}")

    # Nested unpacking
    (a, b), c = (1, 2), 3
    print(f"a={a} b={b} c={c}\n")

    # === Unpacking into calls and literals ===
    def area(w: int, h: int) -> int:
        return w * h

    dims = (3, 5)
    opts = {"w": 2, "h": 8}
    print(f"area(*dims) = {area(*dims)}, area(**opts) = {area(**opts)}")
    defaults = {"color": "red", "size": 10}
    overrides = {"size": 12}
    print(f"Merged dict (**): { {**defaults, **overrides} }")
    print(f"Merged dict (|):  {defaults | overrides}")
    print(f"Merged list (*):  {[*nums[:2], *'ab']}\n")

    # === zip and enumerate ===
    names = ["alice", "bob", "carol"]
    ages = [30, 25, 35]
    for i, (name, age) in enumerate(zip(names, ages, strict=True), start=1):
        print(f"{i}. {name} is {age}")
    print(f"dict(zip(...)): {dict(zip(names, ages))}")
    # zip(*pairs) "unzips"
    pairs = [(1, "a"), (2, "b")]
    numbers, letters = zip(*pairs)
    print(f"Unzipped: {numbers} {letters}")


if __name__ == "__main__":
    main()
