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
#
# THEORY
#
# Code generation
#   @dataclass reads the class's __annotations__ when the class is created and
#   generates __init__, __repr__ and __eq__ as real methods. The annotations
#   only declare fields: types are NOT checked at runtime. Names annotated with
#   ClassVar[...] are not fields.
#
# Why default_factory
#   It's kata 04's shared mutable default again: one list would be shared by
#   every object. dataclass refuses list, dict and set defaults and asks for a
#   factory that is called once per object.
#
# Equality, hashing and frozen
#   eq=True (the default) compares field tuples and sets __hash__ to None,
#   since a changeable object shouldn't be a dict key. frozen=True makes
#   __setattr__ raise FrozenInstanceError and generates __hash__ from the
#   fields. Frozen is shallow: a list field can still be mutated. In
#   __post_init__ of a frozen class, set fields with object.__setattr__(self,
#   "x", value).
#
# order=True
#   Generates < <= > >= that compare (field1, field2, ...) in definition order.
#
# More options
#   slots=True (3.10+) uses __slots__: less memory, no new attributes by
#   mistake. kw_only=True forces keyword arguments. field(repr=False, compare=
#   False) excludes a field.
#
# Choosing a record type
#       dataclass   mutable by default, methods, the usual choice
#       NamedTuple  immutable, is a tuple (unpacking, indexing)
#       TypedDict   a plain dict with a known shape, for type checkers only
#       pydantic    validates and converts input at runtime (third party)
#
# Enums
#   Members are singletons created once, so `is` and == both work. Color.RED is
#   not equal to 1 (an IntEnum member would be). Look members up by value
#   Color(1) or by name Color["RED"]; iterate the class to list them; auto()
#   picks values for you. A metaclass makes this work.
#
# IntFlag
#   Members are ints that combine with |, & and ~ like the bit masks in
#   kata 20, but print with readable names.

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
