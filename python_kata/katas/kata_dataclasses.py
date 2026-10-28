# Kata: Dataclasses, Enums & Records - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (StrEnum, kw_only/slots dataclass options are 3.10+)
# - No external dependencies
#
# IMPORTS:
# - dataclasses: dataclass, field, asdict, replace
# - enum: Enum, StrEnum, IntFlag, auto
# - typing: NamedTuple, TypedDict
#
# Most classes are mainly "bags of data". @dataclass generates __init__,
# __repr__ and __eq__ (and optionally ordering, hashing, immutability) from
# annotated fields - the equivalent of a C++ aggregate struct with defaulted
# operators. Enums give names to fixed sets of values.
#
# Key concepts:
# - @dataclass, default values, field(default_factory=...)
# - __post_init__ for validation / derived fields
# - frozen=True (immutable + hashable), order=True, slots=True, kw_only=True
# - asdict / replace utilities
# - Enum, StrEnum, IntFlag (bit flags), auto()
# - NamedTuple and TypedDict as lightweight alternatives

from dataclasses import asdict, dataclass, field, replace
from enum import Enum, IntFlag, StrEnum, auto
from typing import NamedTuple, TypedDict


# === Basic dataclass ===
@dataclass
class Item:
    name: str
    price: float
    quantity: int = 1  # Fields with defaults must come after those without

    @property
    def total(self) -> float:
        return self.price * self.quantity


# === Mutable defaults need default_factory ===
# `tags: list[str] = []` would raise ValueError (shared mutable default).
@dataclass
class Order:
    id: int
    items: list[Item] = field(default_factory=list)
    note: str = field(default="", repr=False)  # Hidden from repr

    def add(self, item: Item) -> None:
        self.items.append(item)


# === Validation and derived fields ===
@dataclass
class Temperature:
    celsius: float
    fahrenheit: float = field(init=False)  # Not an __init__ parameter

    def __post_init__(self) -> None:
        if self.celsius < -273.15:
            raise ValueError("below absolute zero")
        self.fahrenheit = self.celsius * 9 / 5 + 32


# === Frozen + ordered + slots ===
# frozen: assignment raises FrozenInstanceError; enables __hash__
# order: generates <, <=, >, >= comparing fields as a tuple, in order
@dataclass(frozen=True, order=True, slots=True)
class Point:
    x: int
    y: int


# === Keyword-only ===
@dataclass(kw_only=True)
class Config:
    host: str
    port: int = 8080
    debug: bool = False


# === Enums ===
class Color(Enum):
    RED = 1
    GREEN = 2
    BLUE = 3


class Status(StrEnum):  # Members ARE strings: Status.OPEN == "open"
    OPEN = auto()  # auto() -> lowercased member name for StrEnum
    CLOSED = auto()


class Permission(IntFlag):  # Combine with | like C++ bit flags
    READ = 4
    WRITE = 2
    EXECUTE = 1


# === NamedTuple / TypedDict ===
class Coord(NamedTuple):  # Immutable, tuple-compatible, indexable
    lat: float
    lon: float


class UserDict(TypedDict):  # Type hints for plain dicts (e.g. JSON); no runtime class
    name: str
    age: int


def main() -> None:
    print("=== Dataclasses, Enums & Records Kata ===\n")

    print("--- @dataclass ---")
    widget = Item("widget", 2.5, 4)
    print(f"repr: {widget}")
    print(f"eq:   {widget == Item('widget', 2.5, 4)}")
    print(f"total property: {widget.total}")
    order = Order(1)
    order.add(widget)
    order.add(Item("gadget", 10))
    print(f"order: {order}")
    print(f"asdict: {asdict(order)}\n")

    print("--- __post_init__ ---")
    print(Temperature(100))
    try:
        Temperature(-300)
    except ValueError as e:
        print(f"validation: {e}")
    print()

    print("--- frozen / order / slots ---")
    p = Point(1, 2)
    try:
        p.x = 5  # type: ignore[misc]
    except AttributeError as e:  # FrozenInstanceError subclasses AttributeError
        print(f"frozen: {type(e).__name__}")
    moved = replace(p, x=5)  # Copy with changes - the way to "modify" frozen data
    print(f"replace: {p} -> {moved}")
    print(f"ordering: {sorted([Point(2, 1), Point(1, 9), Point(1, 2)])}")
    print(f"hashable: { {p: 'origin-ish'} }\n")

    print("--- kw_only ---")
    print(Config(host="localhost", debug=True))
    # Config("localhost") -> TypeError: positional args not allowed
    print()

    print("--- Enums ---")
    c = Color.GREEN
    print(f"{c}, name={c.name}, value={c.value}, by value={Color(3)}, by name={Color['RED']}")
    print(f"iterate: {[m.name for m in Color]}")
    print(f"identity compare: {c is Color.GREEN}")
    print(f"StrEnum: {Status.OPEN!r} == 'open': {Status.OPEN == 'open'}")
    perms = Permission.READ | Permission.WRITE
    print(f"IntFlag: {perms!r} = {int(perms)}, can write: {Permission.WRITE in perms}, can exec: {Permission.EXECUTE in perms}\n")

    print("--- NamedTuple / TypedDict ---")
    home = Coord(59.33, 18.06)
    lat, lon = home  # Unpacks like a tuple
    print(f"{home}, lat={lat}, home[1]={home[1]}")
    user: UserDict = {"name": "alice", "age": 30}
    print(f"TypedDict is a plain dict at runtime: {type(user).__name__} {user}")


if __name__ == "__main__":
    main()
