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
