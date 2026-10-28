# Kata: Type Hints & Generics - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (PEP 695 generic syntax: def f[T](...), class Box[T], type X = ...)
# - Optional: mypy or pyright to actually check the hints (make typecheck)
#
# IMPORTS:
# - typing: Protocol, Literal, TypedDict helpers, overload, Final, TypeGuard...
# - collections.abc: Callable, Iterable, Sequence, Mapping (preferred over typing.*)
#
# Type hints are annotations that static checkers (mypy, pyright, your IDE)
# verify. They have NO runtime effect - Python won't reject a wrong type.
# Protocols give structural typing - Python's equivalent of C++20 concepts:
# "anything with these methods fits", no inheritance required.
#
# Key concepts:
# - Basic annotations, Optional via X | None, unions
# - Collections: list[int], dict[str, float], tuple[int, ...]
# - Prefer abstract parameter types (Iterable, Sequence, Mapping)
# - Generics with PEP 695: def first[T](...), class Stack[T], bounds & constraints
# - Protocol: structural typing (static duck typing), runtime_checkable
# - Literal, Final, type aliases, Callable, overload, TypeGuard
# - reveal_type / typing.get_type_hints for inspection

from collections.abc import Callable, Iterable, Iterator, Sequence
from dataclasses import dataclass
from typing import Final, Literal, Protocol, TypeGuard, get_type_hints, overload, runtime_checkable

MAX_RETRIES: Final = 3  # Checker flags any reassignment

# === Type aliases (3.12 `type` statement) ===
type Json = dict[str, "Json"] | list["Json"] | str | int | float | bool | None
type Handler = Callable[[str], None]


# === Basic annotations ===
def greet(name: str, times: int = 1, suffix: str | None = None) -> str:
    return (f"hi {name}" + (suffix or "")) * times


# Accept the most general type you need; return the most specific.
def total(values: Iterable[float]) -> float:
    return sum(values)


# === Generic functions ===
# [T] declares a type parameter. The checker infers T from the argument.
def first[T](items: Sequence[T]) -> T | None:
    return items[0] if items else None


# Bound: T must be a subtype of the bound (like a C++ concept constraint)
class HasLen(Protocol):
    def __len__(self) -> int: ...


def longest[T: HasLen](a: T, b: T) -> T:
    return a if len(a) >= len(b) else b


# Constrained: T must be exactly one of the listed types
def double[N: (int, float)](x: N) -> N:
    return x * 2


# === Generic class ===
class Stack[T]:
    def __init__(self) -> None:
        self._items: list[T] = []

    def push(self, item: T) -> None:
        self._items.append(item)

    def pop(self) -> T:
        return self._items.pop()

    def __iter__(self) -> Iterator[T]:
        return reversed(self._items)


# === Protocols (structural typing) ===
# Any class with a matching draw() satisfies Drawable - no inheritance.
@runtime_checkable  # Allows isinstance() checks (method names only)
class Drawable(Protocol):
    def draw(self) -> str: ...


@dataclass
class Circle:
    r: float

    def draw(self) -> str:
        return f"circle(r={self.r})"


@dataclass
class Text:
    s: str

    def draw(self) -> str:
        return f"text({self.s!r})"


def render(shapes: Iterable[Drawable]) -> list[str]:
    return [s.draw() for s in shapes]


# === Literal ===
Mode = Literal["r", "w", "a"]


def open_mode(mode: Mode) -> str:
    return f"opening with {mode!r}"  # open_mode("x") is a checker error


# === overload: different return types per argument type ===
@overload
def parse(value: str) -> int: ...
@overload
def parse(value: bytes) -> str: ...
def parse(value: str | bytes) -> int | str:
    return int(value) if isinstance(value, str) else value.decode()


# === TypeGuard: user-defined narrowing ===
def is_str_list(values: list[object]) -> TypeGuard[list[str]]:
    return all(isinstance(v, str) for v in values)


def main() -> None:
    print("=== Type Hints & Generics Kata ===\n")

    print(greet("ada", 2, "!"))
    print(f"total(generator) = {total(x / 2 for x in range(5))}")
    print(f"hints are NOT enforced: greet(42) = {greet(42)!r}")  # type: ignore[arg-type]
    print(f"get_type_hints(greet) = {get_type_hints(greet)}\n")

    print("--- Generics ---")
    print(f"first([3, 1]) = {first([3, 1])}, first('') = {first('')}")
    print(f"longest('ab', 'abc') = {longest('ab', 'abc')}, longest([1], [2]) = {longest([1], [2])}")
    print(f"double(2) = {double(2)}, double(1.5) = {double(1.5)}")
    s = Stack[int]()
    for n in (1, 2, 3):
        s.push(n)
    print(f"Stack iter: {list(s)}, pop: {s.pop()}")
    print(f"Stack type params: {Stack.__type_params__}\n")

    print("--- Protocols ---")
    print(render([Circle(1), Text("hi")]))
    print(f"isinstance(Circle(1), Drawable): {isinstance(Circle(1), Drawable)}")
    print(f"isinstance(42, Drawable): {isinstance(42, Drawable)}\n")

    print("--- Literal / overload / TypeGuard ---")
    print(open_mode("a"))
    print(f"parse('42') -> {parse('42')!r}, parse(b'hi') -> {parse(b'hi')!r}")
    data: list[object] = ["a", "b"]
    if is_str_list(data):
        print(f"narrowed to list[str]: {', '.join(data)}")  # Checker knows .join is fine
    print(f"Json alias value: {Json.__value__}")

    # Under a type checker, reveal_type(x) prints the inferred type.
    # Run: make typecheck  (requires: pip install mypy)


if __name__ == "__main__":
    main()
