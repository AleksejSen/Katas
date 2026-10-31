# Kata: Pattern Matching - Brief code, verbose comments
#
# match/case checks the SHAPE of a value (list, dict, class) and pulls the
# parts into names in one step. The first matching case wins.
#
# Key concepts:
# - Literals and | (or); _ matches anything
# - case x if cond: a guard
# - [first, *rest] matches lists; {"key": value} matches dicts (extra keys ok)
# - Point(x=0, y=y) matches a class and its attributes
# - A bare name CAPTURES; compare against constants with dotted names (Color.RED)
#
# THEORY
#
# Not a switch statement
#   Structural pattern matching (PEP 634, Python 3.10) tests the SHAPE of the
#   subject and destructures it in one step. Patterns look like expressions but
#   are not evaluated: they are a small language of their own.
#
# Pattern kinds
#       200                literal: compared with == (None, True, False: `is`)
#       x                  capture: always matches, binds the subject to x
#       _                  wildcard: always matches, binds nothing
#       Color.RED          value: a dotted name is compared with ==
#       [a, b, *rest]      sequence: any Sequence of the right length, but
#                          never str or bytes
#       {"k": v, **rest}   mapping: only the listed keys must exist
#       Point(x=0, y=y)    class: isinstance() check, then attributes
#       int(x)             built-in class, one positional: matches the value
#       p1 | p2            or: either pattern (both must bind the same names)
#       pattern as name    binds what the sub-pattern matched
#
# Positional class patterns
#   Point(0, y) maps positions to attributes through Point.__match_args__,
#   which @dataclass generates as ("x", "y").
#
# Guards
#   `case pattern if cond:` binds the names first, then checks cond. If cond is
#   false the next case is tried.
#
# The capture pitfall
#   `case RED:` with a bare name does NOT compare with a constant RED: it
#   captures anything into a new variable named RED. Python refuses it if more
#   cases follow ("makes remaining patterns unreachable"). Use a dotted name.
#
# No match is not an error
#   If no case matches, nothing happens and execution continues after the
#   block. Python does not check that every case is covered (Rust does);
#   mypy/pyright can, using assert_never.
#
# When to use it
#   Parsing commands, JSON-like data and trees (kata 23). For simple value
#   dispatch a dict or if/elif is just as clear.

from dataclasses import dataclass


@dataclass
class Point:
    x: float
    y: float


def http_status(code: int) -> str:
    match code:
        case 200 | 201:
            return "success"
        case 404:
            return "not found"
        case c if 500 <= c < 600:
            return "server error"
        case _:
            return "unknown"


def command(text: str) -> str:
    match text.split():
        case []:
            return "empty"
        case ["quit"]:
            return "bye"
        case ["go", ("north" | "south") as direction]:
            return f"moving {direction}"
        case ["say", *words]:
            return f"saying {' '.join(words)!r}"
        case [cmd, *_]:
            return f"unknown command {cmd!r}"


def event(evt: dict) -> str:
    match evt:
        case {"type": "click", "x": int(x), "y": int(y)}:  # int(x): must be an int
            return f"click at ({x}, {y})"
        case {"type": "key", "key": k}:
            return f"key {k!r}"
        case _:
            return "unknown event"


def describe(p: Point) -> str:
    match p:
        case Point(x=0, y=0):
            return "origin"
        case Point(x=0, y=y):
            return f"on the y-axis at {y}"
        case Point(x=x, y=y) if x == y:
            return f"on the diagonal at {x}"
        case _:
            return "somewhere"


print("=== Pattern Matching Kata ===\n")
for code in (200, 404, 503, 999):
    print(f"{code}: {http_status(code)}")
for cmd in ("", "quit", "go north", "say hello world", "jump"):
    print(f"{cmd!r:18} -> {command(cmd)}")
for e in ({"type": "click", "x": 10, "y": 20}, {"type": "key", "key": "q", "shift": True}, {"type": "?"}):
    print(f"{e} -> {event(e)}")
for p in (Point(0, 0), Point(0, 5), Point(3, 3), Point(1, 2)):
    print(f"{p} -> {describe(p)}")
