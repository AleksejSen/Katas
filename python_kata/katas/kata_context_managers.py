# Kata: Context Managers - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (contextlib.chdir)
# - No external dependencies
#
# IMPORTS:
# - contextlib: contextmanager, ExitStack, suppress, closing, chdir, redirect_stdout
# - io: StringIO for capturing output
# - time: timing example
#
# Context managers are Python's version of RAII. A `with` block guarantees
# that cleanup (__exit__) runs when the block ends - normally or via an
# exception. Use them for files, locks, connections, transactions, temporary
# state changes. Python's garbage collector does NOT give you deterministic
# destruction like C++ destructors, so `with` is how you get it.
#
# Key concepts:
# - with statement: __enter__ / __exit__ protocol
# - __exit__ receives exception info and can suppress it by returning True
# - @contextmanager: write a context manager as a generator (yield once)
# - ExitStack: dynamic number of resources (like a scope guard stack)
# - Built-ins: suppress, closing, chdir, redirect_stdout, nullcontext
# - Reentrancy and nesting: with a() as x, b() as y:

import io
import os
import tempfile
import time
from contextlib import ExitStack, chdir, closing, contextmanager, nullcontext, redirect_stdout, suppress


# === Class-based context manager ===
class Resource:
    def __init__(self, name: str) -> None:
        self.name = name

    def __enter__(self) -> "Resource":
        # Acquire. The return value is bound by `as`.
        print(f"  acquire {self.name}")
        return self

    def __exit__(self, exc_type, exc, tb) -> bool:
        # Release. Called with (None, None, None) on normal exit.
        print(f"  release {self.name}" + (f" (after {exc_type.__name__})" if exc_type else ""))
        return False  # False/None: let the exception propagate. True: swallow it.


# === Transaction: rollback on error ===
class Transaction:
    def __init__(self, data: dict[str, int]) -> None:
        self.data = data

    def __enter__(self) -> dict[str, int]:
        self.snapshot = dict(self.data)
        return self.data

    def __exit__(self, exc_type, exc, tb) -> bool:
        if exc_type is not None:
            self.data.clear()
            self.data.update(self.snapshot)  # Rollback
            print(f"  rolled back due to {exc!r}")
            return True  # Suppress the error
        print("  committed")
        return False


# === Generator-based context manager ===
# Code before yield = __enter__, after yield = __exit__.
# try/finally ensures cleanup when the block raises.
@contextmanager
def timer(label: str):
    start = time.perf_counter()
    try:
        yield
    finally:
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


class Connection:
    def close(self) -> None:
        print("  connection closed")


def main() -> None:
    print("=== Context Managers Kata ===\n")

    print("--- Basic with ---")
    with Resource("db") as r:
        print(f"  using {r.name}")
    print()

    print("--- Cleanup on exception ---")
    try:
        with Resource("file"):
            raise RuntimeError("boom")
    except RuntimeError:
        print("  exception propagated after cleanup")
    print()

    print("--- Nested (released in reverse order, like C++ destructors) ---")
    with Resource("outer"), Resource("inner"):
        print("  working")
    print()

    print("--- Transaction (suppresses + rolls back) ---")
    account = {"balance": 100}
    with Transaction(account) as acc:
        acc["balance"] -= 30
    with Transaction(account) as acc:
        acc["balance"] -= 500
        raise ValueError("insufficient funds")
    print(f"  balance: {account['balance']}\n")

    print("--- @contextmanager ---")
    with timer("sum"):
        sum(range(100_000))
    with temp_env("KATA_MODE", "test") as v:
        print(f"  inside: KATA_MODE={os.environ['KATA_MODE']} ({v})")
    print(f"  after: KATA_MODE={os.environ.get('KATA_MODE')}\n")

    print("--- ExitStack (dynamic number of resources) ---")
    with ExitStack() as stack:
        resources = [stack.enter_context(Resource(f"r{i}")) for i in range(3)]
        stack.callback(print, "  callback registered with ExitStack")
        print(f"  holding {len(resources)} resources")
    print()

    print("--- Standard library helpers ---")
    with suppress(KeyError):
        {}["missing"]
    print("  suppress(KeyError): ok")
    with closing(Connection()):  # Calls .close() on exit
        print("  using connection")
    with tempfile.TemporaryDirectory() as tmp, chdir(tmp):  # Temporarily cd
        print(f"  cwd inside chdir: {os.path.basename(os.getcwd())}")
    buf = io.StringIO()
    with redirect_stdout(buf):
        print("captured!")
    print(f"  redirect_stdout captured: {buf.getvalue().strip()!r}")
    lock = None
    with lock if lock else nullcontext():  # Optional context manager
        print("  nullcontext: no-op stand-in")


if __name__ == "__main__":
    main()
