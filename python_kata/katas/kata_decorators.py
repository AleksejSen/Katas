# Kata: Decorators - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ (ParamSpec typing)
# - No external dependencies
#
# IMPORTS:
# - functools: wraps (preserve metadata), cache, lru_cache
# - time: perf_counter for the timing decorator
# - typing: ParamSpec / Callable for correctly typed decorators
#
# A decorator is a callable that takes a function (or class) and returns a
# replacement. @decorator above a def is just sugar for:
#     func = decorator(func)
# Decorators are Python's main tool for cross-cutting concerns: logging,
# timing, caching, retries, access control, registration.
#
# Key concepts:
# - Basic decorator: wrapper function that calls the original
# - functools.wraps: keep __name__, __doc__, etc. of the wrapped function
# - Decorators with arguments: a factory returning a decorator (3 levels)
# - Stacking: decorators apply bottom-up
# - Class-based decorators: __call__ with state
# - Class decorators: modify/register a class
# - Built-ins: @property, @staticmethod, @classmethod, @functools.cache

import functools
import time
from collections.abc import Callable
from typing import ParamSpec, TypeVar

P = ParamSpec("P")
R = TypeVar("R")


# === Basic Decorator ===
# The wrapper accepts *args/**kwargs so it works for any signature.
# Without @functools.wraps, the decorated function would be named "wrapper".
def log_calls(func: Callable[P, R]) -> Callable[P, R]:
    @functools.wraps(func)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        print(f"  -> {func.__name__}{args}")
        result = func(*args, **kwargs)
        print(f"  <- {func.__name__} returned {result!r}")
        return result

    return wrapper


@log_calls
def add(a: int, b: int) -> int:
    """Add two numbers."""
    return a + b


# === Decorator with Arguments ===
# @retry(times=3) calls retry(times=3) FIRST, which returns the real decorator.
def retry(times: int, exceptions: tuple[type[Exception], ...] = (Exception,)):
    def decorator(func: Callable[P, R]) -> Callable[P, R]:
        @functools.wraps(func)
        def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
            for attempt in range(1, times + 1):
                try:
                    return func(*args, **kwargs)
                except exceptions as e:
                    print(f"  attempt {attempt} failed: {e}")
                    if attempt == times:
                        raise
            raise AssertionError("unreachable")

        return wrapper

    return decorator


_flaky_calls = 0


@retry(times=3, exceptions=(ConnectionError,))
def flaky() -> str:
    global _flaky_calls
    _flaky_calls += 1
    if _flaky_calls < 3:
        raise ConnectionError("network down")
    return "connected"


# === Timing Decorator ===
def timed(func: Callable[P, R]) -> Callable[P, R]:
    @functools.wraps(func)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        start = time.perf_counter()
        try:
            return func(*args, **kwargs)
        finally:  # Runs even if func raises
            print(f"  {func.__name__} took {(time.perf_counter() - start) * 1000:.2f} ms")

    return wrapper


# === Stacking ===
# Applied bottom-up: shout(timed(greet)). Reading top-down = outermost first.
def shout(func: Callable[P, str]) -> Callable[P, str]:
    @functools.wraps(func)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> str:
        return func(*args, **kwargs).upper()

    return wrapper


@shout
@timed
def greet(name: str) -> str:
    return f"hello, {name}"


# === Class-Based Decorator (stateful) ===
# An instance with __call__ behaves like a function but can hold state.
class CountCalls:
    def __init__(self, func: Callable[..., object]) -> None:
        functools.update_wrapper(self, func)
        self.func = func
        self.calls = 0

    def __call__(self, *args: object, **kwargs: object) -> object:
        self.calls += 1
        return self.func(*args, **kwargs)


@CountCalls
def ping() -> str:
    return "pong"


# === Class Decorator: Registration ===
# Decorators can also take classes. A registry is a common use (see factory kata).
PLUGINS: dict[str, type] = {}


def register(cls: type) -> type:
    PLUGINS[cls.__name__.lower()] = cls
    return cls  # Return the class unchanged


@register
class JsonExporter: ...


@register
class CsvExporter: ...


# === Memoization with functools.cache ===
# cache = unbounded memo dict keyed by arguments (args must be hashable).
# lru_cache(maxsize=N) bounds memory usage.
@functools.cache
def fib(n: int) -> int:
    return n if n < 2 else fib(n - 1) + fib(n - 2)


def main() -> None:
    print("=== Decorators Kata ===\n")

    print("--- Basic decorator ---")
    add(3, 4)
    print(f"Metadata preserved: name={add.__name__!r} doc={add.__doc__!r}")
    print(f"Original still reachable: add.__wrapped__(1, 1) = {add.__wrapped__(1, 1)}\n")

    print("--- Decorator with arguments ---")
    print(f"Result: {flaky()}\n")

    print("--- Stacked decorators ---")
    print(f"Result: {greet('world')}\n")

    print("--- Class-based decorator ---")
    for _ in range(3):
        ping()
    print(f"ping called {ping.calls} times\n")

    print("--- Class decorator registry ---")
    print(f"Plugins: {list(PLUGINS)}\n")

    print("--- functools.cache ---")
    print(f"fib(80) = {fib(80)}")
    print(f"Cache info: {fib.cache_info()}")


if __name__ == "__main__":
    main()
