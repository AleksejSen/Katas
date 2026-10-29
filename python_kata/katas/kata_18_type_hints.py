# Kata: Type Hints & Generics - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (def f[T](...), class Box[T])
# - Optional: mypy to actually check the hints (make typecheck)
#
# Type hints are notes for tools (mypy, your editor). Python itself does NOT
# check them at runtime.
#
# Key concepts:
# - name: type, -> return type, X | None for "may be missing"
# - list[int], dict[str, float], tuple[int, str]
# - Accept general types (Iterable), return specific ones (list)
# - Generics: def first[T](items: list[T]) -> T keeps the item type
# - Protocol: "anything with these methods fits", no inheritance needed
# - Literal["r", "w"]: only these exact values

from collections.abc import Iterable
from dataclasses import dataclass
from typing import Literal, Protocol


def greet(name: str, times: int = 1, suffix: str | None = None) -> str:
    return (f"hi {name}" + (suffix or "")) * times


def total(values: Iterable[float]) -> float:  # list, tuple, generator... all fine
    return sum(values)


def first[T](items: list[T]) -> T | None:  # first([1, 2]) is known to be int | None
    return items[0] if items else None


class Stack[T]:
    def __init__(self) -> None:
        self.items: list[T] = []

    def push(self, item: T) -> None:
        self.items.append(item)

    def pop(self) -> T:
        return self.items.pop()


class Drawable(Protocol):
    def draw(self) -> str: ...


@dataclass
class Circle:  # Doesn't inherit Drawable, but fits it
    r: float

    def draw(self) -> str:
        return f"circle(r={self.r})"


def render(shapes: Iterable[Drawable]) -> list[str]:
    return [s.draw() for s in shapes]


def open_mode(mode: Literal["r", "w", "a"]) -> str:
    return f"opening with {mode!r}"  # open_mode("x") -> error in mypy


print("=== Type Hints & Generics Kata ===\n")
print(greet("ada", 2, "!"))
print(f"total(generator) = {total(x / 2 for x in range(5))}")
print(f"not enforced at runtime: greet(42) = {greet(42)!r}")  # type: ignore[arg-type]
print(f"annotations: {greet.__annotations__}")

print(f"\nfirst([3, 1]) = {first([3, 1])}, first([]) = {first([])}")
s = Stack[int]()
s.push(1)
s.push(2)
print(f"Stack pop: {s.pop()}")  # s.push("x") -> error in mypy

print(f"\n{render([Circle(1), Circle(2)])}")
print(open_mode("a"))
