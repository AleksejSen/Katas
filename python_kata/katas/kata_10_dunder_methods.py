# Kata: Dunder (Magic) Methods - Brief code, verbose comments
#
# "Dunder" = double underscore. These methods let your class work with
# Python's operators and built-ins: +, ==, <, len(), for, in, [], print().
#
# Key concepts:
# - __repr__: text for debugging and print()
# - __add__, __mul__: operators; return NotImplemented for unknown types
# - __eq__ + __hash__: equal objects must have equal hashes (for sets/dicts)
# - __lt__: enough for sorted() and max()
# - __len__, __getitem__, __contains__, __iter__: act like a container
# - __call__: call an object like a function

import math


class Vector:
    def __init__(self, x: float, y: float) -> None:
        self.x = x
        self.y = y

    def __repr__(self) -> str:
        return f"Vector({self.x}, {self.y})"

    def __add__(self, other: object) -> "Vector":  # a + b
        if not isinstance(other, Vector):
            return NotImplemented  # Python then raises a clean TypeError
        return Vector(self.x + other.x, self.y + other.y)

    def __mul__(self, k: float) -> "Vector":  # a * 3
        return Vector(self.x * k, self.y * k)

    def __abs__(self) -> float:  # abs(a)
        return math.hypot(self.x, self.y)

    def __eq__(self, other: object) -> bool:  # a == b
        return isinstance(other, Vector) and (self.x, self.y) == (other.x, other.y)

    def __hash__(self) -> int:  # Needed again once __eq__ is defined
        return hash((self.x, self.y))


class Version:
    def __init__(self, text: str) -> None:
        self.parts = tuple(int(p) for p in text.split("."))

    def __lt__(self, other: "Version") -> bool:  # a < b
        return self.parts < other.parts  # Tuples compare item by item

    def __repr__(self) -> str:
        return ".".join(map(str, self.parts))


class Playlist:
    def __init__(self, *songs: str) -> None:
        self.songs = list(songs)

    def __len__(self) -> int:                # len(p)
        return len(self.songs)

    def __getitem__(self, i: int) -> str:    # p[0]
        return self.songs[i]

    def __contains__(self, song: str) -> bool:  # "x" in p
        return song in self.songs

    def __iter__(self):                      # for s in p
        return iter(self.songs)


class Multiplier:
    def __init__(self, factor: int) -> None:
        self.factor = factor

    def __call__(self, x: int) -> int:       # triple(7)
        return x * self.factor


print("=== Dunder Methods Kata ===\n")

a, b = Vector(1, 2), Vector(3, 4)
print(f"a + b = {a + b}, a * 3 = {a * 3}, abs(b) = {abs(b)}")
try:
    a + 5  # type: ignore[operator]
except TypeError as e:
    print(f"a + 5 -> TypeError: {e}")
print(f"a == Vector(1, 2): {a == Vector(1, 2)}")
print(f"set dedupes equal vectors: { {Vector(1, 2), Vector(1, 2)} }")

versions = [Version("1.10.0"), Version("1.2.3"), Version("1.2.10")]
print(f"\nsorted versions: {sorted(versions)}, max: {max(versions)}")

p = Playlist("intro", "verse", "chorus")
print(f"\nlen={len(p)}, p[0]={p[0]}, 'chorus' in p: {'chorus' in p}")
print(f"for loop: {[s.upper() for s in p]}")

triple = Multiplier(3)
print(f"\ntriple(7) = {triple(7)}")
