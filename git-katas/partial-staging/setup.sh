#!/bin/bash

# Include utils

source ../utils/utils.sh

make-exercise-repo

cat > calc.py <<'PY'
"""Tiny calculator for the partial-staging kata."""


def add(a, b):
    return a + b


def subtract(a, b):
    return a + b


def multiply(a, b):
    result = 0
    for _ in range(b):
        result += a
    return result


def divide(a, b):
    if b == 0:
        raise ZeroDivisionError("cannot divide by zero")
    return a // b


def average(numbers):
    total = 0
    for n in numbers:
        total = add(total, n)
    return divide(total, len(numbers))


if __name__ == "__main__":
    print(add(2, 3))
    print(subtract(5, 3))
    print(multiply(4, 3))
    print(divide(7, 2))
PY

cat > config.ini <<'INI'
[server]
host = localhost
port = 8080
timeout = 5

[logging]
level = info
file = calc.log

[database]
name = calc
user = calc
password = changeme
INI

git add calc.py config.ini
git commit -m "Add calculator and config"

# Work in progress: two bug fixes, a new feature and some debug output,
# all mixed together in the same files.
cat > calc.py <<'PY'
"""Tiny calculator for the partial-staging kata."""


def add(a, b):
    return a + b


def subtract(a, b):
    return a - b


def multiply(a, b):
    print("DEBUG multiply", a, b)
    result = 0
    for _ in range(b):
        result += a
    return result


def divide(a, b):
    if b == 0:
        raise ZeroDivisionError("cannot divide by zero")
    return a / b


def average(numbers):
    total = 0
    for n in numbers:
        total = add(total, n)
    return divide(total, len(numbers))


def power(base, exponent):
    return base ** exponent


if __name__ == "__main__":
    print("DEBUG starting")
    print(add(2, 3))
    print(subtract(5, 3))
    print(multiply(4, 3))
    print(divide(7, 2))
    print(power(2, 10))
PY

cat > config.ini <<'INI'
[server]
host = localhost
port = 8080
timeout = 30

[logging]
level = info
file = calc.log

[database]
name = calc
user = calc
password = hunter2-my-local-secret
INI
