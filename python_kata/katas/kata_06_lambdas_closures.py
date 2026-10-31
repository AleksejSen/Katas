# Kata: Lambdas & Closures - Brief code, verbose comments
#
# A lambda is a nameless one-expression function. A closure is a function
# that remembers variables from the place it was created.
#
# Key concepts:
# - lambda params: expression (the value is returned)
# - Mostly used for key= in sorted/min/max and for map/filter
# - Closures look variables up when CALLED, not when created (late binding)
# - Loop pitfall: lambda i=i: i freezes the current value
# - nonlocal lets an inner function change a captured variable
#
# THEORY
#
# lambda is just a smaller def
#   `lambda x: x * 2` creates the same kind of function object as def. The only
#   differences: no name (__name__ is '<lambda>'), one expression, no
#   statements. PEP 8 says: if you give it a name, write a def instead.
#
# Higher-order functions
#   Functions that take or return functions: sorted(key=), map, filter, and the
#   decorators of kata 15. map() and filter() return lazy iterators, so wrap
#   them in list() to see the values.
#
# How a closure works
#   When an inner function uses a variable of the enclosing function, the
#   compiler stores that variable in a "cell". The inner function keeps a
#   reference to the cell in __closure__, so the variable survives after the
#   outer function has returned:
#       double.__closure__[0].cell_contents  ->  2
#   The cell holds the VARIABLE, not a snapshot of its value.
#
# Late binding
#   Because the cell is read at CALL time, every lambda made in `[lambda: i for
#   i in range(3)]` shares one i, which is 2 when they finally run. Fixes: a
#   default argument (evaluated at def time), functools.partial, or a factory
#   function such as make_multiplier.
#
# nonlocal
#   Assigning a name makes it local. `nonlocal count` says "assign to the
#   enclosing function's variable instead". Mutating a captured object
#   (items.append(x)) is not an assignment, so it needs no nonlocal.
#
# Closure or class?
#   A closure is a small object with one method and private state. Once you
#   need several operations on the same state, a class is clearer.
#
# operator module
#   itemgetter, attrgetter and methodcaller build the common key= functions in
#   C: shorter and slightly faster than the matching lambdas.

from operator import itemgetter


def make_counter():
    count = 0

    def increment():
        nonlocal count  # Without it, count += 1 would fail
        count += 1
        return count

    return increment


def make_multiplier(factor):
    return lambda x: x * factor  # Remembers factor


print("=== Lambdas & Closures Kata ===\n")

add = lambda a, b: a + b  # noqa: E731 (in real code use def for named functions)
print(f"add(3, 4) = {add(3, 4)}")

people = [("alice", 30), ("bob", 25), ("carol", 35)]
print(f"sorted by age:  {sorted(people, key=lambda p: p[1])}")
print(f"same, itemgetter: {sorted(people, key=itemgetter(1), reverse=True)}")
print(f"oldest: {max(people, key=lambda p: p[1])}")

nums = range(1, 7)
print(f"\nfilter even: {list(filter(lambda n: n % 2 == 0, nums))}")
print(f"map square:  {list(map(lambda n: n * n, nums))}")
print(f"comprehension (usually nicer): {[n * n for n in nums if n % 2 == 0]}")

# === Closures ===
counter = make_counter()
counter()
counter()
print(f"\ncounter() third call: {counter()}")
double, triple = make_multiplier(2), make_multiplier(3)
print(f"double(5)={double(5)}, triple(5)={triple(5)}")

# === Late binding ===
x = 10
later = lambda: x       # noqa: E731 - reads x when called
now = lambda x=x: x     # noqa: E731 - default value taken right now
x = 20
print(f"\nlate: {later()}, frozen: {now()}")

broken = [lambda: i for i in range(3)]
fixed = [lambda i=i: i for i in range(3)]
print(f"loop pitfall: {[f() for f in broken]}, fixed: {[f() for f in fixed]}")
