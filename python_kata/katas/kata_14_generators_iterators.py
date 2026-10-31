# Kata: Generators & Iterators - Brief code, verbose comments
#
# A for-loop calls iter() on the object, then next() until StopIteration.
# A generator (a function with `yield`) is the easy way to make an iterator:
# it pauses at each yield and continues from there on the next next().
#
# Key concepts:
# - iter() / next() / StopIteration: what a for-loop does
# - yield produces values lazily, one at a time, on demand
# - (x for x in ...) is a lazy comprehension
# - Generators can be infinite: take what you need with islice
# - yield from passes on everything from another iterable
# - A generator is used up after one pass
#
# THEORY
#
# Iterable vs iterator
#   An ITERABLE has __iter__ and returns a fresh iterator each time: list, str,
#   dict, range, file. An ITERATOR has __next__ and remembers its position; its
#   __iter__ returns itself. That's why a list can be looped over twice but a
#   generator only once.
#
# A for-loop, written out
#       it = iter(items)
#       while True:
#           try:
#               item = next(it)
#           except StopIteration:
#               break
#           ...body...
#
# How a generator pauses
#   Calling a generator function runs NONE of its body. It returns a generator
#   object holding a suspended frame: local variables plus the position in the
#   code. next() resumes it until the next yield, which hands out a value and
#   freezes the frame again. A return (or falling off the end) raises
#   StopIteration. The frame lives on the heap, which is why it can wait.
#
# Laziness
#   Memory stays constant however many items flow through. In a pipeline each
#   item passes through every stage before the next one is read, like a Unix
#   pipe. The price: one pass only, no len(), no indexing, and errors show up
#   late, when the values are finally pulled.
#
# yield from
#   Delegates to another iterable: it yields every item, and for generators
#   also forwards send()/throw() and returns the sub-generator's return value.
#
# send(), throw(), close()
#   gen.send(x) resumes the generator and makes the paused yield evaluate to x.
#   That two-way channel is the ancestor of async/await (kata 27). close()
#   raises GeneratorExit at the paused yield, so try/finally inside a generator
#   does run its cleanup.
#
# range is not a generator
#   range is a lazy SEQUENCE: reusable, len() and `in` are O(1), and it
#   supports indexing and slicing.

from itertools import islice


class Countdown:
    """Iterator written by hand: __iter__ and __next__."""

    def __init__(self, start: int) -> None:
        self.current = start

    def __iter__(self) -> "Countdown":
        return self

    def __next__(self) -> int:
        if self.current <= 0:
            raise StopIteration  # Tells the for-loop to stop
        self.current -= 1
        return self.current + 1


def countdown(start: int):
    """Same thing as a generator."""
    while start > 0:
        yield start
        start -= 1


def fibonacci():
    a, b = 0, 1
    while True:  # Infinite, fine because it's lazy
        yield a
        a, b = b, a + b


def flatten(nested):
    for item in nested:
        if isinstance(item, list):
            yield from flatten(item)
        else:
            yield item


print("=== Generators & Iterators Kata ===\n")

it = iter([1, 2, 3])
print(f"next: {next(it)}, {next(it)}, {next(it)}, then default: {next(it, 'done')}")

print(f"\nclass:     {list(Countdown(5))}")
print(f"generator: {list(countdown(5))}")

gen = countdown(3)
print(f"first pass: {list(gen)}, second pass: {list(gen)}  <- used up")

print(f"\nfirst 10 fibonacci: {list(islice(fibonacci(), 10))}")
print(f"flatten: {list(flatten([1, [2, [3, 4]], 5]))}")

print(f"\nsum of a million squares: {sum(n * n for n in range(1_000_000))}  (no list built)")

# Pipeline: each step pulls one item at a time from the previous one
lines = ["INFO start", "ERROR disk full", "INFO ok", "ERROR timeout"]
errors = (line for line in lines if line.startswith("ERROR"))
messages = (line.split(" ", 1)[1] for line in errors)
print(f"pipeline: {messages}  (nothing computed yet)")
print(f"errors: {list(messages)}")
