# Kata: Dataclasses & Enums - Brief code, verbose comments
#
# @dataclass writes __init__, __repr__ and __eq__ for you from the annotated
# fields. Enums give names to a fixed set of values.
#
# Key concepts:
# - Fields with defaults come after fields without
# - Lists/dicts as defaults need field(default_factory=list)
# - __post_init__ runs after __init__: validation, derived values
# - frozen=True: read-only and hashable; replace() makes a changed copy
# - order=True: objects compare like tuples of their fields
# - Enum members: .name and .value; IntFlag combines with |

from dataclasses import asdict, dataclass, field, replace
from enum import Enum, IntFlag


@dataclass
class Item:
    name: str
    price: float
    quantity: int = 1


@dataclass
class Order:
    id: int
    items: list[Item] = field(default_factory=list)  # `= []` would be an error


@dataclass
class Temperature:
    celsius: float

    def __post_init__(self) -> None:
        if self.celsius < -273.15:
            raise ValueError("below absolute zero")


@dataclass(frozen=True, order=True)
class Point:
    x: int
    y: int


class Color(Enum):
    RED = 1
    GREEN = 2


class Permission(IntFlag):  # Bit flags
    READ = 4
    WRITE = 2
    EXECUTE = 1


print("=== Dataclasses & Enums Kata ===\n")

widget = Item("widget", 2.5, 4)
print(f"repr: {widget}")
print(f"eq:   {widget == Item('widget', 2.5, 4)}")
order = Order(1, [widget, Item("gadget", 10)])
print(f"asdict: {asdict(order)}")

try:
    Temperature(-300)
except ValueError as e:
    print(f"__post_init__: {e}")

p = Point(1, 2)
try:
    p.x = 5  # type: ignore[misc]
except AttributeError:
    print(f"\nfrozen: can't assign; replace() -> {replace(p, x=5)}")
print(f"sorted: {sorted([Point(2, 1), Point(1, 9), Point(1, 2)])}")
print(f"as dict key: { {p: 'here'} }")

c = Color.GREEN
print(f"\nenum: {c}, name={c.name}, value={c.value}, Color(1)={Color(1)}")
print(f"all: {[m.name for m in Color]}")
perms = Permission.READ | Permission.WRITE
print(f"flags: {perms!r}, can write: {Permission.WRITE in perms}, can exec: {Permission.EXECUTE in perms}")
