# Kata: Context Managers - Brief code, verbose comments
#
# A `with` block guarantees cleanup when the block ends, normally or by an
# exception: closing files, releasing locks, rolling back transactions.
#
# Key concepts:
# - with x as y: calls x.__enter__() (result -> y), then x.__exit__() at the end
# - __exit__ gets the exception (if any); returning True swallows it
# - @contextmanager: code before `yield` = enter, after = exit
# - contextlib.suppress ignores a chosen exception
# - Several managers in one with: released in reverse order

import os
import time
from contextlib import contextmanager, suppress


class Resource:
    def __init__(self, name: str) -> None:
        self.name = name

    def __enter__(self) -> "Resource":
        print(f"  acquire {self.name}")
        return self  # Bound to the name after `as`

    def __exit__(self, exc_type, exc, tb) -> bool:
        print(f"  release {self.name}" + (f" (after {exc_type.__name__})" if exc_type else ""))
        return False  # Let the exception continue


@contextmanager
def timer(label: str):
    start = time.perf_counter()
    try:
        yield  # The with-block runs here
    finally:   # finally: runs even if the block raised
        print(f"  {label}: {(time.perf_counter() - start) * 1000:.2f} ms")


@contextmanager
def temp_env(key: str, value: str):
    old = os.environ.get(key)
    os.environ[key] = value
    try:
        yield value
    finally:
        if old is None:
            del os.environ[key]
        else:
            os.environ[key] = old


print("=== Context Managers Kata ===\n")

with Resource("db") as r:
    print(f"  using {r.name}")

try:
    with Resource("file"):
        raise RuntimeError("boom")
except RuntimeError:
    print("  exception still reaches us, after cleanup")

with Resource("outer"), Resource("inner"):
    print("  working")

with timer("sum"):
    sum(range(100_000))

with temp_env("KATA_MODE", "test"):
    print(f"  inside: KATA_MODE={os.environ['KATA_MODE']}")
print(f"  after:  KATA_MODE={os.environ.get('KATA_MODE')}")

with suppress(KeyError):
    {}["missing"]
print("  suppress(KeyError): carried on")

# Files are the everyday example: closed even if reading fails
with open(__file__) as f:
    print(f"  first line: {f.readline().strip()!r}")
print(f"  closed after with: {f.closed}")
