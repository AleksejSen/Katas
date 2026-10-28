# Kata: Generators & Iterators - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (itertools.batched)
# - No external dependencies
#
# IMPORTS:
# - itertools: islice for taking from infinite generators, batched for chunks
# - collections.abc: Iterator / Generator type hints
#
# Iteration is everywhere in Python: for-loops, comprehensions, unpacking,
# sum(), list(), etc. all use the iterator protocol. Generators are the easy
# way to write iterators - they are Python's equivalent of lazy C++ views.
#
# Key concepts:
# - Iterable vs iterator: __iter__ returns an iterator; __next__ yields items
# - StopIteration signals exhaustion
# - Generator functions: yield suspends and resumes the function
# - Generator expressions: lazy comprehensions (x for x in ...)
# - yield from: delegate to a sub-generator
# - Pipelines: chaining generators, nothing runs until consumed
# - send() and return values: generators as coroutines
# - Iterators are single-pass: once exhausted, they stay empty

from collections.abc import Generator, Iterable, Iterator
from itertools import batched, islice


# === Iterator Protocol by hand ===
# An ITERABLE has __iter__ returning a fresh iterator.
# An ITERATOR has __next__ and an __iter__ returning itself.
class Countdown:
    def __init__(self, start: int) -> None:
        self.start = start

    def __iter__(self) -> Iterator[int]:
        return CountdownIterator(self.start)  # New iterator each time -> re-iterable


class CountdownIterator:
    def __init__(self, current: int) -> None:
        self.current = current

    def __iter__(self) -> "CountdownIterator":
        return self

    def __next__(self) -> int:
        if self.current <= 0:
            raise StopIteration  # Tells the for-loop to stop
        self.current -= 1
        return self.current + 1


# === Generator Function ===
# Same behavior as above in a few lines. Local state is preserved between
# yields automatically; returning ends iteration (raises StopIteration).
def countdown(start: int) -> Iterator[int]:
    while start > 0:
        yield start
        start -= 1


# === Infinite Generator ===
# Safe because it's lazy - only computes what the consumer asks for.
def fibonacci() -> Iterator[int]:
    a, b = 0, 1
    while True:
        yield a
        a, b = b, a + b


# === yield from ===
# Delegates iteration (and send/throw) to a sub-iterable.
def flatten(nested: Iterable[object]) -> Iterator[object]:
    for item in nested:
        if isinstance(item, list):
            yield from flatten(item)
        else:
            yield item


# === Generator Pipeline ===
# Each stage pulls from the previous one: memory usage stays O(1)
# regardless of input size. This mirrors `range | filter | transform` in C++.
def read_lines() -> Iterator[str]:
    yield from ["INFO start", "ERROR disk full", "INFO ok", "ERROR timeout"]


def grep(lines: Iterable[str], word: str) -> Iterator[str]:
    return (line for line in lines if word in line)


def strip_level(lines: Iterable[str]) -> Iterator[str]:
    return (line.split(" ", 1)[1] for line in lines)


# === Coroutine-style generator: send() and return ===
# send(value) resumes the generator and makes the paused `yield` evaluate to value.
# A `return x` inside a generator becomes StopIteration.value (and the result
# of `yield from`).
def running_average() -> Generator[float, float, int]:
    total, count, avg = 0.0, 0, 0.0
    while True:
        value = yield avg
        if value is None:
            return count
        total += value
        count += 1
        avg = total / count


def main() -> None:
    print("=== Generators & Iterators Kata ===\n")

    # === Manual iteration ===
    # This is what a for-loop does under the hood.
    it = iter([1, 2, 3])
    print(f"next: {next(it)}, {next(it)}, {next(it)}, default: {next(it, 'done')}\n")

    print(f"Countdown class:     {list(Countdown(5))}")
    print(f"countdown generator: {list(countdown(5))}\n")

    # === Single-pass pitfall ===
    gen = countdown(3)
    print(f"First pass:  {list(gen)}")
    print(f"Second pass: {list(gen)}  <- exhausted")
    cd = Countdown(3)
    print(f"Re-iterable class: {list(cd)} {list(cd)}\n")

    # === Infinite generators with islice ===
    print(f"First 10 Fibonacci: {list(islice(fibonacci(), 10))}\n")

    # === Generator expressions ===
    # Parentheses instead of brackets -> lazy. Great for feeding sum/any/max.
    squares = (n * n for n in range(1_000_000))
    print(f"Sum of first million squares: {sum(squares)}")
    print(f"Any > 50? {any(n > 50 for n in [10, 60, 3])}\n")

    # === yield from ===
    print(f"Flatten: {list(flatten([1, [2, [3, 4]], 5]))}\n")

    # === Pipeline ===
    errors = strip_level(grep(read_lines(), "ERROR"))
    print(f"Pipeline object: {errors}  (nothing computed yet)")
    print(f"Errors: {list(errors)}\n")

    # === batched (3.12) ===
    print(f"Batched: {list(batched(range(7), 3))}\n")

    # === send() ===
    avg = running_average()
    next(avg)  # "Prime" the generator: run to the first yield
    for v in (10, 20, 30):
        print(f"send({v}) -> average {avg.send(v)}")
    try:
        avg.send(None)
    except StopIteration as stop:
        print(f"Generator returned count={stop.value}")


if __name__ == "__main__":
    main()
