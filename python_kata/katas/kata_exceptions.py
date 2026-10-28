# Kata: Exceptions - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (ExceptionGroup, except*, add_note)
# - No external dependencies
#
# IMPORTS:
# - traceback: format exceptions for logging
# - contextlib: suppress
#
# Python uses exceptions for error handling everywhere (even StopIteration
# ends for-loops). The idiom is EAFP - "Easier to Ask Forgiveness than
# Permission": try the operation and handle the failure, rather than
# checking everything up front (LBYL).
#
# Key concepts:
# - try / except / else / finally
# - Catching specific exceptions; the exception hierarchy
# - raise, re-raise, exception chaining (raise ... from ...)
# - Custom exception classes
# - add_note() for extra context (3.11)
# - ExceptionGroup and except* for multiple simultaneous errors (3.11)
# - contextlib.suppress for intentionally ignored errors
# - assert for internal invariants (disabled with python -O)

import traceback
from contextlib import suppress


# === Custom exceptions ===
# Derive from Exception (not BaseException). A small hierarchy lets callers
# catch broadly (AppError) or narrowly (InsufficientFunds).
class AppError(Exception):
    """Base class for this application's errors."""


class InsufficientFunds(AppError):
    def __init__(self, needed: float, available: float) -> None:
        super().__init__(f"need {needed}, have {available}")
        self.needed = needed
        self.available = available


def withdraw(balance: float, amount: float) -> float:
    if amount <= 0:
        raise ValueError("amount must be positive")
    if amount > balance:
        raise InsufficientFunds(amount, balance)
    return balance - amount


def parse_port(text: str) -> int:
    try:
        return int(text)
    except ValueError as e:
        # Chaining: the original error is kept as __cause__ and shown in the
        # traceback ("The above exception was the direct cause of...").
        raise AppError(f"invalid port: {text!r}") from e


def main() -> None:
    print("=== Exceptions Kata ===\n")

    # === try / except / else / finally ===
    # else: runs only if no exception. finally: ALWAYS runs (cleanup).
    for divisor in (2, 0):
        try:
            result = 10 / divisor
        except ZeroDivisionError as e:
            print(f"Caught: {type(e).__name__}: {e}")
        else:
            print(f"Result: {result}")
        finally:
            print("  finally runs either way")
    print()

    # === Multiple exception types ===
    for value in ("42", "abc", None):
        try:
            print(f"int({value!r}) = {int(value)}")  # type: ignore[arg-type]
        except (ValueError, TypeError) as e:
            print(f"int({value!r}) failed: {type(e).__name__}")
    print()

    # === Custom exceptions and hierarchy ===
    try:
        withdraw(50, 80)
    except InsufficientFunds as e:
        print(f"InsufficientFunds: {e} (short by {e.needed - e.available})")
    try:
        withdraw(50, -1)
    except AppError:
        print("not reached: ValueError is not an AppError")
    except Exception as e:  # Broad catch: last resort, after specific ones
        print(f"Generic handler: {e!r}")
    print()

    # === Chaining ===
    try:
        parse_port("http")
    except AppError as e:
        print(f"{e} <- caused by {e.__cause__!r}")
    print()

    # === Re-raising and notes ===
    def load_config() -> None:
        try:
            {}["missing"]
        except KeyError as e:
            e.add_note("while loading config.toml")  # 3.11+
            raise  # Bare raise keeps the original traceback

    try:
        load_config()
    except KeyError:
        print("Formatted traceback (last lines):")
        print("".join(traceback.format_exc().splitlines(keepends=True)[-2:]))

    # === EAFP vs LBYL ===
    config = {"debug": True}
    # LBYL: if "port" in config: port = config["port"] else: port = 8080
    # EAFP:
    try:
        port = config["port"]
    except KeyError:
        port = 8080
    print(f"port = {port}  (or simply config.get('port', 8080))\n")

    # === suppress ===
    with suppress(FileNotFoundError):
        open("/definitely/not/here.txt")
    print("suppress: missing file silently ignored\n")

    # === ExceptionGroup / except* ===
    # Raised when several independent operations fail together (e.g. asyncio
    # TaskGroup). except* handles matching sub-exceptions, each clause once.
    try:
        raise ExceptionGroup("batch failed", [ValueError("bad row 3"), TypeError("bad type"), ValueError("bad row 7")])
    except* ValueError as group:
        print(f"ValueErrors: {[str(e) for e in group.exceptions]}")
    except* TypeError as group:
        print(f"TypeErrors:  {[str(e) for e in group.exceptions]}")
    print()

    # === assert ===
    # For programmer errors / invariants, not for validating user input:
    # asserts are stripped when running with python -O.
    items = [1, 2, 3]
    assert len(items) == 3, "expected three items"
    print("assert passed")

    # === Exception hierarchy (partial) ===
    # BaseException
    #  ├── SystemExit, KeyboardInterrupt   <- don't catch these by accident
    #  └── Exception
    #       ├── ArithmeticError -> ZeroDivisionError
    #       ├── LookupError -> KeyError, IndexError
    #       ├── OSError -> FileNotFoundError, PermissionError, ConnectionError
    #       ├── ValueError, TypeError, AttributeError, RuntimeError...
    print(f"KeyError MRO: {[c.__name__ for c in KeyError.__mro__]}")


if __name__ == "__main__":
    main()
