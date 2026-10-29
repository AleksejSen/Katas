# Kata: Functions - Brief code, verbose comments
#
# Functions are values: store them in variables, pass them in, return them.
#
# Key concepts:
# - Default values and keyword arguments (any order by name)
# - No return -> returns None; "several return values" are one tuple
# - *args collects extra positionals (tuple), **kwargs extra keywords (dict)
# - After a bare * in the signature, arguments must be given by name
# - Defaults are created ONCE: never use a list as a default, use None
# - `global` is needed to reassign a module-level name
# - Changing a list argument is visible to the caller; reassigning it is not


def greet(name: str, greeting: str = "Hello") -> str:
    """The first string in a function is its docstring."""
    return f"{greeting}, {name}!"


def min_max(values: list[int]) -> tuple[int, int]:
    return min(values), max(values)


def describe(*args, **kwargs) -> str:
    return f"args={args} kwargs={kwargs}"


def connect(host: str, *, port: int = 80, secure: bool = False) -> str:
    return f"{'https' if secure else 'http'}://{host}:{port}"


def append_bad(item: int, bucket: list[int] = []) -> list[int]:  # noqa: B006
    bucket.append(item)
    return bucket


def append_good(item: int, bucket: list[int] | None = None) -> list[int]:
    if bucket is None:
        bucket = []
    bucket.append(item)
    return bucket


counter = 0


def increment() -> None:
    global counter
    counter += 1


def modify(items: list[int], number: int) -> None:
    items.append(4)  # Caller sees this
    number += 1      # Only the local name changes


def apply_twice(func, value):
    return func(func(value))


print("=== Functions Kata ===\n")

print(greet("Alice"))
print(greet("Bob", "Hi"))
print(greet(greeting="Hey", name="Carol"))
lo, hi = min_max([4, 1, 9])
print(f"min_max -> lo={lo}, hi={hi}")

print(f"\n{describe(1, 2, mode='fast')}")
print(*[1, 2, 3], sep="-")  # * unpacks a list into arguments
print(connect("example.com", port=443, secure=True))  # connect("x", 443) -> TypeError

print(f"\nbad default:  {append_bad(1)} then {append_bad(2)}  <- same list reused!")
print(f"good default: {append_good(1)} then {append_good(2)}")

increment()
increment()
items, number = [1, 2, 3], 10
modify(items, number)
print(f"\ncounter={counter}, items={items}, number={number}")

print(f"\napply_twice(str.upper, 'hi') = {apply_twice(str.upper, 'hi')}")
ops = {"add": lambda a, b: a + b, "mul": lambda a, b: a * b}  # Functions in a dict
print(f"ops['mul'](2, 3) = {ops['mul'](2, 3)}")
print(f"greet.__doc__ = {greet.__doc__!r}")
