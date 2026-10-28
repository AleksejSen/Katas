# Kata: Dunder (Magic) Methods - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (typing.Self)
# - No external dependencies
#
# IMPORTS:
# - functools: total_ordering fills in missing comparison operators
# - math: hypot for vector length
#
# "Dunder" = double underscore. These methods let your classes plug into
# Python's syntax and built-ins: operators, len(), iteration, `in`, indexing,
# hashing, truthiness, calling. This is Python's operator overloading.
#
# Key concepts:
# - __repr__ / __str__ / __format__: text representations
# - __eq__ / __lt__ / __hash__: comparison and hashing (eq + hash contract)
# - __add__ / __mul__ / __radd__ / __iadd__: arithmetic operators
# - __len__ / __getitem__ / __contains__ / __iter__: container protocol
# - __bool__: truthiness;  __call__: callable instances
# - __slots__: fixed attribute set, lower memory
# - NotImplemented: let Python try the other operand

import math
from functools import total_ordering
from typing import Self


class Vector:
    __slots__ = ("x", "y")  # No per-instance __dict__; unknown attributes rejected

    def __init__(self, x: float, y: float) -> None:
        self.x = x
        self.y = y

    # === Representation ===
    def __repr__(self) -> str:
        return f"Vector({self.x}, {self.y})"

    def __format__(self, spec: str) -> str:  # Used by f"{v:.2f}"
        return f"<{self.x:{spec}}, {self.y:{spec}}>"

    # === Arithmetic ===
    # Return NotImplemented (not raise) for unsupported types so Python can
    # try the reflected method on the other operand.
    def __add__(self, other: object) -> "Vector":
        if not isinstance(other, Vector):
            return NotImplemented
        return Vector(self.x + other.x, self.y + other.y)

    def __mul__(self, k: float) -> "Vector":  # v * 3
        return Vector(self.x * k, self.y * k)

    def __rmul__(self, k: float) -> "Vector":  # 3 * v  (reflected)
        return self * k

    def __neg__(self) -> "Vector":
        return Vector(-self.x, -self.y)

    def __abs__(self) -> float:
        return math.hypot(self.x, self.y)

    # === Equality and hashing ===
    # Objects that compare equal MUST have equal hashes. Defining __eq__ sets
    # __hash__ to None (unhashable) unless you define it too. Only hash
    # immutable-ish data.
    def __eq__(self, other: object) -> bool:
        return isinstance(other, Vector) and (self.x, self.y) == (other.x, other.y)

    def __hash__(self) -> int:
        return hash((self.x, self.y))

    def __bool__(self) -> bool:
        return bool(self.x or self.y)  # Zero vector is falsy


# === Ordering ===
# total_ordering derives <=, >, >= from __eq__ and __lt__.
@total_ordering
class Version:
    def __init__(self, text: str) -> None:
        self.parts = tuple(int(p) for p in text.split("."))

    def __eq__(self, other: object) -> bool:
        return isinstance(other, Version) and self.parts == other.parts

    def __lt__(self, other: Self) -> bool:
        return self.parts < other.parts  # Tuples compare lexicographically

    def __repr__(self) -> str:
        return ".".join(map(str, self.parts))


# === Container protocol ===
class Playlist:
    def __init__(self, *songs: str) -> None:
        self._songs = list(songs)

    def __len__(self) -> int:  # len(p)
        return len(self._songs)

    def __getitem__(self, index: int | slice) -> str | list[str]:  # p[0], p[1:3]
        return self._songs[index]

    def __contains__(self, song: str) -> bool:  # "x" in p
        return song in self._songs

    def __iter__(self):  # for s in p
        return iter(self._songs)

    def __iadd__(self, song: str) -> Self:  # p += "x" (in place)
        self._songs.append(song)
        return self


# === Callable instances ===
class Multiplier:
    def __init__(self, factor: int) -> None:
        self.factor = factor

    def __call__(self, x: int) -> int:
        return x * self.factor


def main() -> None:
    print("=== Dunder Methods Kata ===\n")

    print("--- Arithmetic & representation ---")
    a, b = Vector(1, 2), Vector(3, 4)
    print(f"a + b = {a + b!r}")
    print(f"a * 3 = {a * 3!r}, 3 * a = {3 * a!r}, -a = {-a!r}")
    print(f"abs(b) = {abs(b)}")
    print(f"format: {Vector(1 / 3, 2 / 3):.2f}")
    try:
        a + 5  # type: ignore[operator]
    except TypeError as e:
        print(f"a + 5 -> TypeError: {e}")
    print()

    print("--- Equality, hashing, truthiness ---")
    print(f"Vector(1,2) == Vector(1,2): {Vector(1, 2) == Vector(1, 2)}")
    print(f"usable in a set: { {Vector(1, 2), Vector(1, 2), Vector(0, 1)} }")
    print(f"bool(Vector(0,0)) = {bool(Vector(0, 0))}")
    try:
        a.z = 1  # type: ignore[attr-defined]
    except AttributeError as e:
        print(f"__slots__ blocks new attributes: {e}")
    print()

    print("--- Ordering ---")
    versions = [Version("1.10.0"), Version("1.2.3"), Version("1.2.10")]
    print(f"sorted: {sorted(versions)}")
    print(f">= derived by total_ordering: {Version('2.0') >= Version('1.9')}")
    print(f"max: {max(versions)}\n")

    print("--- Container protocol ---")
    p = Playlist("intro", "verse", "chorus")
    p += "outro"
    print(f"len={len(p)}, p[0]={p[0]}, p[1:3]={p[1:3]}, 'chorus' in p: {'chorus' in p}")
    print(f"iterate: {[s.upper() for s in p]}")
    print(f"works with built-ins: sorted={sorted(p)}\n")

    print("--- Callable ---")
    triple = Multiplier(3)
    print(f"triple(7) = {triple(7)}, callable: {callable(triple)}")
    print(f"map(triple, ...) = {list(map(triple, [1, 2, 3]))}")


if __name__ == "__main__":
    main()
