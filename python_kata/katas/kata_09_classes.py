# Kata: Classes & OOP - Brief code, verbose comments
#
# Classes bundle data (attributes) and behavior (methods). There are no
# private/public keywords: a leading _ just means "internal, don't touch".
#
# Key concepts:
# - __init__ sets up a new object; self is the object itself
# - Class attributes are shared by all objects, instance attributes are per object
# - @property: looks like an attribute, runs code (validation)
# - @classmethod: alternative constructor, @staticmethod: plain helper
# - Inheritance with super(), isinstance()
# - Abstract base classes force subclasses to implement methods
# - __str__ for print(), __repr__ for debugging

from abc import ABC, abstractmethod


class BankAccount:
    interest_rate = 0.02  # Class attribute: shared

    def __init__(self, owner: str, balance: float = 0.0) -> None:
        self.owner = owner        # Instance attribute
        self._balance = balance   # _ = internal

    @property
    def balance(self) -> float:   # acct.balance (no parentheses)
        return self._balance

    @balance.setter
    def balance(self, value: float) -> None:  # acct.balance = 5
        if value < 0:
            raise ValueError("balance cannot be negative")
        self._balance = value

    def deposit(self, amount: float) -> None:
        self.balance += amount    # Goes through the setter

    @classmethod
    def from_string(cls, text: str) -> "BankAccount":
        owner, balance = text.split(":")
        return cls(owner, float(balance))  # cls = the class it was called on

    @staticmethod
    def is_valid_amount(amount: float) -> bool:
        return amount > 0

    def __str__(self) -> str:
        return f"{self.owner}: ${self._balance:.2f}"

    def __repr__(self) -> str:
        return f"BankAccount({self.owner!r}, {self._balance})"


# === Inheritance ===
class SavingsAccount(BankAccount):
    interest_rate = 0.05  # Overrides the parent's value

    def add_interest(self) -> None:
        self.balance *= 1 + self.interest_rate


# === Abstract class: can't create one until area() is implemented ===
class Shape(ABC):
    @abstractmethod
    def area(self) -> float: ...

    def describe(self) -> str:
        return f"{type(self).__name__} with area {self.area():.2f}"


class Circle(Shape):
    def __init__(self, r: float) -> None:
        self.r = r

    def area(self) -> float:
        return 3.14159 * self.r ** 2


class Square(Shape):
    def __init__(self, side: float) -> None:
        self.side = side

    def area(self) -> float:
        return self.side ** 2


print("=== Classes & OOP Kata ===\n")

acct = BankAccount("Alice", 100)
acct.deposit(50)
print(acct)          # __str__
print(repr(acct))    # __repr__
try:
    acct.balance = -5
except ValueError as e:
    print(f"setter said: {e}")

bob = BankAccount.from_string("Bob:42.5")
print(f"from_string: {bob}, is_valid_amount(-1): {BankAccount.is_valid_amount(-1)}")

savings = SavingsAccount("Carol", 1000)  # Inherits __init__
savings.add_interest()
print(f"\n{savings}, isinstance of BankAccount: {isinstance(savings, BankAccount)}")

for shape in (Circle(1), Square(3)):  # Polymorphism: same call, different class
    print(shape.describe())
try:
    Shape()  # type: ignore[abstract]
except TypeError as e:
    print(f"Shape(): {e}")
