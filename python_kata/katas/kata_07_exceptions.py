# Kata: Exceptions - Brief code, verbose comments
#
# Python reports errors by raising exceptions. The usual style is: try the
# operation and handle the failure, rather than checking everything first.
#
# Key concepts:
# - try / except / else (no error) / finally (always, for cleanup)
# - Catch specific exceptions, not everything
# - Custom exceptions: subclass Exception
# - raise NewError(...) from original: keeps the cause
# - Bare `raise` inside except re-raises the same error
#
# Common built-ins: ValueError, TypeError, KeyError, IndexError,
# ZeroDivisionError, FileNotFoundError (an OSError)
#
# THEORY
#
# EAFP, not LBYL
#   "Easier to Ask Forgiveness than Permission": try it and catch the failure,
#   instead of "Look Before You Leap" checks. It is shorter and avoids races: a
#   file can disappear between `if path.exists()` and `open(path)`.
#
# What raise does
#   raise creates the exception object, then Python unwinds the call stack
#   frame by frame looking for a matching except. If none matches, the program
#   prints the traceback (e.__traceback__) and exits with status 1.
#
# Matching follows the class hierarchy
#   except clauses are tried top to bottom with an isinstance() check, so put
#   specific classes before general ones. Part of the tree:
#       BaseException
#        ├── KeyboardInterrupt, SystemExit   <- not errors: don't catch them
#        └── Exception
#             ├── ArithmeticError -> ZeroDivisionError
#             ├── LookupError     -> KeyError, IndexError
#             ├── OSError         -> FileNotFoundError, PermissionError
#             └── ValueError, TypeError, RuntimeError ...
#   That is why bare `except:` is bad: it also traps Ctrl+C and sys.exit().
#
# Chaining
#   Raising inside an except block records the original in __context__ ("During
#   handling ... another exception occurred"). `raise X from e` sets __cause__
#   and says the new error was CAUSED by e. `raise X from None` hides the
#   original.
#
# else and finally
#   Keep the try block small: only the line that can fail. Code that should run
#   only on success goes in else. finally runs on success, on error, and even
#   on return or break, which makes it the place for cleanup (or use `with`,
#   kata 16). A return inside finally silently drops the exception: avoid it.
#
# Cost
#   Since 3.11 a try block costs almost nothing when nothing is raised. Raising
#   and catching is slower, so don't use exceptions as a normal loop exit in
#   hot code.
#
# Good habits
#   Give a library one base exception (class MyLibError(Exception)) and
#   subclass it. The name after `as` is deleted when the except block ends.
#   3.11 added ExceptionGroup and `except*` for several errors at once
#   (kata 27).


class InsufficientFunds(Exception):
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
        raise RuntimeError(f"invalid port: {text!r}") from e  # e becomes __cause__


print("=== Exceptions Kata ===\n")

for divisor in (2, 0):
    try:
        result = 10 / divisor
    except ZeroDivisionError as e:
        print(f"caught {type(e).__name__}: {e}")
    else:
        print(f"result: {result}")
    finally:
        print("  finally runs either way")

for value in ("42", "abc"):
    try:
        print(f"int({value!r}) = {int(value)}")
    except ValueError:
        print(f"int({value!r}) failed")

try:
    withdraw(50, 80)
except InsufficientFunds as e:
    print(f"\nInsufficientFunds: {e}, short by {e.needed - e.available}")

try:
    withdraw(50, -1)
except (ValueError, InsufficientFunds) as e:  # Several types in one clause
    print(f"{type(e).__name__}: {e}")

try:
    parse_port("http")
except RuntimeError as e:
    print(f"{e} <- caused by {e.__cause__!r}")

# Dict lookup: try/except, or just .get() with a default
config = {"debug": True}
try:
    port = config["port"]
except KeyError:
    port = 8080
print(f"\nport = {port}, same as config.get('port', 8080) = {config.get('port', 8080)}")
