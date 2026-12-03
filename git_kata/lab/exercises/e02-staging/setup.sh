#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/shop"
put README.md "# Shop" "A tiny shop backend."
put config.ini "[server]" "port = 8000" "debug = false"
put app.py 'from calc import add' '' 'PRICE = 10' 'TAX = 0.2' '' 'def total(n):' '    return n * PRICE'
save "Initial version" README.md config.ini app.py

cat > calc.py <<'PY'
"""Small arithmetic helpers for the shop."""


def add(a, b):
    return a + b


def subtract(a, b):
    return a - b


def divide(a, b):
    return a / b


def average(values):
    return sum(values) / len(values)


def multiply(a, b):
    return a * b


def clamp(x, low, high):
    return max(low, min(x, high))


def percent(part, whole):
    return 100 * part / whole
PY
save "Add calc helpers" calc.py

# --- uncommitted work in every area ---
# README.md: changed, not staged
put README.md "# Shop" "A tiny shop backend." "" "Run it with: python3 app.py"
# config.ini: changed and staged
put config.ini "[server]" "port = 8080" "debug = false"
git add config.ini
# app.py: one change staged, another change on top of it not staged
put app.py 'from calc import add' '' 'PRICE = 12' 'TAX = 0.2' '' 'def total(n):' '    return n * PRICE'
git add app.py
put app.py 'from calc import add' '' 'PRICE = 12' 'TAX = 0.25' '' 'def total(n):' '    return n * PRICE'
# calc.py: three unrelated changes in one file (a fix, a debug print, a feature)
python3 - <<'PY'
s = open("calc.py").read()
s = s.replace("def divide(a, b):\n    return a / b",
              "def divide(a, b):\n    if b == 0:\n        raise ZeroDivisionError(\"b must not be 0\")\n    return a / b")
s = s.replace("def multiply(a, b):\n    return a * b",
              "def multiply(a, b):\n    print(\"DEBUG multiply\", a, b)\n    return a * b")
s += "\n\ndef power(base, exp):\n    return base ** exp\n"
open("calc.py", "w").write(s)
PY
# new files
put new.txt "a new page"
put notes.log "my private scratch notes"

give_to_student
