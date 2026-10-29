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
