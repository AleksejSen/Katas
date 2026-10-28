# Kata: Visitor Pattern - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (type alias statement)
# - No external dependencies
#
# IMPORTS:
# - dataclasses: immutable AST node types
# - functools: singledispatchmethod for type-based dispatch
#
# The visitor pattern separates operations from the data structure they
# operate on: add new operations (evaluate, print, simplify) without touching
# the node classes. We build a tiny expression tree and walk it three ways:
#   1. Classic double dispatch (accept/visit_X) - like the C++ OOP visitor
#   2. getattr-based dispatch (the style used by Python's own ast.NodeVisitor)
#   3. match/case on a closed union - the std::variant + std::visit analog
#
# Key concepts:
# - Double dispatch: node.accept(visitor) -> visitor.visit_<Node>(node)
# - Dynamic method lookup with getattr and a generic_visit fallback
# - functools.singledispatchmethod: overload by argument type
# - Union types + match: closed set of node types, exhaustive handling
# - Standard library precedent: ast.NodeVisitor / ast.NodeTransformer

import ast
from dataclasses import dataclass
from functools import singledispatchmethod


# === The data structure ===
@dataclass(frozen=True)
class Num:
    value: float

    def accept(self, visitor: "Visitor") -> object:
        return visitor.visit_num(self)


@dataclass(frozen=True)
class Add:
    left: "Expr"
    right: "Expr"

    def accept(self, visitor: "Visitor") -> object:
        return visitor.visit_add(self)


@dataclass(frozen=True)
class Mul:
    left: "Expr"
    right: "Expr"

    def accept(self, visitor: "Visitor") -> object:
        return visitor.visit_mul(self)


type Expr = Num | Add | Mul


# === 1. Classic double dispatch ===
class Visitor:
    def visit_num(self, node: Num) -> object:
        raise NotImplementedError

    def visit_add(self, node: Add) -> object:
        raise NotImplementedError

    def visit_mul(self, node: Mul) -> object:
        raise NotImplementedError


class Evaluator(Visitor):
    def visit_num(self, node: Num) -> float:
        return node.value

    def visit_add(self, node: Add) -> float:
        return node.left.accept(self) + node.right.accept(self)  # type: ignore[operator]

    def visit_mul(self, node: Mul) -> float:
        return node.left.accept(self) * node.right.accept(self)  # type: ignore[operator]


# === 2. getattr dispatch (ast.NodeVisitor style) ===
# No accept() needed: the visitor looks up "visit_" + class name.
class Printer:
    def visit(self, node: Expr) -> str:
        method = getattr(self, f"visit_{type(node).__name__}", self.generic_visit)
        return method(node)

    def generic_visit(self, node: Expr) -> str:
        return f"<{type(node).__name__}?>"

    def visit_Num(self, node: Num) -> str:
        return f"{node.value:g}"

    def visit_Add(self, node: Add) -> str:
        return f"({self.visit(node.left)} + {self.visit(node.right)})"

    def visit_Mul(self, node: Mul) -> str:
        return f"{self.visit(node.left)} * {self.visit(node.right)}"


# === singledispatchmethod: overload by type ===
class DepthCounter:
    @singledispatchmethod
    def depth(self, node: object) -> int:
        raise TypeError(f"unsupported node {node!r}")

    @depth.register
    def _(self, node: Num) -> int:
        return 1

    @depth.register(Add)
    @depth.register(Mul)
    def _(self, node: Add | Mul) -> int:
        return 1 + max(self.depth(node.left), self.depth(node.right))


# === 3. match/case over a closed union ===
# Functional style: a plain function per operation. Adding a node type means
# updating every match (type checkers can flag non-exhaustive matches).
def simplify(e: Expr) -> Expr:
    match e:
        case Add(Num(0), x) | Add(x, Num(0)):
            return simplify(x)
        case Mul(Num(1), x) | Mul(x, Num(1)):
            return simplify(x)
        case Mul(Num(0), _) | Mul(_, Num(0)):
            return Num(0)
        case Add(left, right):
            return Add(simplify(left), simplify(right))
        case Mul(left, right):
            return Mul(simplify(left), simplify(right))
        case Num():
            return e


# === Standard library visitor ===
class NameCollector(ast.NodeVisitor):
    def __init__(self) -> None:
        self.names: list[str] = []

    def visit_Name(self, node: ast.Name) -> None:
        self.names.append(node.id)
        self.generic_visit(node)  # Keep walking children


def main() -> None:
    print("=== Visitor Pattern Kata ===\n")
    # (2 + 3) * 4 + 0 * 1
    expr: Expr = Add(Mul(Add(Num(2), Num(3)), Num(4)), Mul(Num(0), Num(1)))
    printer = Printer()

    print(f"Expression:  {printer.visit(expr)}")
    print(f"Evaluate:    {expr.accept(Evaluator())}")
    print(f"Depth:       {DepthCounter().depth(expr)}")
    simple = simplify(Add(Mul(Num(1), Num(7)), Num(0)))
    print(f"Simplify:    (1 * 7) + 0  ->  {printer.visit(simple)}")
    print(f"Simplify:    full expr    ->  {printer.visit(simplify(expr))}\n")

    print("--- ast.NodeVisitor on real Python code ---")
    tree = ast.parse("total = price * qty + tax(price)")
    collector = NameCollector()
    collector.visit(tree)
    print(f"Names used: {collector.names}")


if __name__ == "__main__":
    main()
