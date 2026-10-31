# Kata: Decorators - Brief code, verbose comments
#
# A decorator takes a function and returns a replacement. Writing
#     @decorator
#     def func(): ...
# is the same as: func = decorator(func)
# Used for logging, timing, caching, retries, registration.
#
# Key concepts:
# - The wrapper takes *args, **kwargs so it fits any function
# - functools.wraps keeps the original name and docstring
# - Decorator with arguments: a function that RETURNS a decorator
# - Stacked decorators apply bottom-up
# - functools.cache remembers results
#
# THEORY
#
# Built from two earlier ideas
#   Functions are objects (kata 04) and closures remember variables (kata 06).
#   A decorator is a function that takes a function and returns a closure
#   (wrapper) that calls it.
#
# It runs once, at definition time
#   `@log_calls` runs when the def is executed, usually at import, not on every
#   call. Only `wrapper` runs on each call. Code in the decorator body outside
#   the wrapper is therefore setup code.
#
# Syntax
#   @ may be followed by any expression (3.9+). It is evaluated, called with
#   the function, and the result is bound to the function's name.
#
# Decorators with arguments: three levels
#   @retry(times=3) first CALLS retry(3), which returns `decorator`; that is
#   then applied to the function and returns `wrapper`.
#       retry(times) -> decorator(func) -> wrapper(*args, **kwargs)
#
# Stacking order
#       @a
#       @b
#       def f(): ...      # f = a(b(f))
#   b wraps first; at call time a's wrapper runs first, since it is outermost.
#
# functools.wraps
#   Copies __name__, __qualname__, __doc__, __module__ and __dict__ from the
#   original to the wrapper, and sets wrapper.__wrapped__ so inspect.unwrap()
#   and inspect.signature() find the real function. Without it, logs,
#   tracebacks, help() and test tools all show "wrapper".
#
# Caching
#   cache and lru_cache keep results in a dict keyed by the arguments, so
#   arguments must be hashable and the function should be pure (same input,
#   same output, no side effects). @cache never forgets anything; use
#   @lru_cache(maxsize=N) to bound memory.
#
# Not only functions
#   A decorator can take a class (register in kata 21, @dataclass in kata 11).
#   Built-in decorators: property, classmethod, staticmethod, contextmanager.
#   On methods the wrapper receives self as the first item of args.

import functools
import time


def log_calls(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        print(f"  -> {func.__name__}{args}")
        result = func(*args, **kwargs)
        print(f"  <- {result!r}")
        return result
    return wrapper


def timed(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        start = time.perf_counter()
        result = func(*args, **kwargs)
        print(f"  {func.__name__} took {(time.perf_counter() - start) * 1000:.2f} ms")
        return result
    return wrapper


# @retry(times=3) first calls retry(3), which returns the real decorator
def retry(times: int):
    def decorator(func):
        @functools.wraps(func)
        def wrapper(*args, **kwargs):
            for attempt in range(1, times + 1):
                try:
                    return func(*args, **kwargs)
                except ConnectionError as e:
                    print(f"  attempt {attempt} failed: {e}")
            raise ConnectionError(f"gave up after {times} tries")
        return wrapper
    return decorator


@log_calls
def add(a: int, b: int) -> int:
    """Add two numbers."""
    return a + b


calls = 0


@retry(times=3)
def flaky() -> str:
    global calls
    calls += 1
    if calls < 3:
        raise ConnectionError("network down")
    return "connected"


@log_calls  # Outer: runs first
@timed      # Inner: closest to the function
def greet(name: str) -> str:
    return f"hello, {name}"


@functools.cache
def fib(n: int) -> int:
    return n if n < 2 else fib(n - 1) + fib(n - 2)


print("=== Decorators Kata ===\n")

add(3, 4)
print(f"name kept by wraps: {add.__name__!r}, doc: {add.__doc__!r}\n")

print(f"flaky() -> {flaky()}\n")

greet("world")

print(f"\nfib(80) = {fib(80)}  (instant thanks to the cache)")
print(f"cache: {fib.cache_info()}")
