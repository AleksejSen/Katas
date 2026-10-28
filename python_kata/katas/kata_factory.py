# Kata: Factory Patterns - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+
# - No external dependencies
#
# IMPORTS:
# - abc: abstract product interfaces
# - collections.abc: Callable for registry entries
#
# Factories decouple "what to create" from "how to create it". In Python,
# classes are already objects you can store in dicts and pass around, so
# many factory patterns collapse into a dictionary lookup or a classmethod.
#
# Key concepts:
# - Simple factory: function mapping a key to a class
# - Factory method: subclasses override which product they create
# - Abstract factory: a family of related products
# - Registry: classes self-register via a decorator or __init_subclass__
# - Alternative constructors with @classmethod (from_json, from_env, ...)

from abc import ABC, abstractmethod
from collections.abc import Callable


# === Product interface ===
class Exporter(ABC):
    @abstractmethod
    def export(self, data: dict[str, object]) -> str: ...


class JsonExporter(Exporter):
    def export(self, data: dict[str, object]) -> str:
        import json

        return json.dumps(data)


class CsvExporter(Exporter):
    def export(self, data: dict[str, object]) -> str:
        return ",".join(data) + "\n" + ",".join(map(str, data.values()))


# === Simple factory ===
# Classes are first-class: the "switch" is just a dict.
EXPORTERS: dict[str, type[Exporter]] = {"json": JsonExporter, "csv": CsvExporter}


def create_exporter(kind: str) -> Exporter:
    try:
        return EXPORTERS[kind]()
    except KeyError:
        raise ValueError(f"unknown exporter {kind!r}; choose from {list(EXPORTERS)}") from None


# === Factory method ===
# The base class defines the workflow; subclasses decide the concrete product.
class Report(ABC):
    @abstractmethod
    def make_exporter(self) -> Exporter: ...  # The factory method

    def render(self, data: dict[str, object]) -> str:
        return f"[{type(self).__name__}] {self.make_exporter().export(data)}"


class ApiReport(Report):
    def make_exporter(self) -> Exporter:
        return JsonExporter()


class SpreadsheetReport(Report):
    def make_exporter(self) -> Exporter:
        return CsvExporter()


# === Abstract factory ===
# Creates a FAMILY of related objects that must match each other.
class Button(ABC):
    @abstractmethod
    def draw(self) -> str: ...


class Checkbox(ABC):
    @abstractmethod
    def draw(self) -> str: ...


class DarkButton(Button):
    def draw(self) -> str:
        return "[■ dark button]"


class DarkCheckbox(Checkbox):
    def draw(self) -> str:
        return "[■] dark checkbox"


class LightButton(Button):
    def draw(self) -> str:
        return "[□ light button]"


class LightCheckbox(Checkbox):
    def draw(self) -> str:
        return "[□] light checkbox"


class ThemeFactory(ABC):
    @abstractmethod
    def button(self) -> Button: ...
    @abstractmethod
    def checkbox(self) -> Checkbox: ...


class DarkTheme(ThemeFactory):
    def button(self) -> Button:
        return DarkButton()

    def checkbox(self) -> Checkbox:
        return DarkCheckbox()


class LightTheme(ThemeFactory):
    def button(self) -> Button:
        return LightButton()

    def checkbox(self) -> Checkbox:
        return LightCheckbox()


def build_ui(theme: ThemeFactory) -> list[str]:
    # Client code only knows the abstract factory
    return [theme.button().draw(), theme.checkbox().draw()]


# === Registry via __init_subclass__ ===
# Every subclass registers itself when its class statement executes - no
# central list to maintain. (A decorator-based registry is in kata_decorators.)
class Shape:
    registry: dict[str, type["Shape"]] = {}

    def __init_subclass__(cls, *, key: str, **kwargs: object) -> None:
        super().__init_subclass__(**kwargs)
        Shape.registry[key] = cls

    @classmethod
    def create(cls, key: str, *args: float) -> "Shape":
        return cls.registry[key](*args)


class Circle(Shape, key="circle"):
    def __init__(self, r: float) -> None:
        self.r = r

    def __repr__(self) -> str:
        return f"Circle(r={self.r})"


class Square(Shape, key="square"):
    def __init__(self, side: float) -> None:
        self.side = side

    def __repr__(self) -> str:
        return f"Square(side={self.side})"


# === Factory functions with configuration (closures) ===
def make_greeter_factory(greeting: str) -> Callable[[str], str]:
    return lambda name: f"{greeting}, {name}!"


def main() -> None:
    print("=== Factory Patterns Kata ===\n")
    data = {"name": "widget", "qty": 3}

    print("--- Simple factory ---")
    for kind in ("json", "csv"):
        print(f"  {kind}: {create_exporter(kind).export(data)!r}")
    try:
        create_exporter("xml")
    except ValueError as e:
        print(f"  {e}")
    print()

    print("--- Factory method ---")
    for report in (ApiReport(), SpreadsheetReport()):
        print(f"  {report.render(data)!r}")
    print()

    print("--- Abstract factory ---")
    for theme in (DarkTheme(), LightTheme()):
        print(f"  {type(theme).__name__}: {build_ui(theme)}")
    print()

    print("--- Self-registering classes ---")
    print(f"  registry: {list(Shape.registry)}")
    print(f"  created: {Shape.create('circle', 2)}, {Shape.create('square', 3)}\n")

    print("--- Closure factory ---")
    hello = make_greeter_factory("Hello")
    print(f"  {hello('Python')}")


if __name__ == "__main__":
    main()
