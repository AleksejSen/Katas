# Kata: Structural Pattern Matching - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ (match / case)
# - No external dependencies
#
# IMPORTS:
# - dataclasses: classes get __match_args__ automatically
#
# match/case is NOT just a switch statement: it destructures values by shape -
# sequences, mappings, class instances - binds variables and applies guards.
# It's similar to std::visit + structured bindings, or Rust's match.
#
# Key concepts:
# - Literal patterns and the wildcard _
# - Capture patterns (bind a name) vs value patterns (dotted names: Color.RED)
# - Or-patterns (a | b), as-patterns, guards (case x if cond)
# - Sequence patterns: [first, *rest]
# - Mapping patterns: {"type": "click", "x": x} (extra keys allowed)
# - Class patterns: Point(x=0, y=y) and positional via __match_args__
# - No fall-through; first matching case wins

from dataclasses import dataclass
from enum import Enum


class Color(Enum):
    RED = "red"
    GREEN = "green"


@dataclass
class Point:
    x: float
    y: float


@dataclass
class Circle:
    center: Point
    r: float


@dataclass
class Rect:
    corner: Point
    w: float
    h: float


def http_status(code: int) -> str:
    # === Literal patterns, or-patterns, wildcard ===
    match code:
        case 200 | 201 | 204:
            return "success"
        case 301 | 302:
            return "redirect"
        case 404:
            return "not found"
        case c if 500 <= c < 600:  # Guard
            return "server error"
        case _:  # Wildcard: matches anything, binds nothing
            return "unknown"


def command(text: str) -> str:
    # === Sequence patterns ===
    match text.split():
        case []:
            return "empty"
        case ["quit" | "exit"]:
            return "bye"
        case ["go", ("north" | "south" | "east" | "west") as direction]:
            return f"moving {direction}"
        case ["say", *words]:  # Star captures the rest as a list
            return f"saying {' '.join(words)!r}"
        case [cmd, *_]:
            return f"unknown command {cmd!r}"
    return "unreachable"


def event(evt: dict) -> str:
    # === Mapping patterns ===
    # Only listed keys must exist; extra keys are ignored. **rest captures them.
    match evt:
        case {"type": "click", "x": int(x), "y": int(y)}:  # int(x) = type check + bind
            return f"click at ({x}, {y})"
        case {"type": "key", "key": str(k), **rest}:
            return f"key {k!r}, extra={rest}"
        case {"type": t}:
            return f"unhandled event {t!r}"
        case _:
            return "malformed"


def describe(shape: object) -> str:
    # === Class patterns ===
    # Point(x=0, y=0) checks isinstance AND attribute values.
    # Positional form Point(0, y) works thanks to dataclass __match_args__.
    match shape:
        case Point(0, 0):
            return "origin"
        case Point(x=0, y=y):
            return f"on the y-axis at {y}"
        case Point(x, y) if x == y:
            return f"on the diagonal at {x}"
        case Point():
            return "some point"
        case Circle(Point(0, 0), r):  # Nested pattern
            return f"circle centered at origin, r={r}"
        case Circle(r=r) | Rect(w=r, h=_) if r > 10:
            return "big shape"
        case Rect(w=w, h=h) if w == h:
            return f"square {w}x{h}"
        case Color.RED:  # Dotted name = value pattern (compares with ==)
            return "the color red"
        case str() | bytes():
            return "some text"
        case _:
            return f"unknown {type(shape).__name__}"


def main() -> None:
    print("=== Pattern Matching Kata ===\n")

    print("--- Literals & guards ---")
    for code in (200, 302, 404, 503, 999):
        print(f"  {code}: {http_status(code)}")

    print("\n--- Sequences ---")
    for cmd in ("", "quit", "go north", "go up", "say hello world", "jump high"):
        print(f"  {cmd!r:20} -> {command(cmd)}")

    print("\n--- Mappings ---")
    for e in (
        {"type": "click", "x": 10, "y": 20},
        {"type": "click", "x": "10", "y": 20},  # str x fails int(x)
        {"type": "key", "key": "q", "shift": True},
        {"kind": "?"},
    ):
        print(f"  {e} -> {event(e)}")

    print("\n--- Classes ---")
    shapes = [
        Point(0, 0), Point(0, 5), Point(3, 3), Point(1, 2),
        Circle(Point(0, 0), 2), Circle(Point(1, 1), 20),
        Rect(Point(0, 0), 4, 4), Color.RED, "hello", 42,
    ]
    for s in shapes:
        print(f"  {s!r:45} -> {describe(s)}")

    # A common pitfall: a bare name in a case is a CAPTURE, not a comparison.
    # `case RED:` would match anything and bind it to RED. Use Color.RED.


if __name__ == "__main__":
    main()
