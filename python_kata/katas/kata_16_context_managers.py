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
#
# THEORY
#
# What `with` does, written out
#       mgr = Resource("db")
#       r = mgr.__enter__()
#       try:
#           ...body...
#       except BaseException:
#           if not mgr.__exit__(*sys.exc_info()):   # type, value, traceback
#               raise
#       else:
#           mgr.__exit__(None, None, None)
#   Cleanup is guaranteed and happens at a known moment. Relying on garbage
#   collection or __del__ is not: other Python implementations free objects
#   later, and a reference cycle delays it in CPython too. This is Python's
#   version of C++ RAII.
#
# The return value of __exit__
#   Truthy means "handled, swallow the exception"; None/False lets it go on.
#   Almost every manager should let it go on: silent failures are hard to find.
#
# @contextmanager under the hood
#   It wraps a generator (kata 14). __enter__ runs it to the yield; the yielded
#   value goes to `as`. __exit__ resumes it. If the block raised, the exception
#   is thrown INTO the generator at the yield, so cleanup must sit in
#   try/finally around the yield or it is skipped.
#
# Managers you already use
#   open(), threading.Lock (kata 26), tempfile.TemporaryDirectory,
#   socket.socket (kata 28), unittest.mock.patch, decimal.localcontext.
#
# More tools
#   contextlib.ExitStack manages a number of resources known only at runtime. A
#   multi-line `with (a as x, b as y):` in brackets works since 3.10. `async
#   with` uses __aenter__ / __aexit__ (kata 27).
#
# No new scope
#   Names bound in or by a with block still exist after it: `f` above is still
#   usable, just closed.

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
