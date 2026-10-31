# Kata: Factory Pattern - Brief code, verbose comments
#
# A factory decides WHICH class to create, so the caller only says what it
# wants ("json") and gets back something with the right interface.
# In Python classes are values: the "switch" is usually just a dict.
#
# Key concepts:
# - Simple factory: dict from key to class
# - Registry: classes add themselves with a decorator, no central list to edit
# - Factory method: a subclass overrides the method that creates the product
# - Alternative constructor: @classmethod from_xxx(...)
#
# THEORY
#
# Why a factory
#   Callers depend on the interface (Exporter), not on concrete classes. Adding
#   an XmlExporter then means adding one class, not editing every caller that
#   picks one: "open for extension, closed for modification".
#
# Classes are just callables
#   Python has no `new` keyword: Cls() calls type.__call__, which runs __new__
#   and __init__. So a class, a function, a lambda or a functools.partial are
#   all valid factories: anything callable that returns an object. Many of the
#   classic Gang of Four creational patterns shrink to "pass a callable".
#
# When the registry gets filled
#   @register runs when the class statement runs, i.e. when its module is
#   imported. A class in a module nobody imports never gets registered. Plugin
#   systems therefore import modules explicitly (importlib) or use packaging
#   entry points. __init_subclass__ is another hook: the base class can
#   register every subclass automatically.
#
# Factory method
#   The base class's algorithm (render) calls an overridable hook
#   (make_exporter). Subclasses change WHAT is created without changing HOW it
#   is used; a special case of the Template Method pattern.
#
# Alternative constructors
#   Python has no constructor overloading, so it uses @classmethod from_xxx.
#   Using cls instead of the class name means a subclass gets an instance of
#   the subclass. The standard library is full of them: dict.fromkeys,
#   int.from_bytes, datetime.fromisoformat, Path.cwd.
#
# When not to use one
#   Until you must pick the class at runtime (from config, user input, a file
#   extension), calling the class directly is simpler.

import json
from abc import ABC, abstractmethod


class Exporter(ABC):
    @abstractmethod
    def export(self, data: dict) -> str: ...


# === Registry filled by a decorator ===
EXPORTERS: dict[str, type[Exporter]] = {}


def register(key: str):
    def decorator(cls: type[Exporter]) -> type[Exporter]:
        EXPORTERS[key] = cls
        return cls
    return decorator


@register("json")
class JsonExporter(Exporter):
    def export(self, data: dict) -> str:
        return json.dumps(data)


@register("csv")
class CsvExporter(Exporter):
    def export(self, data: dict) -> str:
        return ",".join(data) + " / " + ",".join(map(str, data.values()))


def create_exporter(kind: str) -> Exporter:  # The factory
    if kind not in EXPORTERS:
        raise ValueError(f"unknown exporter {kind!r}, choose from {list(EXPORTERS)}")
    return EXPORTERS[kind]()


# === Factory method: subclasses choose the product ===
class Report:
    def make_exporter(self) -> Exporter:
        return JsonExporter()

    def render(self, data: dict) -> str:
        return f"[{type(self).__name__}] {self.make_exporter().export(data)}"


class SpreadsheetReport(Report):
    def make_exporter(self) -> Exporter:
        return CsvExporter()


# === Alternative constructor ===
class User:
    def __init__(self, name: str, age: int) -> None:
        self.name, self.age = name, age

    @classmethod
    def from_json(cls, text: str) -> "User":
        d = json.loads(text)
        return cls(d["name"], d["age"])

    def __repr__(self) -> str:
        return f"User({self.name!r}, {self.age})"


print("=== Factory Pattern Kata ===\n")
data = {"name": "widget", "qty": 3}

print(f"registry: {list(EXPORTERS)}")
for kind in ("json", "csv"):
    print(f"  {kind}: {create_exporter(kind).export(data)}")
try:
    create_exporter("xml")
except ValueError as e:
    print(f"  {e}")

for report in (Report(), SpreadsheetReport()):
    print(report.render(data))

print(User.from_json('{"name": "Alice", "age": 30}'))
