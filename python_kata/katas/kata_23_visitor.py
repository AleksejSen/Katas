# Kata: Visitor Pattern - Brief code, verbose comments
#
# A visitor keeps operations (evaluate, print) OUT of the data classes, so
# you can add new operations without touching them. We walk a tiny
# expression tree: (2 + 3) * 4
#
# Key concepts:
# - Classic: node.accept(visitor) calls visitor.visit_<Kind>(node)
# - Python style: look up "visit_" + class name with getattr (like ast.NodeVisitor)
# - Simplest in modern Python: a function with match/case per operation
# - The standard library uses it: ast.NodeVisitor walks Python code

import ast
from dataclasses import dataclass


@dataclass
class Num:
    value: float


@dataclass
class Add:
    left: object
    right: object


@dataclass
class Mul:
    left: object
    right: object


class Printer:
    def visit(self, node) -> str:
        method = getattr(self, f"visit_{type(node).__name__}")  # visit_Num, visit_Add...
        return method(node)

    def visit_Num(self, node: Num) -> str:
        return f"{node.value:g}"

    def visit_Add(self, node: Add) -> str:
        return f"({self.visit(node.left)} + {self.visit(node.right)})"

    def visit_Mul(self, node: Mul) -> str:
        return f"{self.visit(node.left)} * {self.visit(node.right)}"


def evaluate(node) -> float:
    match node:
        case Num(value=v):
            return v
        case Add(left=a, right=b):
            return evaluate(a) + evaluate(b)
        case Mul(left=a, right=b):
            return evaluate(a) * evaluate(b)
    raise TypeError(f"unknown node {node!r}")


class NameCollector(ast.NodeVisitor):  # Its visit() calls visit_Name for us
    def __init__(self) -> None:
        self.names: list[str] = []

    def visit_Name(self, node: ast.Name) -> None:
        self.names.append(node.id)


print("=== Visitor Pattern Kata ===\n")
expr = Mul(Add(Num(2), Num(3)), Num(4))
print(f"print:    {Printer().visit(expr)}")
print(f"evaluate: {evaluate(expr)}")

collector = NameCollector()
collector.visit(ast.parse("total = price * qty + tax(price)"))
print(f"names in real Python code: {collector.names}")
