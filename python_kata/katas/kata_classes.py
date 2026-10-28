# Kata: Classes & OOP - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (typing.Self)
# - No external dependencies
#
# IMPORTS:
# - abc: ABC and abstractmethod for abstract base classes
# - typing: Self for fluent methods / alternative constructors
#
# Classes bundle data (attributes) and behavior (methods). Unlike C++, there
# are no access specifiers: privacy is a naming convention, and everything is
# virtual. Inheritance, multiple inheritance and abstract classes all exist.
#
# Key concepts:
# - class, __init__, self, instance vs class attributes
# - Methods: instance, @classmethod (alternative constructors), @staticmethod
# - @property for computed/validated attributes (getters/setters)
# - Encapsulation by convention: _protected, __private (name mangling)
# - Inheritance, super(), method overriding, isinstance/issubclass
# - Abstract base classes (like pure virtual functions)
# - Multiple inheritance and the MRO (method resolution order)
# - __repr__ / __str__ / __eq__ (more in kata_dunder_methods)

from abc import ABC, abstractmethod
from typing import Self


class BankAccount:
    # === Class attribute ===
    # Shared by all instances (like a static member).
    interest_rate = 0.02
    _count = 0

    def __init__(self, owner: str, balance: float = 0.0) -> None:
        # === Instance attributes ===
        # __init__ initializes an already-created object (it's not a constructor
        # in the C++ sense - __new__ creates it). self is the instance, passed
        # explicitly as the first parameter.
        self.owner = owner
        self._balance = balance  # _ prefix: "internal, please don't touch"
        self.__pin = "1234"  # __ prefix: name-mangled to _BankAccount__pin
        BankAccount._count += 1

    # === Property ===
    # Access like an attribute (acct.balance), but runs code.
    @property
    def balance(self) -> float:
        return self._balance

    @balance.setter
    def balance(self, value: float) -> None:
        if value < 0:
            raise ValueError("balance cannot be negative")
        self._balance = value

    def deposit(self, amount: float) -> Self:
        self.balance += amount  # Goes through the setter
        return self  # Returning self enables chaining

    # === classmethod: alternative constructor ===
    # Receives the class (cls), so it also works correctly for subclasses.
    @classmethod
    def from_string(cls, text: str) -> Self:
        owner, balance = text.split(":")
        return cls(owner, float(balance))

    @classmethod
    def count(cls) -> int:
        return cls._count

    # === staticmethod ===
    # A plain function namespaced in the class; no self or cls.
    @staticmethod
    def is_valid_amount(amount: float) -> bool:
        return amount > 0

    def __repr__(self) -> str:  # Unambiguous, for developers (shown in REPL)
        return f"{type(self).__name__}({self.owner!r}, {self._balance})"

    def __str__(self) -> str:  # Friendly, used by print()
        return f"{self.owner}'s account: ${self._balance:.2f}"


# === Inheritance ===
class SavingsAccount(BankAccount):
    interest_rate = 0.05  # Overrides the class attribute

    def __init__(self, owner: str, balance: float = 0.0, min_balance: float = 100) -> None:
        super().__init__(owner, balance)  # Call parent initializer
        self.min_balance = min_balance

    def add_interest(self) -> None:
        self.balance *= 1 + self.interest_rate


# === Abstract Base Class ===
# Can't be instantiated until all @abstractmethods are implemented.
class Shape(ABC):
    @abstractmethod
    def area(self) -> float: ...

    def describe(self) -> str:  # Concrete method using the abstract one
        return f"{type(self).__name__} with area {self.area():.2f}"


class Circle(Shape):
    def __init__(self, r: float) -> None:
        self.r = r

    def area(self) -> float:
        return 3.14159 * self.r**2


class Square(Shape):
    def __init__(self, side: float) -> None:
        self.side = side

    def area(self) -> float:
        return self.side**2


# === Multiple Inheritance & MRO ===
# Python linearizes the hierarchy (C3 algorithm). super() follows the MRO,
# not just "the parent" - this makes cooperative mixins work.
class Base:
    def hello(self) -> str:
        return "Base"


class Left(Base):
    def hello(self) -> str:
        return "Left>" + super().hello()


class Right(Base):
    def hello(self) -> str:
        return "Right>" + super().hello()


class Diamond(Left, Right):
    pass


# === Composition over inheritance ===
class Engine:
    def start(self) -> str:
        return "vroom"


class Car:
    def __init__(self) -> None:
        self.engine = Engine()  # "has-a" instead of "is-a"

    def drive(self) -> str:
        return f"Engine says {self.engine.start()}"


def main() -> None:
    print("=== Classes & OOP Kata ===\n")

    print("--- Basics ---")
    acct = BankAccount("Alice", 100)
    acct.deposit(50).deposit(25)  # Chaining
    print(acct)  # __str__
    print(repr(acct))  # __repr__
    print(f"balance property: {acct.balance}")
    try:
        acct.balance = -5
    except ValueError as e:
        print(f"setter validation: {e}")
    print(f"name mangling: {acct._BankAccount__pin}  (not truly private!)")
    print(f"instance __dict__: {vars(acct)}\n")

    print("--- classmethod / staticmethod ---")
    bob = BankAccount.from_string("Bob:42.5")
    print(bob, f"| accounts created: {BankAccount.count()}")
    print(f"is_valid_amount(-1): {BankAccount.is_valid_amount(-1)}\n")

    print("--- Inheritance ---")
    savings = SavingsAccount("Carol", 1000)
    savings.add_interest()
    print(savings, f"| rate={savings.interest_rate}")
    print(f"isinstance(savings, BankAccount): {isinstance(savings, BankAccount)}")
    print(f"issubclass(SavingsAccount, BankAccount): {issubclass(SavingsAccount, BankAccount)}")
    # from_string is inherited AND returns the subclass thanks to cls
    print(f"SavingsAccount.from_string -> {SavingsAccount.from_string('Dan:5')!r}\n")

    print("--- Abstract classes & polymorphism ---")
    for shape in (Circle(1), Square(3)):
        print(f"  {shape.describe()}")
    try:
        Shape()  # type: ignore[abstract]
    except TypeError as e:
        print(f"  {e}")
    print()

    print("--- MRO ---")
    print(f"Diamond().hello() = {Diamond().hello()}")
    print(f"MRO: {[c.__name__ for c in Diamond.__mro__]}\n")

    print("--- Composition ---")
    print(Car().drive())

    # === Dynamic nature ===
    # Attributes can be added at runtime (use __slots__ to forbid it, see
    # kata_dunder_methods). Duck typing: if it has .area(), it's shape-like.
    acct.nickname = "main"  # type: ignore[attr-defined]
    print(f"added attribute at runtime: {acct.nickname}")  # type: ignore[attr-defined]


if __name__ == "__main__":
    main()
