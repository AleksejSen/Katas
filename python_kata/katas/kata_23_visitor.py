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
#
# THEORY
#
# The expression problem
#   With classes, adding a new TYPE is easy (write a class) but adding a new
#   OPERATION means touching every class. A visitor flips that: operations live
#   in their own class or function and the data classes stay untouched. The
#   price: adding a new node type means updating every visitor.
#
# Double dispatch
#   The classic visitor (node.accept(v) calls v.visit_Kind(node)) picks code by
#   TWO types: the node's and the visitor's. Java and C++ need that trick
#   because method overloads are chosen at compile time. Python looks methods
#   up at runtime, so getattr(self, "visit_" + class name) does it in one step.
#
# Python alternatives
#   match/case with class patterns (evaluate above) keeps an operation in one
#   function. functools.singledispatch picks a registered function by the type
#   of the first argument, and singledispatchmethod does the same for methods.
#
# Walking a tree
#   Each visit calls visit on its children: a recursive depth-first walk.
#   Visitors either RETURN a value per node (Printer, evaluate) or COLLECT
#   state on self (NameCollector). ast.NodeVisitor.generic_visit visits all
#   children when there's no visit_X; ast.NodeTransformer returns replacement
#   nodes to rewrite a tree.
#
# Python's own pipeline
#   source -> tokens -> AST (ast.parse) -> bytecode (compile) -> virtual
#   machine. Linters, formatters, type checkers and pytest's assert rewriting
#   are all AST visitors. ast.dump(tree, indent=2) shows the tree.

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
