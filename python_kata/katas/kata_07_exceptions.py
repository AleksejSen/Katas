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
